<%@ page import="com.budget.model.User, com.budget.util.HtmlUtil" %>
<%
    User navUser = (User) session.getAttribute("user");
    String activePage = (String) request.getAttribute("activePage");
    if (activePage == null) activePage = "";
    String navMonth = (String) request.getAttribute("monthKey");
    String monthQuery = (navMonth != null && !navMonth.isEmpty()) ? ("?month=" + HtmlUtil.esc(navMonth)) : "";
    String ctx = request.getContextPath();
%>
<div class="mobile-topbar">
    <span class="fw-bold">Monthly Budget Planner</span>
    <button type="button" class="btn btn-sm btn-outline-secondary" onclick="toggleSidebar()">Menu</button>
</div>
<aside id="sidebarNav" class="sidebar">
    <div class="brand-title">Monthly Budget Planner</div>
    <nav class="flex-grow-1">
        <a href="<%= ctx %>/dashboard<%= monthQuery %>" class="nav-item-link <%= "dashboard".equals(activePage) ? "active" : "" %>">Dashboard</a>
        <a href="<%= ctx %>/planned-expenses<%= monthQuery %>" class="nav-item-link <%= "planned".equals(activePage) ? "active" : "" %>">Planned Expenses</a>
        <a href="<%= ctx %>/income<%= monthQuery %>" class="nav-item-link <%= "income".equals(activePage) ? "active" : "" %>">Income</a>
        <a href="<%= ctx %>/expenses<%= monthQuery %>" class="nav-item-link <%= "expenses".equals(activePage) ? "active" : "" %>">Expenses</a>
        <a href="<%= ctx %>/budget<%= monthQuery %>" class="nav-item-link <%= "budget".equals(activePage) ? "active" : "" %>">Monthly Budget</a>
        <a href="<%= ctx %>/reports<%= monthQuery %>" class="nav-item-link <%= "reports".equals(activePage) ? "active" : "" %>">Reports</a>
    </nav>
    <div class="border-top pt-3 mt-3 px-2">
        <div class="small fw-semibold text-truncate"><%= navUser != null ? HtmlUtil.esc(navUser.getFullName()) : "Guest" %></div>
        <div class="small text-muted text-truncate mb-2">@<%= navUser != null ? HtmlUtil.esc(navUser.getUsername()) : "" %></div>
        <a href="<%= ctx %>/logout" class="btn btn-sm btn-outline-secondary w-100">Logout</a>
    </div>
</aside>
