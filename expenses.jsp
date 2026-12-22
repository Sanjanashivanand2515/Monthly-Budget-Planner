<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.math.BigDecimal, java.time.LocalDate, java.util.*, com.budget.model.Expense, com.budget.util.HtmlUtil" %>
<%
    if (session.getAttribute("user") == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "expenses");
    String monthKey = (String) request.getAttribute("monthKey");
    BigDecimal totalExpenses = (BigDecimal) request.getAttribute("totalExpenses");
    String[] categories = (String[]) request.getAttribute("categories");
    List<Expense> expenses = (List<Expense>) request.getAttribute("expenses");
    Expense editing = (Expense) request.getAttribute("editingExpense");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Expenses — Monthly Budget Planner</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css" rel="stylesheet">
</head>
<body>
<div class="app-shell">
    <jsp:include page="/includes/sidebar.jsp" />
    <main class="main-content">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h1 class="h4 fw-bold mb-1">Expense Management</h1>
                <p class="text-muted small mb-0">Total Expenses for <%= HtmlUtil.esc(monthKey) %>: <strong>&#8377;<%= totalExpenses %></strong></p>
            </div>
            <input type="month" value="<%= HtmlUtil.esc(monthKey) %>" class="form-control form-control-sm" style="width:auto;"
                   onchange="onMonthChange(this, '<%= request.getContextPath() %>/expenses')">
        </div>

        <div class="panel-card mb-4">
            <h2 class="h6 fw-bold mb-3"><%= editing != null ? "Edit Expense" : "Add Daily Expense" %></h2>
            <form action="<%= request.getContextPath() %>/expenses" method="post" class="row g-3 align-items-end">
                <input type="hidden" name="action" value="<%= editing != null ? "update" : "add" %>">
                <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                <% if (editing != null) { %>
                    <input type="hidden" name="expenseId" value="<%= editing.getExpenseId() %>">
                <% } %>
                <div class="col-md-3">
                    <label class="form-label small fw-medium">Expense Name</label>
                    <input type="text" name="expenseName" class="form-control" required maxlength="100"
                           value="<%= editing != null ? HtmlUtil.esc(editing.getExpenseName()) : "" %>">
                </div>
                <div class="col-md-3">
                    <label class="form-label small fw-medium">Category</label>
                    <select name="categoryName" class="form-select" required>
                        <% for (String c : categories) { %>
                            <option value="<%= HtmlUtil.esc(c) %>" <%= (editing != null && c.equals(editing.getCategoryName())) ? "selected" : "" %>>
                                <%= HtmlUtil.esc(c) %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-medium">Amount (&#8377;)</label>
                    <input type="number" name="amount" class="form-control" required min="0.01" step="0.01"
                           value="<%= editing != null ? editing.getAmount() : "" %>">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-medium">Date</label>
                    <input type="date" name="expenseDate" class="form-control" required
                           value="<%= editing != null ? editing.getExpenseDate() : LocalDate.now() %>">
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn btn-pastel-primary w-100"><%= editing != null ? "Update" : "Add Expense" %></button>
                </div>
                <div class="col-12">
                    <input type="text" name="notes" class="form-control form-control-sm" maxlength="200" placeholder="Optional note..."
                           value="<%= editing != null ? HtmlUtil.esc(editing.getNotes()) : "" %>">
                </div>
            </form>
            <% if (editing != null) { %>
                <div class="mt-2"><a href="<%= request.getContextPath() %>/expenses?month=<%= HtmlUtil.esc(monthKey) %>" class="small">Cancel editing</a></div>
            <% } %>
        </div>

        <div class="panel-card">
            <h2 class="h6 fw-bold mb-3">Expense History</h2>
            <% if (expenses == null || expenses.isEmpty()) { %>
                <p class="text-muted small mb-0">No expenses recorded for <%= HtmlUtil.esc(monthKey) %>.</p>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead>
                            <tr class="small text-muted"><th>Date</th><th>Name</th><th>Category</th><th class="text-end">Amount</th><th class="text-end">Actions</th></tr>
                        </thead>
                        <tbody>
                        <% for (Expense e : expenses) { %>
                            <tr>
                                <td class="small text-muted"><%= e.getExpenseDate() %></td>
                                <td>
                                    <div class="fw-medium"><%= HtmlUtil.esc(e.getExpenseName()) %></div>
                                    <% if (!e.getNotes().isEmpty()) { %><div class="small text-muted"><%= HtmlUtil.esc(e.getNotes()) %></div><% } %>
                                </td>
                                <td class="small"><%= HtmlUtil.esc(e.getCategoryName()) %></td>
                                <td class="text-end fw-semibold">&#8377;<%= e.getAmount() %></td>
                                <td class="text-end text-nowrap">
                                    <a href="<%= request.getContextPath() %>/expenses?month=<%= HtmlUtil.esc(monthKey) %>&editId=<%= e.getExpenseId() %>"
                                       class="btn btn-sm btn-outline-secondary me-1">Edit</a>
                                    <form action="<%= request.getContextPath() %>/expenses" method="post" class="d-inline" onsubmit="return confirmDelete('expense')">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                                        <input type="hidden" name="expenseId" value="<%= e.getExpenseId() %>">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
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
