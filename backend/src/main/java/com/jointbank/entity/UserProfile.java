package com.jointbank.entity;

import jakarta.persistence.*;
import lombok.*;

import java.util.UUID;

/**
 * Extended profile information for a User.
 * Keeps core auth (User) separate from profile data.
 * One-to-one relationship with User.
 */
@Entity
@Table(name = "user_profiles")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserProfile {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private User user;

    /** Mobile Money phone number (used for MoMo transactions) */
    private String momoNumber;

    /** Physical address */
    private String address;

    /** National ID or passport number */
    private String nationalId;

    /** Profile picture URL (stored externally e.g. S3) */
    private String avatarUrl;

    /** Preferred notification channel: SMS, EMAIL */
    private String notificationChannel;

    @Builder.Default
    private boolean otpViaSms = true;

    @Builder.Default
    private boolean otpViaEmail = false;
}
