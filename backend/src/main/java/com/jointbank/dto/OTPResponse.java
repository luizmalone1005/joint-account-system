package com.jointbank.dto;

import lombok.Data;
import java.time.LocalDateTime;
import java.util.UUID;

@Data
public class OTPResponse {
    private UUID transactionId;
    private String message;
    private LocalDateTime expiresAt;
    private String otpCode; // In production: sent via SMS. Returned here for dev/demo.
}
