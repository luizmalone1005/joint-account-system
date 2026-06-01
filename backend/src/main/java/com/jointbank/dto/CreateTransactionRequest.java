package com.jointbank.dto;

import com.jointbank.enums.TransactionType;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;
import java.util.UUID;

@Data
public class CreateTransactionRequest {
    @NotNull private UUID accountId;
    @NotNull private TransactionType type;
    @NotNull @DecimalMin("0.01") private BigDecimal amount;
    private String description;
    private String momoNumber;
    private String momoRecipientName;
    private String momoNetwork;
}
