package com.jointbank;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * Main entry point for the Joint Account Banking System.
 * Scheduling is enabled for OTP expiry and withdrawal code expiry tasks.
 */
@SpringBootApplication
@EnableScheduling
public class JointAccountApplication {
    public static void main(String[] args) {
        SpringApplication.run(JointAccountApplication.class, args);
    }
}
