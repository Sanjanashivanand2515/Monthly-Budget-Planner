<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.math.BigDecimal, java.util.*, com.budget.model.BudgetCategory, com.budget.util.HtmlUtil" %>
<%
    if (session.getAttribute("user") == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "budget");
    String monthKey = (String) request.getAttribute("monthKey");
    String[] defaults = (String[]) request.getAttribute("defaultCategories");
    BigDecimal monthlyBudget = (BigDecimal) request.getAttribute("monthlyBudget");
    BigDecimal totalExpenses = (BigDecimal) request.getAttribute("totalExpenses");
    BigDecimal remainingBudget = (BigDecimal) request.getAttribute("remainingBudget");
    Boolean overBudget = (Boolean) request.getAttribute("overBudget");
    List<BudgetCategory> categories = (List<BudgetCategory>) request.getAttribute("budgetCategories");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Monthly Budget — Monthly Budget Planner</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css" rel="stylesheet">
</head>
<body>
<div class="app-shell">
    <jsp:include page="/includes/sidebar.jsp" />
    <main class="main-content">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h1 class="h4 fw-bold mb-1">Monthly Budget Management</h1>
                <p class="text-muted small mb-0">Plan limits for <strong><%= HtmlUtil.esc(monthKey) %></strong></p>
            </div>
            <input type="month" value="<%= HtmlUtil.esc(monthKey) %>" class="form-control form-control-sm" style="width:auto;"
                   onchange="onMonthChange(this, '<%= request.getContextPath() %>/budget')">
        </div>

        <% if (Boolean.TRUE.equals(overBudget)) { %>
            <div class="alert alert-danger border-0 mb-4">
                <strong>Warning:</strong> Monthly expenses (&#8377;<%= totalExpenses %>) exceed your set budget (&#8377;<%= monthlyBudget %>)!
            </div>
        <% } %>

        <div class="row g-4 mb-4">
            <div class="col-md-6">
                <div class="panel-card h-100">
                    <h2 class="h6 fw-bold mb-3">Overall Monthly Budget</h2>
                    <form action="<%= request.getContextPath() %>/budget" method="post" class="d-flex gap-2">
                        <input type="hidden" name="action" value="setMonthly">
                        <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                        <input type="number" name="totalBudget" class="form-control" required min="0" step="0.01" value="<%= monthlyBudget %>">
                        <button type="submit" class="btn btn-pastel-primary text-nowrap">Save Budget</button>
                    </form>
                    <div class="small text-muted mt-3">
                        Spent: <strong>&#8377;<%= totalExpenses %></strong> &middot;
                        Remaining: <strong class="<%= remainingBudget.compareTo(BigDecimal.ZERO) < 0 ? "text-danger" : "text-success" %>">&#8377;<%= remainingBudget %></strong>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="panel-card h-100">
                    <h2 class="h6 fw-bold mb-3">Set Category Limit</h2>
                    <form action="<%= request.getContextPath() %>/budget" method="post" class="row g-2">
                        <input type="hidden" name="action" value="setCategory">
                        <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                        <div class="col-sm-6">
                            <select name="categoryName" class="form-select" required>
                                <% for (String c : defaults) { %>
                                    <option value="<%= HtmlUtil.esc(c) %>"><%= HtmlUtil.esc(c) %></option>
                                <% } %>
                            </select>
                        </div>
                        <div class="col-sm-4">
                            <input type="number" name="limitAmount" class="form-control" required min="0" step="0.01" placeholder="Limit">
                        </div>
                        <div class="col-sm-2">
                            <button type="submit" class="btn btn-pastel-primary w-100">Set</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <div class="panel-card">
            <h2 class="h6 fw-bold mb-3">Category-wise Spending Limits</h2>
            <% if (categories == null || categories.isEmpty()) { %>
                <p class="text-muted small mb-0">No category limits created for <%= HtmlUtil.esc(monthKey) %> yet.</p>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table align-middle mb-0">
                        <thead>
                            <tr class="small text-muted"><th>Category</th><th class="text-end">Limit</th><th class="text-end">Spent</th><th class="text-end">Remaining</th><th>Status</th><th class="text-end">Action</th></tr>
                        </thead>
                        <tbody>
                        <% for (BudgetCategory c : categories) { %>
                            <tr>
                                <td class="fw-medium"><%= HtmlUtil.esc(c.getCategoryName()) %></td>
                                <td class="text-end">&#8377;<%= c.getLimitAmount() %></td>
                                <td class="text-end">&#8377;<%= c.getSpentAmount() %></td>
                                <td class="text-end <%= c.isOverBudget() ? "text-danger fw-semibold" : "text-success" %>">&#8377;<%= c.getRemainingAmount() %></td>
                                <td class="small fw-semibold <%= c.isOverBudget() ? "text-danger" : "text-success" %>">
                                    <%= c.isOverBudget() ? "Over Budget" : "Within Limit" %>
                                </td>
                                <td class="text-end">
                                    <form action="<%= request.getContextPath() %>/budget" method="post" class="d-inline" onsubmit="return confirmDelete('category limit')">
                                        <input type="hidden" name="action" value="deleteCategory">
                                        <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                                        <input type="hidden" name="categoryId" value="<%= c.getCategoryId() %>">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Remove</button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </main>
</div>
<script src="<%= request.getContextPath() %>/assets/js/app.js"></script>
</body>
</html>
