package com.budget.servlet;

import com.budget.dao.BudgetDAO;
import com.budget.dao.ExpenseDAO;
import com.budget.dao.IncomeDAO;
import com.budget.dao.PlannedExpenseDAO;
import com.budget.model.BudgetCategory;
import com.budget.model.Expense;
import com.budget.model.PlannedExpense;
import com.budget.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.SQLException;
import java.time.YearMonth;
import java.util.List;
import java.util.Map;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    private final IncomeDAO incomeDAO = new IncomeDAO();
    private final ExpenseDAO expenseDAO = new ExpenseDAO();
    private final BudgetDAO budgetDAO = new BudgetDAO();
    private final PlannedExpenseDAO plannedDAO = new PlannedExpenseDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String monthKey = resolveMonth(req.getParameter("month"));
        try {
            // Existing actual income, expense, and budget data
            BigDecimal totalIncome = incomeDAO.getTotalIncome(user.getUserId(), monthKey);
            BigDecimal totalExpenses = expenseDAO.getTotalExpenses(user.getUserId(), monthKey);
            BigDecimal monthlyBudget = budgetDAO.getMonthlyBudget(user.getUserId(), monthKey);
            BigDecimal remainingBalance = totalIncome.subtract(totalExpenses);
            BigDecimal remainingBudget = monthlyBudget.subtract(totalExpenses);
            Map<String, BigDecimal> categoryTotals = expenseDAO.getCategoryTotals(user.getUserId(), monthKey);
            List<BudgetCategory> categories = budgetDAO.getCategoriesWithSpent(user.getUserId(), monthKey, categoryTotals);
            List<Expense> expenses = expenseDAO.getByMonth(user.getUserId(), monthKey);

            // Planned expenses & automatic remaining budget calculation
            BigDecimal totalPlannedExpenses = plannedDAO.getTotalPlanned(user.getUserId(), monthKey);
            BigDecimal remainingPlannedBudget = monthlyBudget.subtract(totalPlannedExpenses);
            Map<String, BigDecimal> plannedCategoryTotals = plannedDAO.getCategoryTotals(user.getUserId(), monthKey);
            List<PlannedExpense> plannedExpenses = plannedDAO.getByMonth(user.getUserId(), monthKey);

            BigDecimal budgetUsagePercent = BigDecimal.ZERO;
            if (monthlyBudget.compareTo(BigDecimal.ZERO) > 0) {
                budgetUsagePercent = totalPlannedExpenses
                    .multiply(BigDecimal.valueOf(100))
                    .divide(monthlyBudget, 1, RoundingMode.HALF_UP);
            }

            String budgetStatus;
            String budgetStatusClass;
            if (monthlyBudget.compareTo(BigDecimal.ZERO) <= 0) {
                if (totalPlannedExpenses.compareTo(BigDecimal.ZERO) > 0) {
                    budgetStatus = "Budget Exceeded";
                    budgetStatusClass = "exceeded";
                } else {
                    budgetStatus = "No Budget Set";
                    budgetStatusClass = "unset";
                }
            } else {
                int cmp = totalPlannedExpenses.compareTo(monthlyBudget);
                if (cmp < 0) {
                    budgetStatus = "Within Budget";
                    budgetStatusClass = "within";
                } else if (cmp == 0) {
                    budgetStatus = "Budget Fully Allocated";
                    budgetStatusClass = "full";
                } else {
                    budgetStatus = "Budget Exceeded";
                    budgetStatusClass = "exceeded";
                }
            }

            req.setAttribute("monthKey", monthKey);
            req.setAttribute("totalIncome", totalIncome);
            req.setAttribute("totalExpenses", totalExpenses);
            req.setAttribute("monthlyBudget", monthlyBudget);
            req.setAttribute("remainingBalance", remainingBalance);
            req.setAttribute("remainingBudget", remainingBudget);
            req.setAttribute("overBudget", monthlyBudget.compareTo(BigDecimal.ZERO) > 0 && totalExpenses.compareTo(monthlyBudget) > 0);
            req.setAttribute("categoryTotals", categoryTotals);
            req.setAttribute("budgetCategories", categories);
            req.setAttribute("recentExpenses", expenses.size() > 6 ? expenses.subList(0, 6) : expenses);

            // Planned Budget Dashboard attributes
            req.setAttribute("totalPlannedExpenses", totalPlannedExpenses);
            req.setAttribute("remainingPlannedBudget", remainingPlannedBudget);
            req.setAttribute("budgetUsagePercent", budgetUsagePercent);
            req.setAttribute("budgetStatus", budgetStatus);
            req.setAttribute("budgetStatusClass", budgetStatusClass);
            req.setAttribute("plannedCategoryTotals", plannedCategoryTotals);
            req.setAttribute("plannedExpenses", plannedExpenses.size() > 6 ? plannedExpenses.subList(0, 6) : plannedExpenses);

            req.getRequestDispatcher("/dashboard.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/dashboard.jsp").forward(req, resp);
        }
    }

    static String resolveMonth(String raw) {
        if (raw != null && raw.matches("^\\d{4}-\\d{2}$")) {
            return raw;
        }
        return YearMonth.now().toString();
    }
}
