package com.jointbank.service;

import com.jointbank.dto.*;
import com.jointbank.entity.*;
import com.jointbank.enums.ApprovalStatus;
import com.jointbank.enums.AccountStatus;
import com.jointbank.enums.TransactionStatus;
import com.jointbank.enums.TransactionType;
import com.jointbank.exception.BusinessRuleException;
import com.jointbank.exception.ResourceNotFoundException;
import com.jointbank.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Core service handling all transaction lifecycle:
 * creation → OTP verification → approval/rejection → execution.
 *
 * Key Business Rules enforced here:
 * 1. Initiator cannot approve their own transaction.
 * 2. Any rejection immediately cancels the transaction.
 * 3. Required approvals must be met before execution.
 * 4. OTP must be verified before approving/rejecting.
 * 5. Cash withdrawals get an 8-digit code after execution (expires 24h).
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class TransactionService {

    private final TransactionRepository transactionRepository;
    private final JointAccountRepository accountRepository;
    private final TransactionApprovalRepository approvalRepository;
    private final TransactionOTPRepository otpRepository;
    private final OTPService otpService;

    // ============================================================
    //  CREATE
    // ============================================================

    /**
     * Creates a new transaction and initializes approval records for all
     * non-initiator signatories.
     */
    @Transactional
    public TransactionResponse createTransaction(CreateTransactionRequest request, User initiator) {
        JointAccount account = accountRepository.findById(request.getAccountId())
            .orElseThrow(() -> new ResourceNotFoundException("Account not found: " + request.getAccountId()));

        AccountStatus accountStatus = account.getStatus() != null ? account.getStatus() : AccountStatus.ACTIVE;
        if (accountStatus != AccountStatus.ACTIVE) {
            throw new BusinessRuleException("Account is " + accountStatus + " and cannot create new transactions");
        }

        // Validate initiator is a signatory on this account
        boolean isSignatory = account.getSignatories().stream()
            .anyMatch(s -> s.getId().equals(initiator.getId()));
        if (!isSignatory) {
            throw new BusinessRuleException("You are not a signatory on this account");
        }

        // Validate sufficient balance
        if (account.getBalance().compareTo(request.getAmount()) < 0) {
            throw new BusinessRuleException("Insufficient account balance");
        }

        // Validate MoMo fields
        if (request.getType() == TransactionType.MOMO_TRANSFER) {
            if (request.getMomoNumber() == null || request.getMomoNumber().isBlank()) {
                throw new BusinessRuleException("MoMo number is required for MoMo transfers");
            }
        }

        Transaction transaction = Transaction.builder()
            .type(request.getType())
            .status(TransactionStatus.PENDING)
            .amount(request.getAmount())
            .description(request.getDescription())
            .momoNumber(request.getMomoNumber())
            .momoRecipientName(request.getMomoRecipientName())
            .momoNetwork(request.getMomoNetwork())
            .account(account)
            .initiator(initiator)
            .build();

        transactionRepository.save(transaction);

        // Create PENDING approval records for all other signatories (not the initiator)
        for (User signatory : account.getSignatories()) {
            if (!signatory.getId().equals(initiator.getId())) {
                TransactionApproval approval = TransactionApproval.builder()
                    .transaction(transaction)
                    .signatory(signatory)
                    .status(ApprovalStatus.PENDING)
                    .build();
                approvalRepository.save(approval);
            }
        }

        log.info("[TRANSACTION] Created transaction {} by {}", transaction.getId(), initiator.getEmail());
        return toResponse(transaction, initiator);
    }

    // ============================================================
    //  APPROVE
    // ============================================================

    /**
     * Approve a transaction after verifying OTP.
     * Auto-executes if required approvals threshold is reached.
     */
    @Transactional
    public TransactionResponse approveTransaction(UUID transactionId, ApproveTransactionRequest request, User signatory) {
        Transaction transaction = getTransactionOrThrow(transactionId);

        validateSignatoryCanAct(transaction, signatory);

        // Verify OTP (OTP must have been generated and is unused)
        otpService.verifyOTP(transactionId, request.getOtpCode(), signatory);

        // Record approval
        TransactionApproval approval = approvalRepository
            .findByTransactionAndSignatory(transaction, signatory)
            .orElseThrow(() -> new BusinessRuleException("No approval record found for this signatory"));

        approval.setStatus(ApprovalStatus.APPROVED);
        approval.setDecidedAt(LocalDateTime.now());
        approvalRepository.save(approval);

        log.info("[APPROVAL] Approved by {} on transaction {}", signatory.getEmail(), transactionId);

        // Check if required approvals met → execute
        long approvedCount = approvalRepository.countByTransactionAndStatus(transaction, ApprovalStatus.APPROVED);
        if (approvedCount >= transaction.getAccount().getRequiredApprovals()) {
            executeTransaction(transaction);
        }

        return toResponse(transactionRepository.findById(transactionId).orElseThrow(), signatory);
    }

    // ============================================================
    //  REJECT
    // ============================================================

    /**
     * Reject a transaction after verifying OTP.
     * Immediately cancels the transaction and restores nothing (no balance was deducted yet).
     */
    @Transactional
    public TransactionResponse rejectTransaction(UUID transactionId, RejectTransactionRequest request, User signatory) {
        Transaction transaction = getTransactionOrThrow(transactionId);

        validateSignatoryCanAct(transaction, signatory);

        // Verify OTP
        otpService.verifyOTP(transactionId, request.getOtpCode(), signatory);

        // Record rejection
        TransactionApproval approval = approvalRepository
            .findByTransactionAndSignatory(transaction, signatory)
            .orElseThrow(() -> new BusinessRuleException("No approval record found for this signatory"));

        approval.setStatus(ApprovalStatus.REJECTED);
        approval.setRejectionReason(request.getReason());
        approval.setDecidedAt(LocalDateTime.now());
        approvalRepository.save(approval);

        // Cancel the transaction immediately
        transaction.setStatus(TransactionStatus.CANCELLED);
        transactionRepository.save(transaction);

        log.info("[REJECTION] Transaction {} CANCELLED by {}", transactionId, signatory.getEmail());

        return toResponse(transaction, signatory);
    }

    // ============================================================
    //  EXECUTION
    // ============================================================

    /**
     * Executes an approved transaction:
     * - Deducts balance from account.
     * - For MoMo: marks as COMPLETED.
     * - For Cash: generates 8-digit withdrawal code, marks as APPROVED (pending physical pickup).
     */
    @Transactional
    public void executeTransaction(Transaction transaction) {
        JointAccount account = transaction.getAccount();

        // Final balance check
        if (account.getBalance().compareTo(transaction.getAmount()) < 0) {
            transaction.setStatus(TransactionStatus.CANCELLED);
            transactionRepository.save(transaction);
            throw new BusinessRuleException("Insufficient balance at time of execution");
        }

        // Deduct amount
        account.setBalance(account.getBalance().subtract(transaction.getAmount()));
        accountRepository.save(account);

        if (transaction.getType() == TransactionType.MOMO_TRANSFER) {
            transaction.setStatus(TransactionStatus.COMPLETED);
            log.info("[EXECUTION] MoMo transfer {} completed for GHS {}", transaction.getId(), transaction.getAmount());
        } else if (transaction.getType() == TransactionType.CASH_WITHDRAWAL) {
            String withdrawalCode = generateWithdrawalCode();
            transaction.setWithdrawalCode(withdrawalCode);
            transaction.setWithdrawalCodeExpiresAt(LocalDateTime.now().plusHours(24));
            transaction.setStatus(TransactionStatus.APPROVED); // Awaiting physical withdrawal
            log.info("[EXECUTION] Cash withdrawal {} approved. Code: {}", transaction.getId(), withdrawalCode);
        }

        transaction.setExecutedAt(LocalDateTime.now());
        transactionRepository.save(transaction);
    }

    // ============================================================
    //  BANKER: VERIFY WITHDRAWAL
    // ============================================================

    /**
     * Banker looks up a withdrawal code to verify it before handing out cash.
     */
    public WithdrawalVerifyResponse verifyWithdrawalCode(String code) {
        Transaction transaction = transactionRepository.findByWithdrawalCode(code)
            .orElseThrow(() -> new ResourceNotFoundException("Invalid withdrawal code"));

        WithdrawalVerifyResponse response = new WithdrawalVerifyResponse();
        response.setTransactionId(transaction.getId());
        response.setAccountName(transaction.getAccount().getAccountName());
        response.setAccountNumber(transaction.getAccount().getAccountNumber());
        response.setAmount(transaction.getAmount());
        response.setInitiatorName(transaction.getInitiator().getFullName());
        response.setStatus(transaction.getStatus());
        response.setCodeExpiresAt(transaction.getWithdrawalCodeExpiresAt());
        response.setExpired(LocalDateTime.now().isAfter(transaction.getWithdrawalCodeExpiresAt()));
        return response;
    }

    /**
     * Banker marks a withdrawal as physically completed.
     */
    @Transactional
    public TransactionResponse completeWithdrawal(String code) {
        Transaction transaction = transactionRepository.findByWithdrawalCode(code)
            .orElseThrow(() -> new ResourceNotFoundException("Invalid withdrawal code"));

        if (transaction.getStatus() != TransactionStatus.APPROVED) {
            throw new BusinessRuleException("Transaction is not in APPROVED state. Current: " + transaction.getStatus());
        }

        if (LocalDateTime.now().isAfter(transaction.getWithdrawalCodeExpiresAt())) {
            throw new BusinessRuleException("Withdrawal code has expired");
        }

        transaction.setStatus(TransactionStatus.WITHDRAWN);
        transactionRepository.save(transaction);

        log.info("[WITHDRAWAL] Transaction {} marked as WITHDRAWN", transaction.getId());
        return toResponse(transaction, transaction.getInitiator());
    }

    // ============================================================
    //  QUERIES
    // ============================================================

    public List<TransactionResponse> getTransactionsForUser(User user) {
        return transactionRepository.findByInitiatorOrderByCreatedAtDesc(user)
            .stream()
            .map(t -> toResponse(t, user))
            .collect(Collectors.toList());
    }

    public List<TransactionResponse> getPendingTransactionsForSignatory(User user) {
        return transactionRepository.findPendingTransactionsForSignatory(user)
            .stream()
            .map(t -> toResponse(t, user))
            .collect(Collectors.toList());
    }

    public List<TransactionResponse> getAllTransactions() {
        return transactionRepository.findAllByOrderByCreatedAtDesc()
            .stream()
            .map(t -> toResponse(t, null))
            .collect(Collectors.toList());
    }

    public TransactionResponse getTransactionById(UUID id, User currentUser) {
        Transaction transaction = getTransactionOrThrow(id);
        return toResponse(transaction, currentUser);
    }

    // ============================================================
    //  HELPERS & MAPPING
    // ============================================================

    private Transaction getTransactionOrThrow(UUID id) {
        return transactionRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Transaction not found: " + id));
    }

    private void validateSignatoryCanAct(Transaction transaction, User signatory) {
        if (transaction.getStatus() != TransactionStatus.PENDING) {
            throw new BusinessRuleException("Transaction is no longer pending. Status: " + transaction.getStatus());
        }

        // RULE: Initiator cannot approve their own transaction
        if (transaction.getInitiator().getId().equals(signatory.getId())) {
            throw new BusinessRuleException("You cannot approve or reject your own transaction");
        }

        // RULE: Must be a signatory on the account
        boolean isSignatory = transaction.getAccount().getSignatories()
            .stream().anyMatch(s -> s.getId().equals(signatory.getId()));
        if (!isSignatory) {
            throw new BusinessRuleException("You are not a signatory on this account");
        }

        // RULE: Cannot act twice
        approvalRepository.findByTransactionAndSignatory(transaction, signatory)
            .ifPresent(existing -> {
                if (existing.getStatus() != ApprovalStatus.PENDING) {
                    throw new BusinessRuleException("You have already " + existing.getStatus() + " this transaction");
                }
            });
    }

    /**
     * Maps a Transaction entity to a TransactionResponse DTO.
     * Withdrawal code is ONLY included for the initiator.
     */
    public TransactionResponse toResponse(Transaction transaction, User currentUser) {
        TransactionResponse dto = new TransactionResponse();
        dto.setId(transaction.getId());
        dto.setType(transaction.getType());
        dto.setStatus(transaction.getStatus());
        dto.setAmount(transaction.getAmount());
        dto.setDescription(transaction.getDescription());
        dto.setMomoNumber(transaction.getMomoNumber());
        dto.setMomoRecipientName(transaction.getMomoRecipientName());
        dto.setMomoNetwork(transaction.getMomoNetwork());
        dto.setAccountId(transaction.getAccount().getId());
        dto.setAccountNumber(transaction.getAccount().getAccountNumber());
        dto.setAccountName(transaction.getAccount().getAccountName());
        dto.setInitiatorName(transaction.getInitiator().getFullName());
        dto.setInitiatorId(transaction.getInitiator().getId());
        dto.setRequiredApprovals(transaction.getAccount().getRequiredApprovals());
        dto.setCreatedAt(transaction.getCreatedAt());
        dto.setExecutedAt(transaction.getExecutedAt());

        // SECURITY: Only show withdrawal code to the initiator
        boolean isInitiator = currentUser != null &&
            currentUser.getId().equals(transaction.getInitiator().getId());
        if (isInitiator && transaction.getWithdrawalCode() != null) {
            dto.setWithdrawalCode(transaction.getWithdrawalCode());
            dto.setWithdrawalCodeExpiresAt(transaction.getWithdrawalCodeExpiresAt());
        }

        // Build approval list
        List<ApprovalDTO> approvalDTOs = approvalRepository.findByTransaction(transaction)
            .stream()
            .map(a -> {
                ApprovalDTO adto = new ApprovalDTO();
                adto.setId(a.getId());
                adto.setSignatoryId(a.getSignatory().getId());
                adto.setSignatoryName(a.getSignatory().getFullName());
                adto.setStatus(a.getStatus());
                adto.setRejectionReason(a.getRejectionReason());
                adto.setDecidedAt(a.getDecidedAt());
                return adto;
            }).collect(Collectors.toList());

        dto.setApprovals(approvalDTOs);

        long approvedCount = approvalDTOs.stream()
            .filter(a -> a.getStatus() == ApprovalStatus.APPROVED).count();
        dto.setApprovedCount((int) approvedCount);

        // Can current user approve?
        if (currentUser != null && !isInitiator) {
            boolean isSignatory = transaction.getAccount().getSignatories()
                .stream().anyMatch(s -> s.getId().equals(currentUser.getId()));
            boolean hasActed = approvalDTOs.stream()
                .anyMatch(a -> a.getSignatoryId().equals(currentUser.getId()) &&
                    a.getStatus() != ApprovalStatus.PENDING);
            dto.setCanApprove(isSignatory && !hasActed && transaction.getStatus() == TransactionStatus.PENDING);
            dto.setHasApproved(approvalDTOs.stream()
                .anyMatch(a -> a.getSignatoryId().equals(currentUser.getId()) &&
                    a.getStatus() == ApprovalStatus.APPROVED));
        }

        return dto;
    }

    private String generateWithdrawalCode() {
        // 8-digit numeric code
        return String.format("%08d", new Random().nextInt(100_000_000));
    }

    public DashboardStatsResponse getDashboardStats() {
        List<Transaction> all = transactionRepository.findAll();
        DashboardStatsResponse stats = new DashboardStatsResponse();
        stats.setTotalTransactions(all.size());
        stats.setPendingTransactions(all.stream().filter(t -> t.getStatus() == TransactionStatus.PENDING).count());
        stats.setApprovedTransactions(all.stream().filter(t -> t.getStatus() == TransactionStatus.APPROVED).count());
        stats.setCancelledTransactions(all.stream().filter(t -> t.getStatus() == TransactionStatus.CANCELLED).count());
        stats.setCompletedTransactions(all.stream().filter(t -> t.getStatus() == TransactionStatus.COMPLETED).count());
        stats.setWithdrawnTransactions(all.stream().filter(t -> t.getStatus() == TransactionStatus.WITHDRAWN).count());
        stats.setTotalVolume(all.stream()
            .filter(t -> t.getStatus() == TransactionStatus.COMPLETED || t.getStatus() == TransactionStatus.WITHDRAWN)
            .map(Transaction::getAmount)
            .reduce(BigDecimal.ZERO, BigDecimal::add));
        return stats;
    }
}
