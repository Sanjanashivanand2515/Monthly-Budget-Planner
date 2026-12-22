package com.budget.dao;

import com.budget.model.BudgetCategory;
import com.budget.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class BudgetDAO {

    public static final String[] DEFAULT_CATEGORIES = {
        "Food & Groceries",
        "Housing & Rent",
        "Transport",
        "Education",
        "Utilities",
        "Healthcare",
        "Entertainment",
        "Shopping",
        "Other"
    };

    public void saveMonthlyBudget(int userId, String monthKey, BigDecimal totalBudget) throws SQLException {
        String sql = "INSERT INTO monthly_budget (user_id, month_key, total_budget) VALUES (?, ?, ?) "
                   + "ON DUPLICATE KEY UPDATE total_budget = VALUES(total_budget)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            ps.setBigDecimal(3, totalBudget);
            ps.executeUpdate();
        }
    }

    public BigDecimal getMonthlyBudget(int userId, String monthKey) throws SQLException {
        String sql = "SELECT total_budget FROM monthly_budget WHERE user_id = ? AND month_key = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getBigDecimal("total_budget") : BigDecimal.ZERO;
            }
        }
    }

    public void saveCategoryLimit(int userId, String categoryName, String monthKey, BigDecimal limitAmount) throws SQLException {
        String sql = "INSERT INTO budget_categories (user_id, category_name, month_key, limit_amount) VALUES (?, ?, ?, ?) "
                   + "ON DUPLICATE KEY UPDATE limit_amount = VALUES(limit_amount)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, categoryName);
            ps.setString(3, monthKey);
            ps.setBigDecimal(4, limitAmount);
            ps.executeUpdate();
        }
    }

    public Integer findCategoryId(int userId, String categoryName, String monthKey) throws SQLException {
        String sql = "SELECT category_id FROM budget_categories WHERE user_id = ? AND category_name = ? AND month_key = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, categoryName);
            ps.setString(3, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt("category_id") : null;
            }
        }
    }

    public List<BudgetCategory> getCategoriesWithSpent(int userId, String monthKey, Map<String, BigDecimal> spentByCat) throws SQLException {
        String sql = "SELECT category_id, user_id, category_name, month_key, limit_amount "
                   + "FROM budget_categories WHERE user_id = ? AND month_key = ? ORDER BY category_name ASC";
        List<BudgetCategory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, monthKey);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BudgetCategory cat = new BudgetCategory(
                        rs.getInt("category_id"),
                        rs.getInt("user_id"),
                        rs.getString("category_name"),
                        rs.getString("month_key"),
                        rs.getBigDecimal("limit_amount")
                    );
                    cat.setSpentAmount(spentByCat.getOrDefault(cat.getCategoryName(), BigDecimal.ZERO));
                    list.add(cat);
                }
            }
        }
        return list;
    }

    public void deleteCategoryLimit(int categoryId, int userId) throws SQLException {
        String sql = "DELETE FROM budget_categories WHERE category_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }
}
