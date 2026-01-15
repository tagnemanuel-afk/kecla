<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Map, java.text.NumberFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>
        <%= "outstanding".equals(request.getAttribute("viewType")) ? 
            "Customers with Outstanding Balances" : "Customers Exceeding Credit Limits" %> - StockFlow
    </title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .special-list-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 32px;
        }
        
        .summary-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 24px;
        }
        
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
        }
        
        .summary-item {
            text-align: center;
        }
        
        .summary-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 8px;
            font-family: 'Crimson Pro', serif;
        }
        
        .summary-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .summary-value.total-outstanding {
            color: var(--error);
        }
        
        .summary-value.total-excess {
            color: var(--warning);
        }
        
        .summary-value.customers-count {
            color: var(--primary);
        }
        
        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            border: 1px solid rgba(245, 158, 11, 0.2);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
        }
        
        .table-header {
            padding: 24px 28px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .table-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
        }
        
        .export-actions {
            display: flex;
            gap: 12px;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        thead th {
            padding: 16px 28px;
            text-align: left;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        tbody td {
            padding: 20px 28px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            color: var(--text);
        }
        
        tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        tbody tr:last-child td {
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
        
        .amount-cell {
            font-family: 'DM Sans', monospace;
            font-weight: 600;
        }
        
        .amount-outstanding {
            color: var(--error);
        }
        
        .amount-excess {
            color: var(--warning);
        }
        
        .credit-utilization {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .utilization-bar {
            flex-grow: 1;
            height: 6px;
            background: rgba(0,0,0,0.1);
            border-radius: 3px;
            overflow: hidden;
        }
        
        .utilization-fill {
            height: 100%;
            transition: width 0.3s ease;
        }
        
        .utilization-low { background: var(--success); }
        .utilization-medium { background: var(--warning); }
        .utilization-high { background: var(--error); }
        
        .utilization-percent {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            min-width: 45px;
        }
        
        .action-buttons {
            display: flex;
            gap: 8px;
        }
        
        .btn-small {
            padding: 8px 14px;
            font-size: 13px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
        }
        
        .btn-view {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .btn-view:hover {
            background: var(--primary);
            color: white;
        }
        
        .btn-contact {
            background: rgba(212, 165, 116, 0.1);
            color: var(--secondary);
        }
        
        .btn-contact:hover {
            background: var(--secondary);
            color: white;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="special-list-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>
                            <%= "outstanding".equals(request.getAttribute("viewType")) ? 
                                "Customers with Outstanding Balances" : "Customers Exceeding Credit Limits" %>
                        </h1>
                        <p>
                            <%= "outstanding".equals(request.getAttribute("viewType")) ? 
                                "Customers who have unpaid invoices requiring attention" : 
                                "Customers whose outstanding balances exceed their credit limits" %>
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/customers" class="btn btn-secondary">
                        Back to All Customers
                    </a>
                </div>
                
                <%
                    List<Map<String, Object>> customers = (List<Map<String, Object>>) request.getAttribute("customers");
                    String viewType = (String) request.getAttribute("viewType");
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    
                    double totalOutstanding = 0;
                    double totalExcess = 0;
                    double maxOutstanding = 0;
                    
                    if (customers != null) {
                        for (Map<String, Object> customer : customers) {
                            double outstanding = (Double) customer.get("outstandingBalance");
                            totalOutstanding += outstanding;
                            
                            if (outstanding > maxOutstanding) {
                                maxOutstanding = outstanding;
                            }
                            
                            if ("overLimit".equals(viewType) && customer.containsKey("excessAmount")) {
                                totalExcess += (Double) customer.get("excessAmount");
                            }
                        }
                    }
                %>
                
                <div class="summary-card">
                    <div class="summary-grid">
                        <div class="summary-item">
                            <div class="summary-value customers-count"><%= customers != null ? customers.size() : 0 %></div>
                            <div class="summary-label">Total Customers</div>
                        </div>
                        
                        <div class="summary-item">
                            <div class="summary-value total-outstanding"><%= currencyFormat.format(totalOutstanding) %></div>
                            <div class="summary-label">Total Outstanding</div>
                        </div>
                        
                        <% if ("overLimit".equals(viewType)) { %>
                            <div class="summary-item">
                                <div class="summary-value total-excess"><%= currencyFormat.format(totalExcess) %></div>
                                <div class="summary-label">Total Over Limit</div>
                            </div>
                        <% } %>
                        
                        <div class="summary-item">
                            <div class="summary-value"><%= currencyFormat.format(maxOutstanding) %></div>
                            <div class="summary-label">Highest Balance</div>
                        </div>
                    </div>
                </div>
                
                <% if ("overLimit".equals(viewType) && customers != null && !customers.isEmpty()) { %>
                    <div class="alert-warning">
                        <strong>Attention Required:</strong> 
                        These customers have exceeded their credit limits. Consider contacting them for payment 
                        or reviewing their credit terms.
                    </div>
                <% } %>
                
                <div class="table-container">
                    <div class="table-header">
                        <h2 class="table-title">
                            <%= "outstanding".equals(viewType) ? 
                                "Outstanding Balance Report" : "Credit Limit Violations" %>
                        </h2>
                        <div class="export-actions">
                            <a href="#" class="btn btn-secondary">Export to CSV</a>
                            <a href="#" class="btn btn-secondary">Print Report</a>
                        </div>
                    </div>
                    
                    <% if (customers != null && !customers.isEmpty()) { %>
                        <table>
                            <thead>
                                <tr>
                                    <th>Customer</th>
                                    <th>Type</th>
                                    <th>Credit Limit</th>
                                    <th>Outstanding Balance</th>
                                    <% if ("overLimit".equals(viewType)) { %>
                                        <th>Excess Amount</th>
                                    <% } %>
                                    <th>Credit Utilization</th>
                                    <th>Contact</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> customer : customers) { 
                                    double creditLimit = (Double) customer.get("creditLimit");
                                    double outstanding = (Double) customer.get("outstandingBalance");
                                    double utilization = creditLimit > 0 ? (outstanding / creditLimit) * 100 : 0;
                                    
                                    String utilizationClass = "utilization-low";
                                    if (utilization > 80) utilizationClass = "utilization-high";
                                    else if (utilization > 50) utilizationClass = "utilization-medium";
                                %>
                                    <tr>
                                        <td>
                                            <div style="font-weight: 600;"><%= customer.get("customerName") %></div>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                ID: #<%= customer.get("customerID") %>
                                            </div>
                                        </td>
                                        <td><span class="customer-type"><%= customer.get("customerType") %></span></td>
                                        <td class="amount-cell"><%= currencyFormat.format(creditLimit) %></td>
                                        <td class="amount-cell amount-outstanding"><%= currencyFormat.format(outstanding) %></td>
                                        
                                        <% if ("overLimit".equals(viewType)) { 
                                            double excess = (Double) customer.get("excessAmount");
                                        %>
                                            <td class="amount-cell amount-excess">
                                                <%= currencyFormat.format(excess) %>
                                            </td>
                                        <% } %>
                                        
                                        <td>
                                            <div class="credit-utilization">
                                                <div class="utilization-bar">
                                                    <div class="utilization-fill <%= utilizationClass %>" 
                                                         style="width: <%= Math.min(utilization, 100) %>%"></div>
                                                </div>
                                                <span class="utilization-percent">
                                                    <%= String.format("%.1f", utilization) %>%
                                                </span>
                                            </div>
                                        </td>
                                        
                                        <td>
                                            <% if (customer.get("phone") != null) { %>
                                                <div style="font-size: 13px;"><%= customer.get("phone") %></div>
                                            <% } %>
                                            <% if (customer.get("email") != null) { %>
                                                <div style="font-size: 12px; color: var(--text-muted);">
                                                    <%= customer.get("email") %>
                                                </div>
                                            <% } %>
                                        </td>
                                        
                                        <td>
                                            <div class="action-buttons">
                                                <a href="${pageContext.request.contextPath}/customers/view?id=<%= customer.get("customerID") %>" 
                                                   class="btn-small btn-view">View Details</a>
                                                <% if (customer.get("phone") != null) { %>
                                                    <a href="tel:<%= customer.get("phone") %>" 
                                                       class="btn-small btn-contact">Call</a>
                                                <% } %>
                                            </div>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    <% } else { %>
                        <div class="empty-state">
                            <h3>
                                <%= "outstanding".equals(viewType) ? 
                                    "No Outstanding Balances" : "No Customers Over Credit Limit" %>
                            </h3>
                            <p>
                                <%= "outstanding".equals(viewType) ? 
                                    "All customers are current with their payments." : 
                                    "All customers are within their credit limits." %>
                            </p>
                        </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
</body>
</html>