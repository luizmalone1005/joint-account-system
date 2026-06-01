package com.jointbank.repository;

import com.jointbank.entity.Transaction;
import com.jointbank.entity.TransactionOTP;
import com.jointbank.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface TransactionOTPRepository extends JpaRepository<TransactionOTP, UUID> {

    Optional<TransactionOTP> findByTransactionAndSignatory(Transaction transaction, User signatory);

    /** Find the most recent unused OTP for a signatory on a transaction */
    Optional<TransactionOTP> findTopByTransactionAndSignatoryAndUsedFalseOrderByCreatedAtDesc(
        Transaction transaction, User signatory);
}
