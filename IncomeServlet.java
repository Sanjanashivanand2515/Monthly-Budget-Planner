package com.budget.servlet;

import com.budget.dao.IncomeDAO;
import com.budget.model.Income;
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

@WebServlet("/income")
public class IncomeServlet extends HttpServlet {

    private final IncomeDAO incomeDAO = new IncomeDAO();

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
            req.setAttribute("monthKey", monthKey);
            req.setAttribute("incomes", incomeDAO.getByMonth(user.getUserId(), monthKey));
            req.setAttribute("totalIncome", incomeDAO.getTotalIncome(user.getUserId(), monthKey));
            req.getRequestDispatcher("/income.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/income.jsp").forward(req, resp);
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
                int id = Integer.parseInt(req.getParameter("incomeId"));
                incomeDAO.deleteIncome(id, user.getUserId());
            } else {
                String source = req.getParameter("source").trim();
                BigDecimal amount = new BigDecimal(req.getParameter("amount").trim());
                LocalDate date = LocalDate.parse(req.getParameter("incomeDate").trim());
                if (!source.isEmpty() && amount.compareTo(BigDecimal.ZERO) > 0) {
                    String entryMonth = date.toString().substring(0, 7);
                    incomeDAO.addIncome(new Income(0, user.getUserId(), source, amount, date, entryMonth));
                    monthKey = entryMonth;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/income?month=" + monthKey);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/income?month=" + monthKey + "&error=invalid");
        }
    }
}
