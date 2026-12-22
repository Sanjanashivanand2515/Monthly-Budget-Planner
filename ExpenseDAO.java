package com.budget.dao;

import com.budget.model.Expense;
import com.budget.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class ExpenseDAO {

    public void addExpense(Expense e) throws SQLException {
        String sql = "INSERT INTO expenses (user_id, category_id, expense_name, category_name, amount, expense_date, month_key, notes) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, e.getUserId());
            if (e.getCategoryId() != null) {
                ps.setInt(2, e.getCategoryId());
            } else {
                ps.setNull(2, Types.INTEGER);
            }
            ps.setString(3, e.getExpenseName());
            ps.setString(4, e.getCategoryName());
            ps.setBigDecimal(5, e.getAmount());
            ps.setDate(6, Date.valueOf(e.getExpenseDate()));
            ps.setString(7, e.getMonthKey());
            ps.setString(8, e.getNotes());
            ps.executeUpdate();
        }
    }

    public void updateExpense(Expense e) throws SQLException {
        String sql = "UPDATE expenses SET category_id = ?, expense_name = ?, category_name = ?, "
                   + "amount = ?, expense_date = ?, month_key = ?, notes = ? "
                   + "WHERE expense_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (e.getCategoryId() != null) {
                ps.setInt(1, e.getCategoryId());
            } else {
                ps.setNull(1, Types.INTEGER);
            }
            ps.setString(2, e.getExpenseName());
            ps.setString(3, e.getCategoryName());
            ps.setBigDecimal(4, e.getAmount());
            ps.setDate(5, Date.valueOf(e.getExpenseDate()));
            ps.setString(6, e.getMonthKey());
            ps.setString(7, e.getNotes());
            ps.setInt(8, e.getExpenseId());
            ps.setInt(9, e.getUserId());
            ps.executeUpdate();
        }
    }

    public void deleteExpense(int expenseId, int userId) throws SQLException {
        String sql = "DELETE FROM expenses WHERE expense_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, expenseId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    public Expense findById(int expenseId, int userId) throws SQLException {
        String sql = "SELECT * FROM expenses WHERE expense_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, expenseId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public List<Expense> getByMonth(int userId, String monthKey) throws SQLException {
        String sql = "SELECT * FROM expenses WHERE user_id = ? AND month_key = ? "
                   + "ORDER BY expense_date DESC, expense_id DESC";
        List<Expense> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public BigDecimal getTotalExpenses(int userId, String monthKey) throws SQLException {
        String sql = "SELECT COALESCE(SUM(amount), 0) AS total FROM expenses WHERE user_id = ? AND month_key = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getBigDecimal("total") : BigDecimal.ZERO;
            }
        }
    }

    public Map<String, BigDecimal> getCategoryTotals(int userId, String monthKey) throws SQLException {
        String sql = "SELECT category_name, COALESCE(SUM(amount), 0) AS total "
                   + "FROM expenses WHERE user_id = ? AND month_key = ? "
                   + "GROUP BY category_name ORDER BY total DESC";
        Map<String, BigDecimal> map = new LinkedHashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getString("category_name"), rs.getBigDecimal("total"));
                }
            }
        }
        return map;
    }

    private Expense mapRow(ResultSet rs) throws SQLException {
        int catIdRaw = rs.getInt("category_id");
        Integer catId = rs.wasNull() ? null : catIdRaw;
        return new Expense(
            rs.getInt("expense_id"),
            rs.getInt("user_id"),
            catId,
            rs.getString("expense_name"),
            rs.getString("category_name"),
            rs.getBigDecimal("amount"),
            rs.getDate("expense_date").toLocalDate(),
            rs.getString("month_key"),
            rs.getString("notes")
        );
    }
}
