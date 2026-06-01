package com.jointbank.dto;

import com.jointbank.enums.ApprovalStatus;
import lombok.Data;
import java.time.LocalDateTime;
import java.util.UUID;

@Data
public class ApprovalDTO {
    private UUID id;
    private String signatoryName;
    private UUID signatoryId;
    private ApprovalStatus status;
    private String rejectionReason;
    private LocalDateTime decidedAt;
}
