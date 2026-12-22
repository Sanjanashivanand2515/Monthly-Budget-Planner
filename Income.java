package com.budget.model;

import java.math.BigDecimal;
import java.time.LocalDate;

public class Income {
    private int incomeId;
    private int userId;
    private String source;
    private BigDecimal amount;
    private LocalDate incomeDate;
    private String monthKey;

    public Income() {}

    public Income(int incomeId, int userId, String source, BigDecimal amount,
                  LocalDate incomeDate, String monthKey) {
        this.incomeId = incomeId;
        this.userId = userId;
        this.source = source;
        this.amount = amount;
        this.incomeDate = incomeDate;
        this.monthKey = monthKey;
    }

    public int getIncomeId() { return incomeId; }
    public void setIncomeId(int incomeId) { this.incomeId = incomeId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getSource() { return source; }
    public void setSource(String source) { this.source = source; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }

    public LocalDate getIncomeDate() { return incomeDate; }
    public void setIncomeDate(LocalDate incomeDate) { this.incomeDate = incomeDate; }

    public String getMonthKey() { return monthKey; }
    public void setMonthKey(String monthKey) { this.monthKey = monthKey; }
}
