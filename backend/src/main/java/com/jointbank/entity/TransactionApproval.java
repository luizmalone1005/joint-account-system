package com.jointbank.entity;

import com.jointbank.enums.ApprovalStatus;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Records each signatory's decision (APPROVE or REJECT) on a transaction.
 * One record per signatory per transaction.
 */
@Entity
@Table(name = "transaction_approvals",
    uniqueConstraints = @UniqueConstraint(columnNames = {"transaction_id", "signatory_id"}))
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TransactionApproval {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "transaction_id", nullable = false)
    private Transaction transaction;

    /** The signatory making this approval/rejection */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "signatory_id", nullable = false)
    private User signatory;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private ApprovalStatus status = ApprovalStatus.PENDING;

    private String rejectionReason;

    private LocalDateTime decidedAt;

    @Column(updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
    }
}
