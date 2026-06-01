package com.jointbank.service;

import com.jointbank.dto.OTPResponse;
import com.jointbank.entity.Transaction;
import com.jointbank.entity.TransactionOTP;
import com.jointbank.entity.User;
import com.jointbank.enums.TransactionStatus;
import com.jointbank.exception.BusinessRuleException;
import com.jointbank.exception.ResourceNotFoundException;
import com.jointbank.repository.TransactionOTPRepository;
import com.jointbank.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Random;
import java.util.UUID;

/**
 * Handles OTP generation (one per signatory per transaction) and verification.
 * OTPs expire after 5 minutes.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class OTPService {

    private static final int OTP_EXPIRY_MINUTES = 5;

    private final TransactionOTPRepository otpRepository;
    private final TransactionRepository transactionRepository;

    /**
     * Generates a 6-digit OTP for the current signatory on the given transaction.
     * Invalidates any previously unused OTP first.
     */
    @Transactional
    public OTPResponse generateOTP(UUID transactionId, User signatory) {
        Transaction transaction = transactionRepository.findById(transactionId)
            .orElseThrow(() -> new ResourceNotFoundException("Transaction not found: " + transactionId));

        // Validate transaction is still pending
        if (transaction.getStatus() != TransactionStatus.PENDING) {
            throw new BusinessRuleException("Transaction is no longer pending");
        }

        // Validate signatory is on this account (not initiator - they can't approve)
        boolean isSignatory = transaction.getAccount().getSignatories()
            .stream().anyMatch(s -> s.getId().equals(signatory.getId()));
        if (!isSignatory) {
            throw new BusinessRuleException("You are not a signatory on this account");
        }

        // Mark any existing unused OTP as used (invalidate)
        otpRepository.findTopByTransactionAndSignatoryAndUsedFalseOrderByCreatedAtDesc(transaction, signatory)
            .ifPresent(existing -> {
                existing.setUsed(true);
                otpRepository.save(existing);
            });

        // Generate new OTP
        String code = generateSixDigitOTP();
        LocalDateTime expiresAt = LocalDateTime.now().plusMinutes(OTP_EXPIRY_MINUTES);

        TransactionOTP otp = TransactionOTP.builder()
            .transaction(transaction)
            .signatory(signatory)
            .otpCode(code)
            .expiresAt(expiresAt)
            .used(false)
            .build();

        otpRepository.save(otp);

        // In production: send via SMS to signatory.getPhoneNumber()
        log.info("[OTP] Generated OTP {} for user {} on transaction {}", code, signatory.getEmail(), transactionId);

        OTPResponse response = new OTPResponse();
        response.setTransactionId(transactionId);
        response.setOtpCode(code); // Returned for dev/demo; remove in production
        response.setExpiresAt(expiresAt);
        response.setMessage("OTP sent to " + maskPhone(signatory.getPhoneNumber()));
        return response;
    }

    /**
     * Verifies that the OTP is valid for this signatory and transaction.
     * Marks OTP as used on success.
     */
    @Transactional
    public boolean verifyOTP(UUID transactionId, String otpCode, User signatory) {
        Transaction transaction = transactionRepository.findById(transactionId)
            .orElseThrow(() -> new ResourceNotFoundException("Transaction not found: " + transactionId));

        TransactionOTP otp = otpRepository
            .findTopByTransactionAndSignatoryAndUsedFalseOrderByCreatedAtDesc(transaction, signatory)
            .orElseThrow(() -> new BusinessRuleException("No active OTP found. Please request a new OTP."));

        if (otp.isExpired()) {
            throw new BusinessRuleException("OTP has expired. Please request a new OTP.");
        }

        if (!otp.getOtpCode().equals(otpCode)) {
            throw new BusinessRuleException("Invalid OTP code");
        }

        // Mark as used
        otp.setUsed(true);
        otpRepository.save(otp);

        return true;
    }

    // ============================================================
    //  Helpers
    // ============================================================

    private String generateSixDigitOTP() {
        return String.format("%06d", new Random().nextInt(1_000_000));
    }

    private String maskPhone(String phone) {
        if (phone == null || phone.length() < 4) return "****";
        return "****" + phone.substring(phone.length() - 4);
    }
}
