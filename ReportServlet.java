package com.budget.servlet;

import com.budget.dao.BudgetDAO;
import com.budget.dao.ExpenseDAO;
import com.budget.dao.IncomeDAO;
import com.budget.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Map;

@WebServlet("/reports")
public class ReportServlet extends HttpServlet {

    private final IncomeDAO incomeDAO = new IncomeDAO();
    private final ExpenseDAO expenseDAO = new ExpenseDAO();
    private final BudgetDAO budgetDAO = new BudgetDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String monthKey = DashboardServlet.resolveMonth(req.getParameter("month"));
        try {
            BigDecimal totalIncome = incomeDAO.getTotalIncome(user.getUserId(), monthKey);
            BigDecimal totalExpenses = expenseDAO.getTotalExpenses(user.getUserId(), monthKey);
            BigDecimal monthlyBudget = budgetDAO.getMonthlyBudget(user.getUserId(), monthKey);
            Map<String, BigDecimal> categoryTotals = expenseDAO.getCategoryTotals(user.getUserId(), monthKey);

            req.setAttribute("monthKey", monthKey);
            req.setAttribute("totalIncome", totalIncome);
            req.setAttribute("totalExpenses", totalExpenses);
            req.setAttribute("monthlyBudget", monthlyBudget);
            req.setAttribute("remainingBalance", totalIncome.subtract(totalExpenses));
            req.setAttribute("categoryTotals", categoryTotals);
            req.getRequestDispatcher("/reports.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/reports.jsp").forward(req, resp);
        }
    }
}
