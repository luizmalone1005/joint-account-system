package com.jointbank.service;

import com.jointbank.dto.AccountResponse;
import com.jointbank.dto.CreateAccountRequest;
import com.jointbank.dto.SignatoryDTO;
import com.jointbank.dto.UpdateAccountRequest;
import com.jointbank.entity.JointAccount;
import com.jointbank.entity.Organization;
import com.jointbank.entity.User;
import com.jointbank.enums.AccountStatus;
import com.jointbank.exception.BusinessRuleException;
import com.jointbank.exception.ResourceNotFoundException;
import com.jointbank.repository.JointAccountRepository;
import com.jointbank.repository.OrganizationRepository;
import com.jointbank.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Random;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AccountService {

    private final JointAccountRepository accountRepository;
    private final OrganizationRepository organizationRepository;
    private final UserRepository userRepository;

    /**
     * Returns all accounts where the given user is a signatory.
     */
    public List<AccountResponse> getAccountsForUser(User user) {
        return accountRepository.findBySignatory(user)
            .stream()
            .map(this::toResponse)
            .collect(Collectors.toList());
    }

    /**
     * Returns all accounts (for banker dashboard).
     */
    public List<AccountResponse> getAllAccounts() {
        return accountRepository.findAll()
            .stream()
            .map(this::toResponse)
            .collect(Collectors.toList());
    }

    /**
     * Returns a single account by ID.
     */
    public AccountResponse getAccountById(UUID accountId) {
        return toResponse(getAccountOrThrow(accountId));
    }

    /**
     * Creates a new joint account. Validates that requiredApprovals <= total signatories.
     */
    @Transactional
    public AccountResponse createAccount(CreateAccountRequest request) {
        Organization org = organizationRepository.findById(request.getOrganizationId())
            .orElseThrow(() -> new ResourceNotFoundException("Organization not found"));

        List<User> signatories = userRepository.findAllById(request.getSignatoryIds());
        if (signatories.size() != request.getSignatoryIds().size()) {
            throw new BusinessRuleException("One or more signatory IDs are invalid");
        }

        if (request.getRequiredApprovals() > signatories.size()) {
            throw new BusinessRuleException(
                "Required approvals (" + request.getRequiredApprovals() +
                ") cannot exceed total signatories (" + signatories.size() + ")"
            );
        }

        JointAccount account = JointAccount.builder()
            .accountNumber(generateAccountNumber())
            .accountName(request.getAccountName())
            .balance(request.getInitialBalance())
            .requiredApprovals(request.getRequiredApprovals())
            .organization(org)
            .signatories(signatories)
            .build();

        return toResponse(accountRepository.save(account));
    }

    @Transactional
    public AccountResponse updateAccount(UUID accountId, UpdateAccountRequest request) {
        JointAccount account = getAccountOrThrow(accountId);
        List<User> signatories = account.getSignatories();

        if (request.getSignatoryIds() != null && !request.getSignatoryIds().isEmpty()) {
            signatories = userRepository.findAllById(request.getSignatoryIds());
            if (signatories.size() != request.getSignatoryIds().size()) {
                throw new BusinessRuleException("One or more signatory IDs are invalid");
            }
        }

        if (request.getRequiredApprovals() > signatories.size()) {
            throw new BusinessRuleException(
                "Required approvals (" + request.getRequiredApprovals() +
                ") cannot exceed total signatories (" + signatories.size() + ")"
            );
        }

        account.setAccountName(request.getAccountName());
        account.setRequiredApprovals(request.getRequiredApprovals());
        account.setSignatories(signatories);
        return toResponse(accountRepository.save(account));
    }

    @Transactional
    public AccountResponse updateStatus(UUID accountId, AccountStatus status) {
        JointAccount account = getAccountOrThrow(accountId);
        account.setStatus(status);
        return toResponse(accountRepository.save(account));
    }

    // ============================================================
    //  Mapping
    // ============================================================

    public AccountResponse toResponse(JointAccount account) {
        AccountResponse dto = new AccountResponse();
        dto.setId(account.getId());
        dto.setAccountNumber(account.getAccountNumber());
        dto.setAccountName(account.getAccountName());
        dto.setBalance(account.getBalance());
        dto.setRequiredApprovals(account.getRequiredApprovals());
        AccountStatus status = account.getStatus() != null ? account.getStatus() : AccountStatus.ACTIVE;
        dto.setStatus(status.name());
        dto.setTotalSignatories(account.getSignatories().size());
        dto.setOrganizationName(account.getOrganization().getName());
        dto.setOrganizationId(account.getOrganization().getId());
        dto.setCreatedAt(account.getCreatedAt());

        List<SignatoryDTO> signatoryDTOs = account.getSignatories().stream().map(s -> {
            SignatoryDTO sig = new SignatoryDTO();
            sig.setId(s.getId());
            sig.setFullName(s.getFullName());
            sig.setEmail(s.getEmail());
            sig.setPhoneNumber(s.getPhoneNumber());
            return sig;
        }).collect(Collectors.toList());

        dto.setSignatories(signatoryDTOs);
        return dto;
    }

    // ============================================================
    //  Helpers
    // ============================================================

    private String generateAccountNumber() {
        String prefix = "JNT";
        String digits = String.format("%09d", new Random().nextInt(1_000_000_000));
        String candidate = prefix + digits;
        // Regenerate if collision (extremely rare)
        while (accountRepository.existsByAccountNumber(candidate)) {
            digits = String.format("%09d", new Random().nextInt(1_000_000_000));
            candidate = prefix + digits;
        }
        return candidate;
    }

    private JointAccount getAccountOrThrow(UUID accountId) {
        return accountRepository.findById(accountId)
            .orElseThrow(() -> new ResourceNotFoundException("Account not found: " + accountId));
    }
}
