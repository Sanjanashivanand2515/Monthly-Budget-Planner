<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.math.BigDecimal, java.time.LocalDate, java.util.*, com.budget.model.Income, com.budget.util.HtmlUtil" %>
<%
    if (session.getAttribute("user") == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "income");
    String monthKey = (String) request.getAttribute("monthKey");
    BigDecimal totalIncome = (BigDecimal) request.getAttribute("totalIncome");
    List<Income> incomes = (List<Income>) request.getAttribute("incomes");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Income — Monthly Budget Planner</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css" rel="stylesheet">
</head>
<body>
<div class="app-shell">
    <jsp:include page="/includes/sidebar.jsp" />
    <main class="main-content">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h1 class="h4 fw-bold mb-1">Income Management</h1>
                <p class="text-muted small mb-0">Total Income for <%= HtmlUtil.esc(monthKey) %>: <strong>&#8377;<%= totalIncome %></strong></p>
            </div>
            <input type="month" value="<%= HtmlUtil.esc(monthKey) %>" class="form-control form-control-sm" style="width:auto;"
                   onchange="onMonthChange(this, '<%= request.getContextPath() %>/income')">
        </div>

        <div class="panel-card mb-4">
            <h2 class="h6 fw-bold mb-3">Add Income</h2>
            <form action="<%= request.getContextPath() %>/income" method="post" class="row g-3 align-items-end">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                <div class="col-md-5">
                    <label class="form-label small fw-medium">Income Source</label>
                    <input type="text" name="source" class="form-control" required maxlength="100" placeholder="e.g., Salary, Freelance, Scholarship">
                </div>
                <div class="col-md-3">
                    <label class="form-label small fw-medium">Amount (&#8377;)</label>
                    <input type="number" name="amount" class="form-control" required min="1" step="0.01">
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-medium">Date</label>
                    <input type="date" name="incomeDate" class="form-control" required value="<%= LocalDate.now() %>">
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn btn-pastel-primary w-100">Add Income</button>
                </div>
            </form>
        </div>

        <div class="panel-card">
            <h2 class="h6 fw-bold mb-3">Income History</h2>
            <% if (incomes == null || incomes.isEmpty()) { %>
                <p class="text-muted small mb-0">No income records found for <%= HtmlUtil.esc(monthKey) %>.</p>
            <% } else { %>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead>
                            <tr class="small text-muted"><th>Date</th><th>Source</th><th class="text-end">Amount</th><th class="text-end">Action</th></tr>
                        </thead>
                        <tbody>
                        <% for (Income i : incomes) { %>
                            <tr>
                                <td class="small text-muted"><%= i.getIncomeDate() %></td>
                                <td class="fw-medium"><%= HtmlUtil.esc(i.getSource()) %></td>
                                <td class="text-end fw-semibold text-success">+&#8377;<%= i.getAmount() %></td>
                                <td class="text-end">
                                    <form action="<%= request.getContextPath() %>/income" method="post" class="d-inline" onsubmit="return confirmDelete('income record')">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="month" value="<%= HtmlUtil.esc(monthKey) %>">
                                        <input type="hidden" name="incomeId" value="<%= i.getIncomeId() %>">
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
