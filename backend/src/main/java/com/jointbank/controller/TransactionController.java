package com.jointbank.controller;

import com.jointbank.dto.*;
import com.jointbank.entity.User;
import com.jointbank.service.TransactionService;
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
@RequestMapping("/api/transactions")
@RequiredArgsConstructor
public class TransactionController {

    private final TransactionService transactionService;

    /** GET /api/transactions — List transactions for current user */
    @GetMapping
    public ResponseEntity<List<TransactionResponse>> getTransactions(
        @AuthenticationPrincipal User currentUser,
        @RequestParam(defaultValue = "mine") String view
    ) {
        List<TransactionResponse> transactions = switch (currentUser.getRole()) {
            case BANKER -> transactionService.getAllTransactions();
            case SIGNATORY -> "pending".equals(view)
                ? transactionService.getPendingTransactionsForSignatory(currentUser)
                : transactionService.getTransactionsForUser(currentUser);
        };
        return ResponseEntity.ok(transactions);
    }

    /** GET /api/transactions/{id} */
    @GetMapping("/{id}")
    public ResponseEntity<TransactionResponse> getTransaction(
        @PathVariable UUID id,
        @AuthenticationPrincipal User currentUser
    ) {
        return ResponseEntity.ok(transactionService.getTransactionById(id, currentUser));
    }

    /** POST /api/transactions — Create a new transaction */
    @PostMapping
    @PreAuthorize("hasRole('SIGNATORY')")
    public ResponseEntity<TransactionResponse> createTransaction(
        @Valid @RequestBody CreateTransactionRequest request,
        @AuthenticationPrincipal User currentUser
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
            .body(transactionService.createTransaction(request, currentUser));
    }

    /** POST /api/transactions/{id}/approve */
    @PostMapping("/{id}/approve")
    @PreAuthorize("hasRole('SIGNATORY')")
    public ResponseEntity<TransactionResponse> approveTransaction(
        @PathVariable UUID id,
        @Valid @RequestBody ApproveTransactionRequest request,
        @AuthenticationPrincipal User currentUser
    ) {
        return ResponseEntity.ok(transactionService.approveTransaction(id, request, currentUser));
    }

    /** POST /api/transactions/{id}/reject */
    @PostMapping("/{id}/reject")
    @PreAuthorize("hasRole('SIGNATORY')")
    public ResponseEntity<TransactionResponse> rejectTransaction(
        @PathVariable UUID id,
        @Valid @RequestBody RejectTransactionRequest request,
        @AuthenticationPrincipal User currentUser
    ) {
        return ResponseEntity.ok(transactionService.rejectTransaction(id, request, currentUser));
    }

    /** GET /api/transactions/stats — Dashboard stats (Banker only) */
    @GetMapping("/stats")
    @PreAuthorize("hasRole('BANKER')")
    public ResponseEntity<DashboardStatsResponse> getStats() {
        return ResponseEntity.ok(transactionService.getDashboardStats());
    }
}
