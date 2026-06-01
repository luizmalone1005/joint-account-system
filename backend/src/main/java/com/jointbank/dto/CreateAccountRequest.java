package com.jointbank.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

@Data
public class CreateAccountRequest {
    @NotBlank private String accountName;
    @NotNull private UUID organizationId;
    @Min(1) private int requiredApprovals;
    private List<UUID> signatoryIds;
    @DecimalMin("0.00") private BigDecimal initialBalance = BigDecimal.ZERO;
}
