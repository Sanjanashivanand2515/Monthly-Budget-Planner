package com.budget.model;

import java.math.BigDecimal;

public class MonthlyBudget {
    private int budgetId;
    private int userId;
    private String monthKey;
    private BigDecimal totalBudget;

    public MonthlyBudget(int budgetId, int userId, String monthKey, BigDecimal totalBudget) {
        this.budgetId = budgetId;
        this.userId = userId;
        this.monthKey = monthKey;
        this.totalBudget = totalBudget;
    }

    public int getBudgetId() { return budgetId; }
    public int getUserId() { return userId; }
    public String getMonthKey() { return monthKey; }
    public BigDecimal getTotalBudget() { return totalBudget; }
}
