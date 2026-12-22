package com.budget.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * JDBC helper class that connects Java Servlets/DAOs to MySQL.
 * Configure DB_URL, DB_USER, and DB_PASSWORD in Tomcat Environment Variables.
 */
public final class DBConnection {

    private static final String DEFAULT_URL =
        "jdbc:mysql://localhost:3306/monthly_budget_planner?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

    private DBConnection() {
    }

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver not found. Add mysql-connector-j JAR.", e);
        }

        String url = System.getenv().getOrDefault("DB_URL", DEFAULT_URL);
        String user = System.getenv().getOrDefault("DB_USER", "root");
        String password = System.getenv().getOrDefault("DB_PASSWORD", "");

        return DriverManager.getConnection(url, user, password);
    }
}
