<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.budget.util.HtmlUtil" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login — Monthly Budget Planner</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css" rel="stylesheet">
</head>
<body>
<div class="auth-wrapper">
    <div class="auth-card">
        <h1 class="h4 fw-bold mb-1">Monthly Budget Planner</h1>
        <p class="text-muted small mb-4">Sign in to manage your monthly income, expenses, and limits.</p>

        <% if ("1".equals(request.getParameter("registered"))) { %>
            <div class="alert alert-success py-2 small">Account created! Please log in below.</div>
        <% } %>
        <% String error = (String) request.getAttribute("error"); if (error != null) { %>
            <div class="alert alert-danger py-2 small"><%= HtmlUtil.esc(error) %></div>
        <% } %>

        <form action="<%= request.getContextPath() %>/login" method="post">
            <div class="mb-3">
                <label class="form-label small fw-medium">Username</label>
                <input type="text" name="username" class="form-control" required placeholder="Enter username">
            </div>
            <div class="mb-4">
                <label class="form-label small fw-medium">Password</label>
                <input type="password" name="password" class="form-control" required placeholder="Enter password">
            </div>
            <button type="submit" class="btn btn-pastel-primary w-100 py-2">Login</button>
        </form>

        <p class="text-center small text-muted mt-4 mb-0">
            New here? <a href="<%= request.getContextPath() %>/register.jsp" class="fw-semibold text-decoration-none">Create an account</a>
        </p>
    </div>
</div>
</body>
</html>
