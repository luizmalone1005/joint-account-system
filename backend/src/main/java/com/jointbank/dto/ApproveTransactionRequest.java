package com.jointbank.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class ApproveTransactionRequest {
    @NotBlank(message = "OTP code is required")
    private String otpCode;
}
