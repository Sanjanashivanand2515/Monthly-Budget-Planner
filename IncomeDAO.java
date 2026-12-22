package com.budget.dao;

import com.budget.model.Income;
import com.budget.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class IncomeDAO {

    public void addIncome(Income income) throws SQLException {
        String sql = "INSERT INTO income (user_id, source, amount, income_date, month_key) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, income.getUserId());
            ps.setString(2, income.getSource());
            ps.setBigDecimal(3, income.getAmount());
            ps.setDate(4, Date.valueOf(income.getIncomeDate()));
            ps.setString(5, income.getMonthKey());
            ps.executeUpdate();
        }
    }

    public List<Income> getByMonth(int userId, String monthKey) throws SQLException {
        String sql = "SELECT income_id, user_id, source, amount, income_date, month_key "
                   + "FROM income WHERE user_id = ? AND month_key = ? ORDER BY income_date DESC, income_id DESC";
        List<Income> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Income(
                        rs.getInt("income_id"),
                        rs.getInt("user_id"),
                        rs.getString("source"),
                        rs.getBigDecimal("amount"),
                        rs.getDate("income_date").toLocalDate(),
                        rs.getString("month_key")
                    ));
                }
            }
        }
        return list;
    }

    public BigDecimal getTotalIncome(int userId, String monthKey) throws SQLException {
        String sql = "SELECT COALESCE(SUM(amount), 0) AS total FROM income WHERE user_id = ? AND month_key = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getBigDecimal("total") : BigDecimal.ZERO;
            }
        }
    }

    public void deleteIncome(int incomeId, int userId) throws SQLException {
        String sql = "DELETE FROM income WHERE income_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, incomeId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }
}
