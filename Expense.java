package com.budget.model;

import java.math.BigDecimal;
import java.time.LocalDate;

public class Expense {
    private int expenseId;
    private int userId;
    private Integer categoryId;
    private String expenseName;
    private String categoryName;
    private BigDecimal amount;
    private LocalDate expenseDate;
    private String monthKey;
    private String notes;

    public Expense() {}

    public Expense(int expenseId, int userId, Integer categoryId, String expenseName,
                   String categoryName, BigDecimal amount, LocalDate expenseDate,
                   String monthKey, String notes) {
        this.expenseId = expenseId;
        this.userId = userId;
        this.categoryId = categoryId;
        this.expenseName = expenseName;
        this.categoryName = categoryName;
        this.amount = amount;
        this.expenseDate = expenseDate;
        this.monthKey = monthKey;
        this.notes = notes == null ? "" : notes;
    }

    public int getExpenseId() { return expenseId; }
    public void setExpenseId(int expenseId) { this.expenseId = expenseId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public Integer getCategoryId() { return categoryId; }
    public void setCategoryId(Integer categoryId) { this.categoryId = categoryId; }

    public String getExpenseName() { return expenseName; }
    public void setExpenseName(String expenseName) { this.expenseName = expenseName; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }

    public LocalDate getExpenseDate() { return expenseDate; }
    public void setExpenseDate(LocalDate expenseDate) { this.expenseDate = expenseDate; }

    public String getMonthKey() { return monthKey; }
    public void setMonthKey(String monthKey) { this.monthKey = monthKey; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
}
