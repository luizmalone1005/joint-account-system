package com.jointbank.repository;

import com.jointbank.entity.Transaction;
import com.jointbank.entity.TransactionApproval;
import com.jointbank.entity.User;
import com.jointbank.enums.ApprovalStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface TransactionApprovalRepository extends JpaRepository<TransactionApproval, UUID> {

    List<TransactionApproval> findByTransaction(Transaction transaction);

    Optional<TransactionApproval> findByTransactionAndSignatory(Transaction transaction, User signatory);

    long countByTransactionAndStatus(Transaction transaction, ApprovalStatus status);

    boolean existsByTransactionAndSignatory(Transaction transaction, User signatory);
}
