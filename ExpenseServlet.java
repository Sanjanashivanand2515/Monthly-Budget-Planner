package com.budget.servlet;

import com.budget.dao.BudgetDAO;
import com.budget.dao.ExpenseDAO;
import com.budget.model.Expense;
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
import java.time.LocalDate;

@WebServlet("/expenses")
public class ExpenseServlet extends HttpServlet {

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
            String editIdParam = req.getParameter("editId");
            if (editIdParam != null && !editIdParam.isBlank()) {
                Expense editTarget = expenseDAO.findById(Integer.parseInt(editIdParam), user.getUserId());
                req.setAttribute("editingExpense", editTarget);
            }
            req.setAttribute("monthKey", monthKey);
            req.setAttribute("categories", BudgetDAO.DEFAULT_CATEGORIES);
            req.setAttribute("expenses", expenseDAO.getByMonth(user.getUserId(), monthKey));
            req.setAttribute("totalExpenses", expenseDAO.getTotalExpenses(user.getUserId(), monthKey));
            req.getRequestDispatcher("/expenses.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/expenses.jsp").forward(req, resp);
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
            if ("delete".equals(action)) {
                int id = Integer.parseInt(req.getParameter("expenseId"));
                expenseDAO.deleteExpense(id, user.getUserId());
            } else {
                String name = req.getParameter("expenseName").trim();
                String category = req.getParameter("categoryName").trim();
                BigDecimal amount = new BigDecimal(req.getParameter("amount").trim());
                LocalDate date = LocalDate.parse(req.getParameter("expenseDate").trim());
                String notes = req.getParameter("notes") == null ? "" : req.getParameter("notes").trim();
                String entryMonth = date.toString().substring(0, 7);
                Integer catId = budgetDAO.findCategoryId(user.getUserId(), category, entryMonth);

                if (name.isEmpty() || amount.compareTo(BigDecimal.ZERO) <= 0) {
                    resp.sendRedirect(req.getContextPath() + "/expenses?month=" + monthKey + "&error=invalid");
                    return;
                }

                if ("update".equals(action)) {
                    int id = Integer.parseInt(req.getParameter("expenseId"));
                    expenseDAO.updateExpense(new Expense(id, user.getUserId(), catId, name, category, amount, date, entryMonth, notes));
                } else {
                    expenseDAO.addExpense(new Expense(0, user.getUserId(), catId, name, category, amount, date, entryMonth, notes));
                }
                monthKey = entryMonth;
            }
            resp.sendRedirect(req.getContextPath() + "/expenses?month=" + monthKey);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/expenses?month=" + monthKey + "&error=invalid");
        }
    }
}
