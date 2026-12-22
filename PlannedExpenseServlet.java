package com.budget.servlet;

import com.budget.dao.BudgetDAO;
import com.budget.dao.PlannedExpenseDAO;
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
import java.time.LocalDate;
import java.util.List;

@WebServlet("/planned-expenses")
public class PlannedExpenseServlet extends HttpServlet {

    private final PlannedExpenseDAO plannedDAO = new PlannedExpenseDAO();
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
            String editIdParam = req.getParameter("editId");
            if (editIdParam != null && !editIdParam.isBlank()) {
                PlannedExpense editing = plannedDAO.findById(Integer.parseInt(editIdParam), user.getUserId());
                req.setAttribute("editingPlanned", editing);
            }

            BigDecimal monthlyBudget = budgetDAO.getMonthlyBudget(user.getUserId(), monthKey);
            BigDecimal totalPlanned = plannedDAO.getTotalPlanned(user.getUserId(), monthKey);
            BigDecimal remainingBudget = monthlyBudget.subtract(totalPlanned);
            List<PlannedExpense> items = plannedDAO.getByMonth(user.getUserId(), monthKey);

            BigDecimal usagePercent = BigDecimal.ZERO;
            if (monthlyBudget.compareTo(BigDecimal.ZERO) > 0) {
                usagePercent = totalPlanned
                    .multiply(BigDecimal.valueOf(100))
                    .divide(monthlyBudget, 1, RoundingMode.HALF_UP);
            }

            String budgetStatus;
            String budgetStatusClass;
            if (monthlyBudget.compareTo(BigDecimal.ZERO) <= 0) {
                budgetStatus = totalPlanned.compareTo(BigDecimal.ZERO) > 0 ? "Budget Exceeded" : "No Budget Set";
                budgetStatusClass = totalPlanned.compareTo(BigDecimal.ZERO) > 0 ? "exceeded" : "unset";
            } else {
                int cmp = totalPlanned.compareTo(monthlyBudget);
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
            req.setAttribute("categories", PlannedExpenseDAO.PLANNED_CATEGORIES);
            req.setAttribute("monthlyBudget", monthlyBudget);
            req.setAttribute("totalPlannedExpenses", totalPlanned);
            req.setAttribute("remainingPlannedBudget", remainingBudget);
            req.setAttribute("budgetUsagePercent", usagePercent);
            req.setAttribute("budgetStatus", budgetStatus);
            req.setAttribute("budgetStatusClass", budgetStatusClass);
            req.setAttribute("plannedExpenses", items);

            req.getRequestDispatcher("/planned_expenses.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/planned_expenses.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String action = req.getParameter("action");
        String monthKey = DashboardServlet.resolveMonth(req.getParameter("month"));

        try {
            if ("setBudget".equals(action)) {
                BigDecimal total = new BigDecimal(req.getParameter("totalBudget").trim());
                if (total.compareTo(BigDecimal.ZERO) >= 0) {
                    budgetDAO.saveMonthlyBudget(user.getUserId(), monthKey, total);
                }
            } else if ("delete".equals(action)) {
                int id = Integer.parseInt(req.getParameter("plannedId"));
                plannedDAO.deletePlannedExpense(id, user.getUserId());
            } else {
                String name = req.getParameter("expenseName").trim();
                String category = req.getParameter("category").trim();
                BigDecimal amount = new BigDecimal(req.getParameter("plannedAmount").trim());
                LocalDate date = LocalDate.parse(req.getParameter("plannedDate").trim());
                String entryMonth = date.toString().substring(0, 7);

                if (name.isEmpty() || !PlannedExpenseDAO.isValidCategory(category)
                    || amount.compareTo(BigDecimal.ZERO) <= 0) {
                    resp.sendRedirect(req.getContextPath() + "/planned-expenses?month=" + monthKey + "&error=invalid");
                    return;
                }

                if ("update".equals(action)) {
                    int id = Integer.parseInt(req.getParameter("plannedId"));
                    plannedDAO.updatePlannedExpense(
                        new PlannedExpense(id, user.getUserId(), name, category, amount, date, entryMonth)
                    );
                } else {
                    plannedDAO.addPlannedExpense(
                        new PlannedExpense(0, user.getUserId(), name, category, amount, date, entryMonth)
                    );
                }
                monthKey = entryMonth;
            }
            resp.sendRedirect(req.getContextPath() + "/planned-expenses?month=" + monthKey);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/planned-expenses?month=" + monthKey + "&error=invalid");
        }
    }
}
