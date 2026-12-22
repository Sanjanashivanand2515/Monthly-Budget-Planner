package com.budget.model;

import java.math.BigDecimal;
import java.time.LocalDate;

public class PlannedExpense {
    private int plannedId;
    private int userId;
    private String expenseName;
    private String category;
    private BigDecimal plannedAmount;
    private LocalDate plannedDate;
    private String monthKey;

    public PlannedExpense() {}

    public PlannedExpense(int plannedId, int userId, String expenseName, String category,
                          BigDecimal plannedAmount, LocalDate plannedDate, String monthKey) {
        this.plannedId = plannedId;
        this.userId = userId;
        this.expenseName = expenseName;
        this.category = category;
        this.plannedAmount = plannedAmount;
        this.plannedDate = plannedDate;
        this.monthKey = monthKey;
    }

    public int getPlannedId() { return plannedId; }
    public void setPlannedId(int plannedId) { this.plannedId = plannedId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getExpenseName() { return expenseName; }
    public void setExpenseName(String expenseName) { this.expenseName = expenseName; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public BigDecimal getPlannedAmount() { return plannedAmount; }
    public void setPlannedAmount(BigDecimal plannedAmount) { this.plannedAmount = plannedAmount; }

    public LocalDate getPlannedDate() { return plannedDate; }
    public void setPlannedDate(LocalDate plannedDate) { this.plannedDate = plannedDate; }

    public String getMonthKey() { return monthKey; }
    public void setMonthKey(String monthKey) { this.monthKey = monthKey; }
}
