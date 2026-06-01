package com.jointbank.dto;

import lombok.Data;
import java.util.UUID;

@Data
public class SignatoryDTO {
    private UUID id;
    private String fullName;
    private String email;
    private String phoneNumber;
}
