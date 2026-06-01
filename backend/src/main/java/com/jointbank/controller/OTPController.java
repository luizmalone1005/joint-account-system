package com.jointbank.controller;

import com.jointbank.dto.OTPResponse;
import com.jointbank.entity.User;
import com.jointbank.service.OTPService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/otp")
@RequiredArgsConstructor
public class OTPController {

    private final OTPService otpService;

    /**
     * POST /api/otp/generate?transactionId={id}
     * Generates a 6-digit OTP for the authenticated signatory.
     */
    @PostMapping("/generate")
    @PreAuthorize("hasRole('SIGNATORY')")
    public ResponseEntity<OTPResponse> generateOTP(
        @RequestParam UUID transactionId,
        @AuthenticationPrincipal User currentUser
    ) {
        return ResponseEntity.ok(otpService.generateOTP(transactionId, currentUser));
    }

    /**
     * POST /api/otp/verify
     * Standalone OTP verification (used before approve/reject).
     * Note: approve/reject endpoints call OTPService internally.
     */
    @PostMapping("/verify")
    @PreAuthorize("hasRole('SIGNATORY')")
    public ResponseEntity<Map<String, Object>> verifyOTP(
        @RequestParam UUID transactionId,
        @RequestParam String otpCode,
        @AuthenticationPrincipal User currentUser
    ) {
        boolean valid = otpService.verifyOTP(transactionId, otpCode, currentUser);
        return ResponseEntity.ok(Map.of("valid", valid, "message", "OTP verified successfully"));
    }
}
