<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.math.BigDecimal, java.time.LocalDate, java.util.*, com.budget.model.PlannedExpense, com.budget.util.HtmlUtil" %>
<%
    if (session.getAttribute("user") == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "planned");
    String monthKey = (String) request.getAttribute("monthKey");
    String[] categories = (String[]) request.getAttribute("categories");
    BigDecimal monthlyBudget = (BigDecimal) request.getAttribute("monthlyBudget");
    BigDecimal totalPlanned = (BigDecimal) request.getAttribute("totalPlannedExpenses");
    BigDecimal remaining = (BigDecimal) request.getAttribute("remainingPlannedBudget");
    BigDecimal usagePercent = (BigDecimal) request.getAttribute("budgetUsagePercent");
    String budgetStatus = (String) request.getAttribute("budgetStatus");
    String budgetStatusClass = (String) request.getAttribute("budgetStatusClass");
    List<PlannedExpense> items = (List<PlannedExpense>) request.getAttribute("plannedExpenses");
    PlannedExpense editing = (PlannedExpense) request.getAttribute("editingPlanned");
    double progressPct = usagePercent != null ? Math.min(100.0, Math.max(0.0, usagePercent.doubleValue())) : 0.0;
    String progressColor = "exceeded".equals(budgetStatusClass) ? "bg-danger"
        : ("full".equals(budgetStatusClass) ? "bg-warning" : "bg-success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Planned Expenses — Monthly Budget Planner</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css" rel="stylesheet">
</head>
<body>
<div class="app-shell">
    <jsp:include page="/includes/sidebar.jsp" />
    <main class="main-content">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h1 class="h4 fw-bold mb-1">Planned Expenses</h1>
                <p class="text-muted small mb-0">Plan monthly spending and track remaining budget for <strong><%= HtmlUtil.esc(monthKey) %></strong></p>
            </div>
            <input type="month" value="<%= HtmlUtil.esc(monthKey) %>" class="form-control form-control-sm" style="width:auto;"
                   onchange="onMonthChange(this, '<%= request.getContextPath() %>/planned-expenses')">
        </div>

        <!-- Set / Update Monthly Budget & Live Status Strip -->
        <div class="panel-card mb-4">
            <div class="row g-3 align-items-center">
                <div class="col-lg-5">
                    <form action="<%= request.getContextPath() %>/planned-expenses" method="post" class="d-flex gap-2 align-items-end">
                        <input type="hidden" name="action" value="setBudget">
                        <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                        <div class="flex-grow-1">
                            <label class="form-label small fw-medium mb-1">Set / Update Monthly Budget (&#8377;)</label>
                            <input type="number" name="totalBudget" class="form-control" required min="0" step="0.01" value="<%= monthlyBudget %>">
                        </div>
                        <button type="submit" class="btn btn-pastel-primary text-nowrap">Save Budget</button>
                    </form>
                </div>
                <div class="col-lg-7">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                        <div class="small">
                            Planned: <strong>&#8377;<%= totalPlanned %></strong> &middot;
                            Remaining: <strong class="<%= remaining.compareTo(BigDecimal.ZERO) < 0 ? "text-danger" : "text-success" %>">&#8377;<%= remaining %></strong>
                        </div>
                        <span class="status-banner status-<%= HtmlUtil.esc(budgetStatusClass) %> py-1 px-3 fw-semibold small">
                            <%= HtmlUtil.esc(budgetStatus) %>
                        </span>
                    </div>
                    <div class="progress" style="height: 12px; border-radius: 8px;">
                        <div class="progress-bar <%= progressColor %>" style="width: <%= progressPct %>%;">
                            <%= usagePercent %>%
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Add / Edit Planned Expense Form -->
        <div class="panel-card mb-4">
            <h2 class="h6 fw-bold mb-3"><%= editing != null ? "Edit Planned Expense" : "Add Planned Expense" %></h2>
            <form action="<%= request.getContextPath() %>/planned-expenses" method="post" class="row g-3 align-items-end">
                <input type="hidden" name="action" value="<%= editing != null ? "update" : "add" %>">
                <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                <% if (editing != null) { %>
                    <input type="hidden" name="plannedId" value="<%= editing.getPlannedId() %>">
                <% } %>
                <div class="col-md-3">
                    <label class="form-label small fw-medium">Expense Name</label>
                    <input type="text" name="expenseName" class="form-control" required maxlength="100"
                           placeholder="e.g., Monthly Groceries"
                           value="<%= editing != null ? HtmlUtil.esc(editing.getExpenseName()) : "" %>">
                </div>
                <div class="col-md-3">
                    <label class="form-label small fw-medium">Category</label>
                    <select name="category" class="form-select" required>
                        <% for (String c : categories) { %>
                            <option value="<%= HtmlUtil.esc(c) %>" <%= (editing != null && c.equals(editing.getCategory())) ? "selected" : "" %>>
                                <%= HtmlUtil.esc(c) %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-medium">Planned Amount (&#8377;)</label>
                    <input type="number" name="plannedAmount" class="form-control" required min="0.01" step="0.01"
                           value="<%= editing != null ? editing.getPlannedAmount() : "" %>">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-medium">Planned Date</label>
                    <input type="date" name="plannedDate" class="form-control" required
                           value="<%= editing != null ? editing.getPlannedDate() : LocalDate.now() %>">
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn btn-pastel-primary w-100"><%= editing != null ? "Update" : "Add Plan" %></button>
                </div>
            </form>
            <% if (editing != null) { %>
                <div class="mt-2"><a href="<%= request.getContextPath() %>/planned-expenses?month=<%= HtmlUtil.esc(monthKey) %>" class="small">Cancel editing</a></div>
            <% } %>
        </div>

        <!-- Planned Expenses Table -->
        <div class="panel-card">
            <h2 class="h6 fw-bold mb-3">All Planned Expenses</h2>
            <% if (items == null || items.isEmpty()) { %>
                <p class="text-muted small mb-0">No planned expenses added for <%= HtmlUtil.esc(monthKey) %> yet.</p>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead>
                            <tr class="small text-muted">
                                <th>Date</th>
                                <th>Expense Name</th>
                                <th>Category</th>
                                <th class="text-end">Planned Amount</th>
                                <th class="text-end">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (PlannedExpense p : items) { %>
                            <tr>
                                <td class="small text-muted"><%= p.getPlannedDate() %></td>
                                <td class="fw-medium"><%= HtmlUtil.esc(p.getExpenseName()) %></td>
                                <td class="small"><%= HtmlUtil.esc(p.getCategory()) %></td>
                                <td class="text-end fw-semibold">&#8377;<%= p.getPlannedAmount() %></td>
                                <td class="text-end text-nowrap">
                                    <a href="<%= request.getContextPath() %>/planned-expenses?month=<%= HtmlUtil.esc(monthKey) %>&editId=<%= p.getPlannedId() %>"
                                       class="btn btn-sm btn-outline-secondary me-1">Edit</a>
                                    <form action="<%= request.getContextPath() %>/planned-expenses" method="post" class="d-inline" onsubmit="return confirmDelete('planned expense')">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                                        <input type="hidden" name="plannedId" value="<%= p.getPlannedId() %>">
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
