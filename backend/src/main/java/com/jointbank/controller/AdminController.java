package com.jointbank.controller;

import com.jointbank.dto.*;
import com.jointbank.service.AdminService;
import com.jointbank.service.TransactionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@PreAuthorize("hasRole('BANKER')")
public class AdminController {

    private final AdminService adminService;
    private final TransactionService transactionService;

    // ============================================================
    //  ORGANIZATIONS
    // ============================================================

    @GetMapping("/organizations")
    public ResponseEntity<List<OrganizationResponse>> getOrganizations() {
        return ResponseEntity.ok(adminService.getAllOrganizations());
    }

    @PostMapping("/organizations")
    public ResponseEntity<OrganizationResponse> createOrganization(
        @Valid @RequestBody CreateOrganizationRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(adminService.createOrganization(request));
    }

    @GetMapping("/organizations/{id}")
    public ResponseEntity<OrganizationResponse> getOrganization(@PathVariable UUID id) {
        return ResponseEntity.ok(adminService.getOrganizationById(id));
    }

    @PutMapping("/organizations/{id}")
    public ResponseEntity<OrganizationResponse> updateOrganization(
        @PathVariable UUID id,
        @Valid @RequestBody UpdateOrganizationRequest request
    ) {
        return ResponseEntity.ok(adminService.updateOrganization(id, request));
    }

    // ============================================================
    //  WITHDRAWAL VERIFICATION
    // ============================================================

    /** GET /api/admin/withdrawals/verify?code=12345678 */
    @GetMapping("/withdrawals/verify")
    public ResponseEntity<WithdrawalVerifyResponse> verifyWithdrawalCode(@RequestParam String code) {
        return ResponseEntity.ok(transactionService.verifyWithdrawalCode(code));
    }

    /** POST /api/admin/withdrawals/complete?code=12345678 */
    @PostMapping("/withdrawals/complete")
    public ResponseEntity<TransactionResponse> completeWithdrawal(@RequestParam String code) {
        return ResponseEntity.ok(transactionService.completeWithdrawal(code));
    }
}
