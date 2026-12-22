<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.budget.util.HtmlUtil" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register — Monthly Budget Planner</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css" rel="stylesheet">
</head>
<body>
<div class="auth-wrapper">
    <div class="auth-card">
        <h1 class="h4 fw-bold mb-1">Create Account</h1>
        <p class="text-muted small mb-4">Start planning your monthly budget with MySQL persistence.</p>

        <% String error = (String) request.getAttribute("error"); if (error != null) { %>
            <div class="alert alert-danger py-2 small"><%= HtmlUtil.esc(error) %></div>
        <% } %>

        <form action="<%= request.getContextPath() %>/register" method="post">
            <div class="mb-3">
                <label class="form-label small fw-medium">Full Name</label>
                <input type="text" name="fullName" class="form-control" required maxlength="100">
            </div>
            <div class="mb-3">
                <label class="form-label small fw-medium">Username</label>
                <input type="text" name="username" class="form-control" required minlength="3" maxlength="50">
            </div>
            <div class="mb-3">
                <label class="form-label small fw-medium">Email</label>
                <input type="email" name="email" class="form-control" required maxlength="120">
            </div>
            <div class="mb-3">
                <label class="form-label small fw-medium">Password</label>
                <input type="password" name="password" class="form-control" required minlength="6">
            </div>
            <div class="mb-4">
                <label class="form-label small fw-medium">Confirm Password</label>
                <input type="password" name="confirmPassword" class="form-control" required minlength="6">
            </div>
            <button type="submit" class="btn btn-pastel-primary w-100 py-2">Register</button>
        </form>

        <p class="text-center small text-muted mt-4 mb-0">
            Already have an account? <a href="<%= request.getContextPath() %>/login.jsp" class="fw-semibold text-decoration-none">Login</a>
        </p>
    </div>
</div>
</body>
</html>
