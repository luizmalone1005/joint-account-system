package com.jointbank.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class UpdateOrganizationRequest {
    @NotBlank
    private String name;

    private String description;

    private String registrationNumber;
}
