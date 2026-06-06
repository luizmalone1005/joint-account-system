package com.jointbank.dto;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Data
public class AccountResponse {
    private UUID id;
    private String accountNumber;
    private String accountName;
    private BigDecimal balance;
    private int requiredApprovals;
    private String status;
    private int totalSignatories;
    private String organizationName;
    private UUID organizationId;
    private List<SignatoryDTO> signatories;
    private LocalDateTime createdAt;
}
