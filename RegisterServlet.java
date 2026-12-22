package com.budget.servlet;

import com.budget.dao.UserDAO;
import com.budget.model.User;
import com.budget.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String fullName = trimParam(req, "fullName");
        String username = trimParam(req, "username");
        String email = trimParam(req, "email");
        String password = req.getParameter("password");
        String confirm = req.getParameter("confirmPassword");

        if (fullName.isEmpty() || username.length() < 3 || email.isEmpty() || password == null || password.length() < 6) {
            req.setAttribute("error", "Please fill all fields. Username min 3 chars, password min 6 chars.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }
        if (!password.equals(confirm)) {
            req.setAttribute("error", "Passwords do not match.");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        try {
            if (userDAO.usernameOrEmailExists(username, email)) {
                req.setAttribute("error", "Username or email is already registered.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }
            String hashed = PasswordUtil.hashPassword(password);
            userDAO.register(new User(0, fullName, username, email, hashed));
            resp.sendRedirect(req.getContextPath() + "/login.jsp?registered=1");
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return val == null ? "" : val.trim();
    }
}
