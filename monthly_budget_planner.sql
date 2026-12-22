-- Create Database
CREATE DATABASE IF NOT EXISTS monthly_budget_planner;
USE monthly_budget_planner;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Income Table
CREATE TABLE IF NOT EXISTS income (
    income_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    source VARCHAR(100) NOT NULL,
    amount DECIMAL(12, 2) NOT NULL CHECK (amount > 0),
    income_date DATE NOT NULL,
    month_key CHAR(7) NOT NULL, -- Format: YYYY-MM
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_income_user_month (user_id, month_key)
);

-- 3. Budget Categories Table (Category-wise spending limits)
CREATE TABLE IF NOT EXISTS budget_categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_name VARCHAR(50) NOT NULL,
    month_key CHAR(7) NOT NULL, -- Format: YYYY-MM
    limit_amount DECIMAL(12, 2) NOT NULL DEFAULT 0.00 CHECK (limit_amount >= 0),
    UNIQUE KEY uniq_user_cat_month (user_id, category_name, month_key),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 4. Monthly Budget Table (Overall monthly budget target)
CREATE TABLE IF NOT EXISTS monthly_budget (
    budget_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    month_key CHAR(7) NOT NULL, -- Format: YYYY-MM
    total_budget DECIMAL(12, 2) NOT NULL CHECK (total_budget >= 0),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uniq_user_month (user_id, month_key),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 5. Expenses Table
CREATE TABLE IF NOT EXISTS expenses (
    expense_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NULL,
    expense_name VARCHAR(100) NOT NULL,
    category_name VARCHAR(50) NOT NULL,
    amount DECIMAL(12, 2) NOT NULL CHECK (amount > 0),
    expense_date DATE NOT NULL,
    month_key CHAR(7) NOT NULL, -- Format: YYYY-MM
    notes VARCHAR(200) DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES budget_categories(category_id) ON DELETE SET NULL,
    INDEX idx_exp_user_month (user_id, month_key),
    INDEX idx_exp_date (expense_date)
);

-- 6. Planned Expenses Table (Monthly Budget Planning)
CREATE TABLE IF NOT EXISTS planned_expenses (
    planned_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    expense_name VARCHAR(100) NOT NULL,
    category ENUM('Food', 'Travel', 'Shopping', 'Education', 'Bills', 'Entertainment', 'Others') NOT NULL,
    planned_amount DECIMAL(12, 2) NOT NULL CHECK (planned_amount > 0),
    planned_date DATE NOT NULL,
    month_key CHAR(7) NOT NULL, -- Format: YYYY-MM
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_planned_user_month (user_id, month_key),
    INDEX idx_planned_category (category)
);
