package com.jointbank.repository;

import com.jointbank.entity.JointAccount;
import com.jointbank.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface JointAccountRepository extends JpaRepository<JointAccount, UUID> {

    Optional<JointAccount> findByAccountNumber(String accountNumber);

    /** All accounts where this user is a signatory */
    @Query("SELECT a FROM JointAccount a JOIN a.signatories s WHERE s = :user")
    List<JointAccount> findBySignatory(@Param("user") User user);

    boolean existsByAccountNumber(String accountNumber);
}
