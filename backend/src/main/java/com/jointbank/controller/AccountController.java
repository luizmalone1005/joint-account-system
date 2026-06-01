package com.jointbank.controller;

import com.jointbank.dto.AccountResponse;
import com.jointbank.dto.CreateAccountRequest;
import com.jointbank.entity.User;
import com.jointbank.service.AccountService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/accounts")
@RequiredArgsConstructor
public class AccountController {

    private final AccountService accountService;

    /** GET /api/accounts — Signatory sees their accounts; Banker sees all */
    @GetMapping
    public ResponseEntity<List<AccountResponse>> getAccounts(@AuthenticationPrincipal User currentUser) {
        List<AccountResponse> accounts = switch (currentUser.getRole()) {
            case BANKER -> accountService.getAllAccounts();
            case SIGNATORY -> accountService.getAccountsForUser(currentUser);
        };
        return ResponseEntity.ok(accounts);
    }

    /** GET /api/accounts/{id} */
    @GetMapping("/{id}")
    public ResponseEntity<AccountResponse> getAccount(@PathVariable UUID id) {
        return ResponseEntity.ok(accountService.getAccountById(id));
    }

    /** POST /api/accounts — Banker creates account */
    @PostMapping
    @PreAuthorize("hasRole('BANKER')")
    public ResponseEntity<AccountResponse> createAccount(@Valid @RequestBody CreateAccountRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(accountService.createAccount(request));
    }
}
