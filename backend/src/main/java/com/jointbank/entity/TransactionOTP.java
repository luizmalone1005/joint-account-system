package com.jointbank.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * A one-time password generated for each signatory per transaction.
 * OTP expires after 5 minutes.
 * Each signatory must verify their OTP before approving/rejecting.
 */
@Entity
@Table(name = "transaction_otps",
    uniqueConstraints = @UniqueConstraint(columnNames = {"transaction_id", "signatory_id"}))
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TransactionOTP {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "transaction_id", nullable = false)
    private Transaction transaction;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "signatory_id", nullable = false)
    private User signatory;

    /** 6-digit OTP code */
    @Column(nullable = false)
    private String otpCode;

    /** OTP is valid for 5 minutes from creation */
    @Column(nullable = false)
    private LocalDateTime expiresAt;

    @Column(nullable = false)
    @Builder.Default
    private boolean used = false;

    @Column(updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
    }

    public boolean isExpired() {
        return LocalDateTime.now().isAfter(this.expiresAt);
    }

    public boolean isValid() {
        return !used && !isExpired();
    }
}
