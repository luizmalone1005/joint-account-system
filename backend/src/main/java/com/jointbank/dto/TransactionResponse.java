package com.jointbank.dto;

import com.jointbank.enums.TransactionStatus;
import com.jointbank.enums.TransactionType;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Data
public class TransactionResponse {
    private UUID id;
    private TransactionType type;
    private TransactionStatus status;
    private BigDecimal amount;
    private String description;
    private String momoNumber;
    private String momoRecipientName;
    private String momoNetwork;
    private String withdrawalCode;
    private LocalDateTime withdrawalCodeExpiresAt;
    private UUID accountId;
    private String accountNumber;
    private String accountName;
    private String initiatorName;
    private UUID initiatorId;
    private int requiredApprovals;
    private int approvedCount;
    private List<ApprovalDTO> approvals;
    private LocalDateTime createdAt;
    private LocalDateTime executedAt;
    private boolean canApprove;
    private boolean hasApproved;
}
