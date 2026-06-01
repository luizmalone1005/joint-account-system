package com.jointbank.entity;

import com.jointbank.enums.TransactionStatus;
import com.jointbank.enums.TransactionType;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * Represents a financial transaction (MoMo transfer or Cash Withdrawal).
 *
 * Business Rules:
 * - Initiator cannot approve their own transaction.
 * - Any rejection immediately cancels the transaction.
 * - Required approvals must be met before execution.
 * - Cash withdrawals generate an 8-digit code after approval.
 * - Withdrawal codes expire after 24 hours.
 */
@Entity
@Table(name = "transactions")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Transaction {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TransactionType type;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private TransactionStatus status = TransactionStatus.PENDING;

    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal amount;

    private String description;

    // For MoMo transfers
    private String momoNumber;
    private String momoRecipientName;
    private String momoNetwork; // MTN, Vodafone, AirtelTigo

    // For Cash Withdrawals — only shown to initiator
    private String withdrawalCode;

    /** When the withdrawal code expires (24 hours after approval) */
    private LocalDateTime withdrawalCodeExpiresAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "account_id", nullable = false)
    private JointAccount account;

    /** The signatory who initiated this transaction */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "initiator_id", nullable = false)
    private User initiator;

    /** Approvals from each signatory */
    @OneToMany(mappedBy = "transaction", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @Builder.Default
    private List<TransactionApproval> approvals = new ArrayList<>();

    /** OTPs generated per signatory for this transaction */
    @OneToMany(mappedBy = "transaction", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @Builder.Default
    private List<TransactionOTP> otps = new ArrayList<>();

    @Column(updatable = false)
    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    private LocalDateTime executedAt;

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}
