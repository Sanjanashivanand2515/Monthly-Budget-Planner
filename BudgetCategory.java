package com.budget.model;

import java.math.BigDecimal;

public class BudgetCategory {
    private int categoryId;
    private int userId;
    private String categoryName;
    private String monthKey;
    private BigDecimal limitAmount;
    private BigDecimal spentAmount = BigDecimal.ZERO;

    public BudgetCategory() {}

    public BudgetCategory(int categoryId, int userId, String categoryName,
                          String monthKey, BigDecimal limitAmount) {
        this.categoryId = categoryId;
        this.userId = userId;
        this.categoryName = categoryName;
        this.monthKey = monthKey;
        this.limitAmount = limitAmount;
    }

    public int getCategoryId() { return categoryId; }
    public int getUserId() { return userId; }
    public String getCategoryName() { return categoryName; }
    public String getMonthKey() { return monthKey; }
    public BigDecimal getLimitAmount() { return limitAmount; }

    public BigDecimal getSpentAmount() { return spentAmount; }
    public void setSpentAmount(BigDecimal spentAmount) { this.spentAmount = spentAmount; }

    public BigDecimal getRemainingAmount() {
        return limitAmount.subtract(spentAmount);
    }

    public boolean isOverBudget() {
        return limitAmount.compareTo(BigDecimal.ZERO) > 0 && spentAmount.compareTo(limitAmount) > 0;
    }
}
