package com.jointbank.dto;

import com.jointbank.enums.TransactionStatus;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Data
public class WithdrawalVerifyResponse {
    private UUID transactionId;
    private String accountName;
    private String accountNumber;
    private BigDecimal amount;
    private String initiatorName;
    private TransactionStatus status;
    private LocalDateTime codeExpiresAt;
    private boolean expired;
}
