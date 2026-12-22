<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.math.BigDecimal, java.util.*, com.budget.model.*, com.budget.util.HtmlUtil" %>
<%
    if (session.getAttribute("user") == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "dashboard");
    String monthKey = (String) request.getAttribute("monthKey");
    BigDecimal totalIncome = (BigDecimal) request.getAttribute("totalIncome");
    BigDecimal totalExpenses = (BigDecimal) request.getAttribute("totalExpenses");
    BigDecimal monthlyBudget = (BigDecimal) request.getAttribute("monthlyBudget");
    BigDecimal remainingBalance = (BigDecimal) request.getAttribute("remainingBalance");
    Boolean overBudget = (Boolean) request.getAttribute("overBudget");
    List<BudgetCategory> categories = (List<BudgetCategory>) request.getAttribute("budgetCategories");
    List<Expense> recent = (List<Expense>) request.getAttribute("recentExpenses");

    // Planned budget planning attributes
    BigDecimal totalPlanned = (BigDecimal) request.getAttribute("totalPlannedExpenses");
    BigDecimal remainingPlanned = (BigDecimal) request.getAttribute("remainingPlannedBudget");
    BigDecimal usagePercent = (BigDecimal) request.getAttribute("budgetUsagePercent");
    String budgetStatus = (String) request.getAttribute("budgetStatus");
    String budgetStatusClass = (String) request.getAttribute("budgetStatusClass");
    Map<String, BigDecimal> plannedCategoryTotals = (Map<String, BigDecimal>) request.getAttribute("plannedCategoryTotals");
    List<PlannedExpense> plannedList = (List<PlannedExpense>) request.getAttribute("plannedExpenses");

    if (totalPlanned == null) totalPlanned = BigDecimal.ZERO;
    if (remainingPlanned == null) remainingPlanned = BigDecimal.ZERO;
    if (usagePercent == null) usagePercent = BigDecimal.ZERO;
    if (budgetStatus == null) budgetStatus = "No Budget Set";
    if (budgetStatusClass == null) budgetStatusClass = "unset";

    double chartRemaining = remainingPlanned.compareTo(BigDecimal.ZERO) > 0 ? remainingPlanned.doubleValue() : 0.0;
    double progressPct = Math.min(100.0, Math.max(0.0, usagePercent.doubleValue()));
    String progressColor = "exceeded".equals(budgetStatusClass) ? "bg-danger"
        : ("full".equals(budgetStatusClass) ? "bg-warning" : "bg-success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard — Monthly Budget Planner</title>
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
                <h1 class="h4 fw-bold mb-1">Dashboard</h1>
                <p class="text-muted small mb-0">Budget planning and expense summary for <strong><%= HtmlUtil.esc(monthKey) %></strong></p>
            </div>
            <div class="d-flex align-items-center gap-2">
                <input type="month" value="<%= HtmlUtil.esc(monthKey) %>" class="form-control form-control-sm" style="width:auto;"
                       onchange="onMonthChange(this, '<%= request.getContextPath() %>/dashboard')">
                <a href="<%= request.getContextPath() %>/planned-expenses?month=<%= HtmlUtil.esc(monthKey) %>" class="btn btn-sm btn-pastel-primary text-nowrap">Plan Expense</a>
            </div>
        </div>

        <!-- 4 Required Planned Budget KPI Cards -->
        <div class="row g-3 mb-4">
            <div class="col-sm-6 col-xl-3">
                <div class="kpi-card kpi-lavender">
                    <div class="kpi-label">Total Monthly Budget</div>
                    <div class="kpi-value">&#8377;<%= monthlyBudget %></div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="kpi-card kpi-peach">
                    <div class="kpi-label">Total Planned Expenses</div>
                    <div class="kpi-value">&#8377;<%= totalPlanned %></div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="kpi-card <%= remainingPlanned.compareTo(BigDecimal.ZERO) < 0 ? "kpi-rose" : "kpi-mint" %>">
                    <div class="kpi-label">Remaining Budget</div>
                    <div class="kpi-value">&#8377;<%= remainingPlanned %></div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="kpi-card <%= "exceeded".equals(budgetStatusClass) ? "kpi-rose" : ("full".equals(budgetStatusClass) ? "kpi-cream" : "kpi-sky") %>">
                    <div class="kpi-label">Budget Usage Percentage</div>
                    <div class="kpi-value"><%= usagePercent %>%</div>
                </div>
            </div>
        </div>

        <!-- Budget Status & Progress Bar Section -->
        <div class="panel-card mb-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <div>
                    <h2 class="h6 fw-bold mb-0">Budget Status &amp; Allocation</h2>
                    <div class="small text-muted">Formula: Remaining Budget = Total Monthly Budget &minus; Total Planned Expenses</div>
                </div>
                <span class="status-banner status-<%= HtmlUtil.esc(budgetStatusClass) %> py-1 px-3 fw-semibold">
                    <%= HtmlUtil.esc(budgetStatus) %>
                </span>
            </div>
            <div class="progress" style="height: 16px; border-radius: 10px;">
                <div class="progress-bar <%= progressColor %>" role="progressbar"
                     style="width: <%= progressPct %>%;" aria-valuenow="<%= progressPct %>"
                     aria-valuemin="0" aria-valuemax="100">
                    <%= usagePercent %>%
                </div>
            </div>
            <div class="d-flex flex-wrap justify-content-between small text-muted mt-2">
                <span>Allocated: <strong>&#8377;<%= totalPlanned %></strong></span>
                <span>Target: <strong>&#8377;<%= monthlyBudget %></strong></span>
                <span>Remaining: <strong class="<%= remainingPlanned.compareTo(BigDecimal.ZERO) < 0 ? "text-danger" : "text-success" %>">&#8377;<%= remainingPlanned %></strong></span>
            </div>
        </div>

        <!-- 3 Required Chart.js Interactive Charts -->
        <div class="row g-4 mb-4">
            <div class="col-lg-4">
                <div class="panel-card h-100">
                    <h2 class="h6 fw-bold mb-3">Used vs Remaining Budget</h2>
                    <canvas id="budgetDoughnutChart" height="220"></canvas>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="panel-card h-100">
                    <h2 class="h6 fw-bold mb-3">Monthly Budget vs Planned</h2>
                    <canvas id="budgetBarChart" height="220"></canvas>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="panel-card h-100">
                    <h2 class="h6 fw-bold mb-3">Category-wise Planned</h2>
                    <% if (plannedCategoryTotals == null || plannedCategoryTotals.isEmpty()) { %>
                        <p class="text-muted small mb-0">Add planned expenses to see category distribution.</p>
                    <% } else { %>
                        <canvas id="plannedPieChart" height="220"></canvas>
                    <% } %>
                </div>
            </div>
        </div>

        <% if (Boolean.TRUE.equals(overBudget)) { %>
            <div class="alert alert-warning border-0 shadow-sm mb-4">
                <strong>Actual Spending Alert:</strong> Recorded expenses (&#8377;<%= totalExpenses %>) exceed your monthly budget (&#8377;<%= monthlyBudget %>).
            </div>
        <% } %>

        <!-- Preserved Existing Actual Income, Expenses & Balance Summary -->
        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="panel-card">
                    <div class="small text-muted">Actual Monthly Income</div>
                    <div class="h5 fw-bold text-success mb-0 mt-1">&#8377;<%= totalIncome %></div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="panel-card">
                    <div class="small text-muted">Actual Recorded Expenses</div>
                    <div class="h5 fw-bold mb-0 mt-1">&#8377;<%= totalExpenses %></div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="panel-card">
                    <div class="small text-muted">Actual Remaining Balance</div>
                    <div class="h5 fw-bold <%= remainingBalance.compareTo(BigDecimal.ZERO) < 0 ? "text-danger" : "text-primary" %> mb-0 mt-1">&#8377;<%= remainingBalance %></div>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-lg-5">
                <div class="panel-card h-100">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h2 class="h6 fw-bold mb-0">Upcoming Planned Expenses</h2>
                        <a href="<%= request.getContextPath() %>/planned-expenses?month=<%= HtmlUtil.esc(monthKey) %>" class="small text-decoration-none">Manage</a>
                    </div>
                    <% if (plannedList == null || plannedList.isEmpty()) { %>
                        <p class="text-muted small mb-0">No planned expenses added for this month yet.</p>
                    <% } else { %>
                        <div class="table-responsive">
                            <table class="table table-sm align-middle mb-0">
                                <thead><tr class="small text-muted"><th>Expense</th><th>Category</th><th class="text-end">Planned</th></tr></thead>
                                <tbody>
                                <% for (PlannedExpense p : plannedList) { %>
                                    <tr>
                                        <td class="fw-medium"><%= HtmlUtil.esc(p.getExpenseName()) %></td>
                                        <td class="small text-muted"><%= HtmlUtil.esc(p.getCategory()) %></td>
                                        <td class="text-end fw-semibold">&#8377;<%= p.getPlannedAmount() %></td>
                                    </tr>
                                <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } %>
                </div>
            </div>

            <div class="col-lg-7">
                <div class="panel-card h-100">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h2 class="h6 fw-bold mb-0">Recent Actual Expenses</h2>
                        <a href="<%= request.getContextPath() %>/expenses?month=<%= HtmlUtil.esc(monthKey) %>" class="small text-decoration-none">View All</a>
                    </div>
                    <% if (recent == null || recent.isEmpty()) { %>
                        <p class="text-muted small mb-0">No actual expenses logged this month.</p>
                    <% } else { %>
                        <div class="table-responsive">
                            <table class="table table-sm align-middle mb-0">
                                <thead>
                                    <tr class="text-muted small">
                                        <th>Expense</th><th>Category</th><th>Date</th><th class="text-end">Amount</th>
                                    </tr>
                                </thead>
                                <tbody>
                                <% for (Expense e : recent) { %>
                                    <tr>
                                        <td class="fw-medium"><%= HtmlUtil.esc(e.getExpenseName()) %></td>
                                        <td class="small text-muted"><%= HtmlUtil.esc(e.getCategoryName()) %></td>
                                        <td class="small text-muted"><%= e.getExpenseDate() %></td>
                                        <td class="text-end fw-semibold">&#8377;<%= e.getAmount() %></td>
                                    </tr>
                                <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </main>
</div>

<script src="<%= request.getContextPath() %>/assets/js/app.js"></script>
<script>
// 1. Doughnut Chart: Used Budget vs Remaining Budget
new Chart(document.getElementById("budgetDoughnutChart"), {
    type: "doughnut",
    data: {
        labels: ["Used (Planned)", "Remaining Budget"],
        datasets: [{
            data: [<%= totalPlanned %>, <%= chartRemaining %>],
            backgroundColor: [<%= "exceeded".equals(budgetStatusClass) ? "'#ea7c8d'" : ("full".equals(budgetStatusClass) ? "'#f5d061'" : "'#f6b289'") %>, "#7cd4ad"],
            borderWidth: 1
        }]
    },
    options: { responsive: true, plugins: { legend: { position: "bottom" } } }
});

// 2. Bar Chart: Monthly Budget vs Planned Expenses
new Chart(document.getElementById("budgetBarChart"), {
    type: "bar",
    data: {
        labels: ["Monthly Budget", "Planned Expenses"],
        datasets: [{
            label: "Amount (INR)",
            data: [<%= monthlyBudget %>, <%= totalPlanned %>],
            backgroundColor: ["#b7a7eb", <%= "exceeded".equals(budgetStatusClass) ? "'#ea7c8d'" : "'#7cd4ad'" %>],
            borderRadius: 8
        }]
    },
    options: {
        responsive: true,
        plugins: { legend: { display: false } },
        scales: { y: { beginAtZero: true } }
    }
});

// 3. Pie Chart: Category-wise Planned Expenses
<% if (plannedCategoryTotals != null && !plannedCategoryTotals.isEmpty()) { %>
new Chart(document.getElementById("plannedPieChart"), {
    type: "pie",
    data: {
        labels: [<% int pi = 0; for (String k : plannedCategoryTotals.keySet()) { if (pi++ > 0) out.print(","); out.print("'" + HtmlUtil.jsEsc(k) + "'"); } %>],
        datasets: [{
            data: [<% int pv = 0; for (BigDecimal v : plannedCategoryTotals.values()) { if (pv++ > 0) out.print(","); out.print(v); } %>],
            backgroundColor: ["#7cd4ad", "#8fc7f0", "#b7a7eb", "#f6b289", "#f29fb0", "#f7dc88", "#a6e1d8"]
        }]
    },
    options: { responsive: true, plugins: { legend: { position: "bottom" } } }
});
<% } %>
</script>
</body>
</html>
