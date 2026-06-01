package com.jointbank.repository;

import com.jointbank.entity.JointAccount;
import com.jointbank.entity.Transaction;
import com.jointbank.entity.User;
import com.jointbank.enums.TransactionStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface TransactionRepository extends JpaRepository<Transaction, UUID> {

    List<Transaction> findByAccountOrderByCreatedAtDesc(JointAccount account);

    List<Transaction> findByInitiatorOrderByCreatedAtDesc(User initiator);

    List<Transaction> findByStatusOrderByCreatedAtDesc(TransactionStatus status);

    List<Transaction> findAllByOrderByCreatedAtDesc();

    /** Transactions in accounts where the user is a signatory (for approval queue) */
    @Query("""
        SELECT t FROM Transaction t
        JOIN t.account a
        JOIN a.signatories s
        WHERE s = :user
        AND t.status = 'PENDING'
        AND t.initiator != :user
        ORDER BY t.createdAt DESC
    """)
    List<Transaction> findPendingTransactionsForSignatory(@Param("user") User user);

    Optional<Transaction> findByWithdrawalCode(String withdrawalCode);
}
