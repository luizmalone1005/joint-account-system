package com.jointbank.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

import java.util.List;
import java.util.UUID;

@Data
public class UpdateAccountRequest {
    @NotBlank
    private String accountName;

    @Min(1)
    private int requiredApprovals;

    private List<UUID> signatoryIds;
}
