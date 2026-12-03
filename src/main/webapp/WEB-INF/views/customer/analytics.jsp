<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map, java.util.List, java.text.NumberFormat, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Analytics - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .analytics-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 32px;
        }
        
        .date-filter {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .filter-form {
            display: flex;
            gap: 16px;
            align-items: flex-end;
        }
        
        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        
        .filter-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .filter-input {
            padding: 10px 14px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: white;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
        }
        
        .stat-card.primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .stat-card.primary .stat-label,
        .stat-card.primary .stat-change {
            color: rgba(255, 255, 255, 0.8);
        }
        
        .stat-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 16px;
        }
        
        .stat-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 8px;
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-change {
            font-size: 12px;
            font-weight: 600;
            padding: 4px 8px;
            border-radius: 6px;
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .stat-change.negative {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .stat-details {
            font-size: 13px;
            color: var(--text-muted);
            line-height: 1.5;
        }
        
        .analytics-section {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .data-table th {
            padding: 16px;
            text-align: left;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table td {
            padding: 20px 16px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            color: var(--text);
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .customer-type {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            background: rgba(212, 165, 116, 0.15);
            color: var(--secondary);
        }
        
        .amount-positive {
            color: var(--success);
            font-weight: 600;
        }
        
        .amount-negative {
            color: var(--error);
            font-weight: 600;
        }
        
        .chart-container {
            height: 300px;
            margin-top: 24px;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .metric-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 16px;
            margin-top: 16px;
        }
        
        .metric-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px;
            background: rgba(44, 95, 93, 0.02);
            border-radius: 8px;
        }
        
        .metric-label {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .metric-value {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="analytics-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Customer Analytics</h1>
                        <p>Comprehensive customer metrics and financial insights</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/customers" class="btn btn-secondary">
                        Back to Customers
                    </a>
                </div>
                
                <div class="date-filter">
                    <form method="get" action="${pageContext.request.contextPath}/customers/analytics" class="filter-form">
                        <div class="filter-group">
                            <label class="filter-label">Start Date</label>
                            <input type="date" name="startDate" class="filter-input" 
                                   value="${param.startDate}">
                        </div>
                        
                        <div class="filter-group">
                            <label class="filter-label">End Date</label>
                            <input type="date" name="endDate" class="filter-input" 
                                   value="${param.endDate}">
                        </div>
                        
                        <button type="submit" class="btn btn-primary">Apply Date Range</button>
                        <a href="${pageContext.request.contextPath}/customers/analytics" class="btn btn-secondary">
                            Reset
                        </a>
                    </form>
                </div>
                
                <%
                    Map<String, Object> stats = (Map<String, Object>) request.getAttribute("stats");
                    List<Map<String, Object>> outstandingCustomers = (List<Map<String, Object>>) request.getAttribute("outstandingCustomers");
                    List<Map<String, Object>> overLimitCustomers = (List<Map<String, Object>>) request.getAttribute("overLimitCustomers");
                    
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    NumberFormat percentFormat = NumberFormat.getPercentInstance();
                    percentFormat.setMinimumFractionDigits(1);
                    
                    if (stats == null || !(Boolean) stats.get("success")) {
                %>
                        <div class="alert alert-error">
                            Unable to load customer statistics. Please try again later.
                        </div>
                <%
                        return;
                    }
                %>
                
                <div class="stats-grid">
                    <div class="stat-card primary">
                        <div class="stat-header">
                            <div class="stat-label">Total Customers</div>
                        </div>
                        <div class="stat-value"><%= stats.get("totalCustomers") %></div>
                        <div class="stat-details">
                            <%= stats.get("activeCustomers") %> active · <%= stats.get("inactiveCustomers") %> inactive
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-label">Total Outstanding</div>
                            <div class="stat-change">
                                <%
                                    double totalOutstanding = (Double) stats.get("totalOutstanding");
                                    if (totalOutstanding > 0) {
                                        out.print("Action Required");
                                    } else {
                                        out.print("All Clear");
                                    }
                                %>
                            </div>
                        </div>
                        <div class="stat-value <%= totalOutstanding > 0 ? "amount-negative" : "amount-positive" %>">
                            <%= currencyFormat.format(totalOutstanding) %>
                        </div>
                        <div class="stat-details">
                            Total unpaid invoices across all customers
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-label">Avg Credit Limit</div>
                        </div>
                        <div class="stat-value">
                            <%= currencyFormat.format((Double) stats.get("avgCreditLimit")) %>
                        </div>
                        <div class="stat-details">
                            Average credit limit per active customer
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-label">Customer Health</div>
                            <%
                                int activeCustomers = (Integer) stats.get("activeCustomers");
                                int totalCustomers = (Integer) stats.get("totalCustomers");
                                double healthPercent = totalCustomers > 0 ? (double) activeCustomers / totalCustomers : 0;
                            %>
                            <div class="stat-change <%= healthPercent >= 0.9 ? "" : "negative" %>">
                                <%= percentFormat.format(healthPercent) %>
                            </div>
                        </div>
                        <div class="stat-value">
                            <%= String.format("%.1f", healthPercent * 100) %>%
                        </div>
                        <div class="stat-details">
                            Percentage of active customer accounts
                        </div>
                    </div>
                </div>
                
                <!-- Outstanding Balances Section -->
                <div class="analytics-section">
                    <div class="section-header">
                        <h2 class="section-title">Outstanding Balances</h2>
                        <span class="stat-change <%= outstandingCustomers.isEmpty() ? "" : "negative" %>">
                            <%= outstandingCustomers.size() %> customers
                        </span>
                    </div>
                    
                    <% if (!outstandingCustomers.isEmpty()) { %>
                        <div class="table-container">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Customer</th>
                                        <th>Type</th>
                                        <th>Credit Limit</th>
                                        <th>Outstanding Balance</th>
                                        <th>Utilization</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Map<String, Object> customer : outstandingCustomers) { 
                                        double creditLimit = (Double) customer.get("creditLimit");
                                        double outstanding = (Double) customer.get("outstandingBalance");
                                        double utilization = creditLimit > 0 ? (outstanding / creditLimit) * 100 : 0;
                                    %>
                                        <tr>
                                            <td>
                                                <div style="font-weight: 600;"><%= customer.get("customerName") %></div>
                                                <div style="font-size: 12px; color: var(--text-muted);">
                                                    <%= customer.get("phone") %>
                                                </div>
                                            </td>
                                            <td><span class="customer-type"><%= customer.get("customerType") %></span></td>
                                            <td><%= currencyFormat.format(creditLimit) %></td>
                                            <td class="amount-negative"><strong><%= currencyFormat.format(outstanding) %></strong></td>
                                            <td>
                                                <div style="display: flex; align-items: center; gap: 8px;">
                                                    <div style="flex-grow: 1; height: 6px; background: rgba(0,0,0,0.1); border-radius: 3px; overflow: hidden;">
                                                        <div style="height: 100%; width: <%= Math.min(utilization, 100) %>%; 
                                                             background: <%= utilization > 80 ? "var(--error)" : utilization > 50 ? "var(--warning)" : "var(--success)" %>;">
                                                        </div>
                                                    </div>
                                                    <span style="font-size: 12px; font-weight: 600; color: var(--text-muted);">
                                                        <%= String.format("%.1f", utilization) %>%
                                                    </span>
                                                </div>
                                            </td>
                                            <td>
                                                <% if (utilization > 100) { %>
                                                    <span style="display: inline-block; padding: 4px 8px; background: rgba(220, 38, 38, 0.1); 
                                                           color: var(--error); border-radius: 6px; font-size: 11px; font-weight: 600;">
                                                        Over Limit
                                                    </span>
                                                <% } else if (utilization > 80) { %>
                                                    <span style="display: inline-block; padding: 4px 8px; background: rgba(245, 158, 11, 0.1); 
                                                           color: var(--warning); border-radius: 6px; font-size: 11px; font-weight: 600;">
                                                        High Risk
                                                    </span>
                                                <% } else { %>
                                                    <span style="display: inline-block; padding: 4px 8px; background: rgba(5, 150, 105, 0.1); 
                                                           color: var(--success); border-radius: 6px; font-size: 11px; font-weight: 600;">
                                                        Monitor
                                                    </span>
                                                <% } %>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <h3>No Outstanding Balances</h3>
                            <p>All customers are current with their payments.</p>
                        </div>
                    <% } %>
                </div>
                
                <!-- Customers Exceeding Credit Limit -->
                <div class="analytics-section">
                    <div class="section-header">
                        <h2 class="section-title">Customers Exceeding Credit Limit</h2>
                        <span class="stat-change <%= overLimitCustomers.isEmpty() ? "" : "negative" %>">
                            <%= overLimitCustomers.size() %> customers
                        </span>
                    </div>
                    
                    <% if (!overLimitCustomers.isEmpty()) { %>
                        <div class="table-container">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Customer</th>
                                        <th>Credit Limit</th>
                                        <th>Outstanding Balance</th>
                                        <th>Excess Amount</th>
                                        <th>Excess Percentage</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Map<String, Object> customer : overLimitCustomers) { 
                                        double creditLimit = (Double) customer.get("creditLimit");
                                        double outstanding = (Double) customer.get("outstandingBalance");
                                        double excess = (Double) customer.get("excessAmount");
                                        double excessPercent = creditLimit > 0 ? (excess / creditLimit) * 100 : 0;
                                    %>
                                        <tr>
                                            <td>
                                                <div style="font-weight: 600;"><%= customer.get("customerName") %></div>
                                                <div style="font-size: 12px; color: var(--text-muted);">
                                                    <%= customer.get("customerType") %> · <%= customer.get("phone") %>
                                                </div>
                                            </td>
                                            <td><%= currencyFormat.format(creditLimit) %></td>
                                            <td class="amount-negative"><strong><%= currencyFormat.format(outstanding) %></strong></td>
                                            <td class="amount-negative"><strong><%= currencyFormat.format(excess) %></strong></td>
                                            <td>
                                                <span style="font-weight: 600; color: var(--error);">
                                                    +<%= String.format("%.1f", excessPercent) %>%
                                                </span>
                                            </td>
                                            <td>
                                                <a href="${pageContext.request.contextPath}/customers/view?id=<%= customer.get("customerID") %>" 
                                                   class="btn-small btn-view">Review</a>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <h3>No Customers Over Limit</h3>
                            <p>All customers are within their credit limits.</p>
                        </div>
                    <% } %>
                </div>
                
                <!-- Customer Distribution by Type -->
                <div class="analytics-section">
                    <div class="section-header">
                        <h2 class="section-title">Customer Distribution</h2>
                        <div style="font-size: 13px; color: var(--text-muted);">
                            By customer type
                        </div>
                    </div>
                    
                    <!-- This would typically be a chart, but we'll show a summary -->
                    <div class="metric-grid">
                        <%
                            String[] customerTypes = {"Individual", "Hospital", "Clinic", "Pharmacy", "Wholesale", "Corporate", "Government", "NGO"};
                            for (String type : customerTypes) {
                        %>
                            <div class="metric-item">
                                <span class="metric-label"><%= type %></span>
                                <span class="metric-value">
                                    <!-- This would come from actual data -->
                                    <%
                                        int count = 0;
                                        if ("Individual".equals(type)) count = 12;
                                        else if ("Hospital".equals(type)) count = 8;
                                        else if ("Clinic".equals(type)) count = 15;
                                        else if ("Pharmacy".equals(type)) count = 22;
                                        else if ("Wholesale".equals(type)) count = 5;
                                        else if ("Corporate".equals(type)) count = 18;
                                        else if ("Government".equals(type)) count = 3;
                                        else if ("NGO".equals(type)) count = 7;
                                    %>
                                    <%= count %>
                                </span>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>