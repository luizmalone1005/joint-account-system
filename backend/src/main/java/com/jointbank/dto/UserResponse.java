package com.jointbank.dto;

import com.jointbank.enums.UserRole;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.UUID;

@Data
public class UserResponse {
    private UUID id;
    private String fullName;
    private String email;
    private String phoneNumber;
    private UserRole role;
    private boolean enabled;
    private LocalDateTime createdAt;
}
