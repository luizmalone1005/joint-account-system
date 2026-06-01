package com.jointbank.dto;

import lombok.Data;
import java.math.BigDecimal;

@Data
public class DashboardStatsResponse {
    private long totalTransactions;
    private long pendingTransactions;
    private long approvedTransactions;
    private long cancelledTransactions;
    private long completedTransactions;
    private long withdrawnTransactions;
    private BigDecimal totalVolume;
}
