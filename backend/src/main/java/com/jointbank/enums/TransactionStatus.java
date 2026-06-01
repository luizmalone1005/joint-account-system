package com.jointbank.enums;

public enum TransactionStatus {
    PENDING,       // Awaiting required approvals
    APPROVED,      // All required approvals received - executed
    CANCELLED,     // Rejected by at least one signatory
    COMPLETED,     // MoMo transfer completed
    WITHDRAWN      // Cash withdrawal physically completed at bank
}
