<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.math.BigDecimal, java.util.*, com.budget.util.HtmlUtil" %>
<%
    if (session.getAttribute("user") == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "reports");
    String monthKey = (String) request.getAttribute("monthKey");
    BigDecimal totalIncome = (BigDecimal) request.getAttribute("totalIncome");
    BigDecimal totalExpenses = (BigDecimal) request.getAttribute("totalExpenses");
    BigDecimal monthlyBudget = (BigDecimal) request.getAttribute("monthlyBudget");
    BigDecimal remainingBalance = (BigDecimal) request.getAttribute("remainingBalance");
    Map<String, BigDecimal> categoryTotals = (Map<String, BigDecimal>) request.getAttribute("categoryTotals");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reports — Monthly Budget Planner</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="app-shell">
    <jsp:include page="/includes/sidebar.jsp" />
    <main class="main-content">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h1 class="h4 fw-bold mb-1">Reports & Charts</h1>
                <p class="text-muted small mb-0">Financial breakdown for <strong><%= HtmlUtil.esc(monthKey) %></strong></p>
            </div>
            <input type="month" value="<%= HtmlUtil.esc(monthKey) %>" class="form-control form-control-sm" style="width:auto;"
                   onchange="onMonthChange(this, '<%= request.getContextPath() %>/reports')">
        </div>

        <div class="row g-4 mb-4">
            <div class="col-lg-6">
                <div class="panel-card h-100">
                    <h2 class="h6 fw-bold mb-3">Income vs Budget vs Expenses</h2>
                    <canvas id="summaryChart" height="220"></canvas>
                </div>
            </div>
            <div class="col-lg-6">
                <div class="panel-card h-100">
                    <h2 class="h6 fw-bold mb-3">Category-wise Expenses</h2>
                    <% if (categoryTotals == null || categoryTotals.isEmpty()) { %>
                        <p class="text-muted small mb-0">Add expenses to view the category chart.</p>
                    <% } else { %>
                        <canvas id="categoryChart" height="220"></canvas>
                    <% } %>
                </div>
            </div>
        </div>

        <div class="panel-card">
            <h2 class="h6 fw-bold mb-3">Category-wise Expense Table</h2>
            <div class="table-responsive">
                <table class="table table-sm mb-0">
                    <thead><tr class="small text-muted"><th>Category</th><th class="text-end">Total Spent</th></tr></thead>
                    <tbody>
                    <% if (categoryTotals != null && !categoryTotals.isEmpty()) {
                        for (Map.Entry<String, BigDecimal> entry : categoryTotals.entrySet()) { %>
                        <tr>
                            <td><%= HtmlUtil.esc(entry.getKey()) %></td>
                            <td class="text-end fw-semibold">&#8377;<%= entry.getValue() %></td>
                        </tr>
                    <% } } else { %>
                        <tr><td colspan="2" class="text-muted small">No expenses recorded for this month.</td></tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
            <div class="small text-muted mt-3">
                Net Balance: <strong>&#8377;<%= remainingBalance %></strong>
            </div>
        </div>
    </main>
</div>

<script src="<%= request.getContextPath() %>/assets/js/app.js"></script>
<script>
new Chart(document.getElementById("summaryChart"), {
    type: "bar",
    data: {
        labels: ["Income", "Budget", "Expenses"],
        datasets: [{
            label: "Amount (INR)",
            data: [<%= totalIncome %>, <%= monthlyBudget %>, <%= totalExpenses %>],
            backgroundColor: ["#7cd4ad", "#b7a7eb", "#f6b289"],
            borderRadius: 8
        }]
    },
    options: { responsive: true, plugins: { legend: { display: false } } }
});

<% if (categoryTotals != null && !categoryTotals.isEmpty()) { %>
new Chart(document.getElementById("categoryChart"), {
    type: "doughnut",
    data: {
        labels: [<% int ci = 0; for (String k : categoryTotals.keySet()) { if (ci++ > 0) out.print(","); out.print("'" + HtmlUtil.jsEsc(k) + "'"); } %>],
        datasets: [{
            data: [<% int vi = 0; for (BigDecimal v : categoryTotals.values()) { if (vi++ > 0) out.print(","); out.print(v); } %>],
            backgroundColor: ["#7cd4ad", "#8fc7f0", "#b7a7eb", "#f6b289", "#f29fb0", "#a6e1d8", "#f7dc88", "#c5d1e0"]
        }]
    },
    options: { responsive: true }
});
<% } %>
</script>
</body>
</html>
