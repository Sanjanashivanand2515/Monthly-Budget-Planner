package com.budget.dao;

import com.budget.model.PlannedExpense;
import com.budget.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class PlannedExpenseDAO {

    public static final String[] PLANNED_CATEGORIES = {
        "Food",
        "Travel",
        "Shopping",
        "Education",
        "Bills",
        "Entertainment",
        "Others"
    };

    public static boolean isValidCategory(String cat) {
        if (cat == null) return false;
        for (String allowed : PLANNED_CATEGORIES) {
            if (allowed.equals(cat)) return true;
        }
        return false;
    }

    public void addPlannedExpense(PlannedExpense p) throws SQLException {
        String sql = "INSERT INTO planned_expenses "
                   + "(user_id, expense_name, category, planned_amount, planned_date, month_key) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, p.getUserId());
            ps.setString(2, p.getExpenseName());
            ps.setString(3, p.getCategory());
            ps.setBigDecimal(4, p.getPlannedAmount());
            ps.setDate(5, Date.valueOf(p.getPlannedDate()));
            ps.setString(6, p.getMonthKey());
            ps.executeUpdate();
        }
    }

    public void updatePlannedExpense(PlannedExpense p) throws SQLException {
        String sql = "UPDATE planned_expenses SET expense_name = ?, category = ?, "
                   + "planned_amount = ?, planned_date = ?, month_key = ? "
                   + "WHERE planned_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getExpenseName());
            ps.setString(2, p.getCategory());
            ps.setBigDecimal(3, p.getPlannedAmount());
            ps.setDate(4, Date.valueOf(p.getPlannedDate()));
            ps.setString(5, p.getMonthKey());
            ps.setInt(6, p.getPlannedId());
            ps.setInt(7, p.getUserId());
            ps.executeUpdate();
        }
    }

    public void deletePlannedExpense(int plannedId, int userId) throws SQLException {
        String sql = "DELETE FROM planned_expenses WHERE planned_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plannedId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    public PlannedExpense findById(int plannedId, int userId) throws SQLException {
        String sql = "SELECT planned_id, user_id, expense_name, category, planned_amount, planned_date, month_key "
                   + "FROM planned_expenses WHERE planned_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plannedId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public List<PlannedExpense> getByMonth(int userId, String monthKey) throws SQLException {
        String sql = "SELECT planned_id, user_id, expense_name, category, planned_amount, planned_date, month_key "
                   + "FROM planned_expenses WHERE user_id = ? AND month_key = ? "
                   + "ORDER BY planned_date ASC, planned_id DESC";
        List<PlannedExpense> list = new ArrayList<>();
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

    public BigDecimal getTotalPlanned(int userId, String monthKey) throws SQLException {
        String sql = "SELECT COALESCE(SUM(planned_amount), 0) AS total "
                   + "FROM planned_expenses WHERE user_id = ? AND month_key = ?";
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
        String sql = "SELECT category, COALESCE(SUM(planned_amount), 0) AS total "
                   + "FROM planned_expenses WHERE user_id = ? AND month_key = ? "
                   + "GROUP BY category ORDER BY total DESC";
        Map<String, BigDecimal> map = new LinkedHashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getString("category"), rs.getBigDecimal("total"));
                }
            }
        }
        return map;
    }

    private PlannedExpense mapRow(ResultSet rs) throws SQLException {
        return new PlannedExpense(
            rs.getInt("planned_id"),
            rs.getInt("user_id"),
            rs.getString("expense_name"),
            rs.getString("category"),
            rs.getBigDecimal("planned_amount"),
            rs.getDate("planned_date").toLocalDate(),
            rs.getString("month_key")
        );
    }
}
