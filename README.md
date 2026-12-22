# Monthly Budget Planner (Java JSP, Servlets, JDBC & MySQL)

A beginner-friendly web application built strictly with **Java (JSP & Servlets)**, **HTML/CSS/JavaScript/Bootstrap 5**, **JDBC**, **MySQL**, and **Apache Tomcat**.

> Note: This AI Studio preview sandbox runs Node.js without a JVM/Tomcat server, so the live preview stays as a web counterpart while this folder (`monthly-budget-planner-jsp/`) holds the **complete, real Java JSP + Servlet + MySQL project** ready to run in Eclipse or IntelliJ IDEA.

## Complete Folder Structure
```
monthly-budget-planner-jsp/
├── pom.xml
├── README.md
├── sql/
│   └── monthly_budget_planner.sql
└── src/main/
    ├── java/com/budget/
    │   ├── util/
    │   │   ├── DBConnection.java
    │   │   ├── PasswordUtil.java
    │   │   └── HtmlUtil.java
    │   ├── model/
    │   │   ├── User.java
    │   │   ├── Income.java
    │   │   ├── Expense.java
    │   │   ├── PlannedExpense.java
    │   │   ├── BudgetCategory.java
    │   │   └── MonthlyBudget.java
    │   ├── dao/
    │   │   ├── UserDAO.java
    │   │   ├── IncomeDAO.java
    │   │   ├── ExpenseDAO.java
    │   │   ├── PlannedExpenseDAO.java
    │   │   └── BudgetDAO.java
    │   └── servlet/
    │       ├── RegisterServlet.java
    │       ├── LoginServlet.java
    │       ├── LogoutServlet.java
    │       ├── DashboardServlet.java
    │       ├── IncomeServlet.java
    │       ├── ExpenseServlet.java
    │       ├── PlannedExpenseServlet.java
    │       ├── BudgetServlet.java
    │       └── ReportServlet.java
    └── webapp/
        ├── WEB-INF/
        │   └── web.xml
        ├── assets/
        │   ├── css/style.css
        │   └── js/app.js
        ├── includes/
        │   └── sidebar.jsp
        ├── index.jsp
        ├── login.jsp
        ├── register.jsp
        ├── dashboard.jsp
        ├── income.jsp
        ├── expenses.jsp
        ├── planned_expenses.jsp
        ├── budget.jsp
        └── reports.jsp
```

## How Java Connects to MySQL Using JDBC
1. **Load MySQL Driver**: `Class.forName("com.mysql.cj.jdbc.Driver");` registers the MySQL Connector/J driver with `DriverManager`.
2. **Open Connection**: `DriverManager.getConnection(url, user, password)` creates a live socket session to the `monthly_budget_planner` database.
3. **Prepare SQL Statement**: Every DAO uses `PreparedStatement` with `?` placeholders to bind user inputs safely and prevent SQL injection.
4. **Execute & Map Results**: `executeQuery()` returns a `ResultSet` (mapped into Java model objects like `Expense`, `Income`); `executeUpdate()` runs `INSERT`, `UPDATE`, or `DELETE`.
5. **Auto-Close Resources**: `try-with-resources` automatically closes `Connection`, `PreparedStatement`, and `ResultSet` to prevent memory leaks.

## Step 1: Create the MySQL Database
Open MySQL Workbench or terminal and run:
```bash
mysql -u root -p < sql/monthly_budget_planner.sql
```

## Step 2: Set Database Environment Variables
Set these before starting Tomcat (never hardcode real passwords in Git):
- `DB_URL` = `jdbc:mysql://localhost:3306/monthly_budget_planner?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC`
- `DB_USER` = `root`
- `DB_PASSWORD` = `your_mysql_password`

## Step 3A: Run in Eclipse IDE (with Apache Tomcat 10.1)
1. Install **Eclipse IDE for Enterprise Java and Web Developers**, **JDK 17+**, **MySQL 8.0**, and **Apache Tomcat 10.1**.
2. File → Import → Maven → **Existing Maven Projects** → select `monthly-budget-planner-jsp/` → Finish.
3. Right-click project → Properties → Targeted Runtimes → check **Apache Tomcat v10.1** → Apply.
4. Window → Show View → **Servers** → double-click Tomcat v10.1 → **Open launch configuration** → Environment tab → add `DB_URL`, `DB_USER`, `DB_PASSWORD`.
5. Right-click project → **Run As → Run on Server** → choose Tomcat v10.1.
6. Open `http://localhost:8080/monthly-budget-planner/` in your browser.

## Step 3B: Run in IntelliJ IDEA Ultimate (or Smart Tomcat plugin)
1. File → Open → select `monthly-budget-planner-jsp/pom.xml` → Open as Project.
2. Wait for Maven to download `mysql-connector-j` and `jakarta.servlet-api`.
3. Run → Edit Configurations → **+ → Tomcat Server → Local** (point to Tomcat 10.1 folder).
4. In the **Deployment** tab → **+** → Artifact → `monthly-budget-planner:war exploded`, set Application context to `/monthly-budget-planner`.
5. In the **Server** tab → Environment variables → add `DB_URL`, `DB_USER`, `DB_PASSWORD`.
6. Click **Run** and visit `http://localhost:8080/monthly-budget-planner/`.

> **Using Tomcat 9?** Tomcat 9 uses `javax.servlet.*` instead of `jakarta.servlet.*`. If you must use Tomcat 9, change `jakarta.servlet` imports to `javax.servlet` and set `javax.servlet-api` 4.0.1 in `pom.xml`.
