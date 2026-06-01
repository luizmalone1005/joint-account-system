package com.jointbank.dto;

import lombok.Data;
import java.time.LocalDateTime;
import java.util.UUID;

@Data
public class OrganizationResponse {
    private UUID id;
    private String name;
    private String description;
    private String registrationNumber;
    private int accountCount;
    private LocalDateTime createdAt;
}
