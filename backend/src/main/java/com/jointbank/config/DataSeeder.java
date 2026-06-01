package com.jointbank.config;

import com.jointbank.entity.*;
import com.jointbank.enums.UserRole;
import com.jointbank.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;

/**
 * Seeds the database with test data on first startup.
 * Only runs if no users exist.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class DataSeeder implements CommandLineRunner {

    private final UserRepository userRepository;
    private final OrganizationRepository organizationRepository;
    private final JointAccountRepository accountRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) {
        if (userRepository.count() > 0) {
            log.info("[SEEDER] Data already exists. Skipping seed.");
            return;
        }

        log.info("[SEEDER] Seeding test data...");

        // --- Banker ---
        User banker = User.builder()
            .fullName("Ama Owusu (Banker)")
            .email("banker@jointbank.com")
            .password(passwordEncoder.encode("password123"))
            .role(UserRole.BANKER)
            .phoneNumber("0244000001")
            .build();
        userRepository.save(banker);

        // --- Signatories ---
        User sig1 = User.builder()
            .fullName("Kwame Asante")
            .email("kwame@jointbank.com")
            .password(passwordEncoder.encode("password123"))
            .role(UserRole.SIGNATORY)
            .phoneNumber("0244111111")
            .build();

        User sig2 = User.builder()
            .fullName("Abena Mensah")
            .email("abena@jointbank.com")
            .password(passwordEncoder.encode("password123"))
            .role(UserRole.SIGNATORY)
            .phoneNumber("0244222222")
            .build();

        User sig3 = User.builder()
            .fullName("Kofi Boateng")
            .email("kofi@jointbank.com")
            .password(passwordEncoder.encode("password123"))
            .role(UserRole.SIGNATORY)
            .phoneNumber("0244333333")
            .build();

        userRepository.saveAll(List.of(sig1, sig2, sig3));

        // --- Organization ---
        Organization org = Organization.builder()
            .name("Kumasi Traders Association")
            .description("A collective of market traders in Kumasi")
            .registrationNumber("KTA-2023-001")
            .build();
        organizationRepository.save(org);

        // --- Joint Account (requires 2 of 3 approvals) ---
        JointAccount account = JointAccount.builder()
            .accountNumber("JNT000000001")
            .accountName("KTA Operating Fund")
            .balance(new BigDecimal("50000.00"))
            .requiredApprovals(2)
            .organization(org)
            .signatories(List.of(sig1, sig2, sig3))
            .build();
        accountRepository.save(account);

        log.info("[SEEDER] ✅ Seed complete!");
        log.info("[SEEDER] Banker:     banker@jointbank.com / password123");
        log.info("[SEEDER] Signatory1: kwame@jointbank.com  / password123");
        log.info("[SEEDER] Signatory2: abena@jointbank.com  / password123");
        log.info("[SEEDER] Signatory3: kofi@jointbank.com   / password123");
        log.info("[SEEDER] Account:    JNT000000001 — Balance: GHS 50,000.00");
    }
}
