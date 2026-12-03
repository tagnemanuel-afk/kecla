<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map, java.util.List, java.text.NumberFormat, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier Analytics - KeclaSARL</title>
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
        
        .stat-card.primary .stat-label {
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
        
        .supplier-rating {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .rating-stars {
            color: var(--warning);
        }
        
        .rating-value {
            font-weight: 600;
            min-width: 40px;
        }
        
        .performance-indicator {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .performance-excellent {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .performance-good {
            background: rgba(212, 165, 116, 0.1);
            color: var(--secondary);
        }
        
        .performance-fair {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .performance-poor {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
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
        
        .top-suppliers-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-top: 24px;
        }
        
        .top-supplier-card {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
        }
        
        .supplier-rank {
            font-size: 14px;
            font-weight: 600;
            color: var(--primary);
            margin-bottom: 8px;
        }
        
        .supplier-name {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .supplier-metrics {
            display: flex;
            justify-content: space-between;
            margin-top: 16px;
        }
        
        .metric {
            text-align: center;
        }
        
        .metric-value {
            font-size: 18px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .metric-label {
            font-size: 12px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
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
                        <h1>Supplier Analytics</h1>
                        <p>Comprehensive supplier performance metrics and insights</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-secondary">
                        Back to Suppliers
                    </a>
                </div>
                
                <div class="date-filter">
                    <form method="get" action="${pageContext.request.contextPath}/suppliers/analytics" class="filter-form">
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
                        <a href="${pageContext.request.contextPath}/suppliers/analytics" class="btn btn-secondary">
                            Reset
                        </a>
                    </form>
                </div>
                
                <%
                    Map<String, Object> performanceData = (Map<String, Object>) request.getAttribute("performanceData");
                    Map<String, Object> topSuppliersData = (Map<String, Object>) request.getAttribute("topSuppliersData");
                    
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    NumberFormat numberFormat = NumberFormat.getInstance();
                    numberFormat.setMaximumFractionDigits(1);
                    
                    if (performanceData == null || !(Boolean) performanceData.get("success")) {
                %>
                        <div class="alert alert-error">
                            Unable to load supplier analytics. Please try again later.
                        </div>
                <%
                        return;
                    }
                    
                    List<Map<String, Object>> supplierStats = (List<Map<String, Object>>) performanceData.get("supplierStats");
                    List<Map<String, Object>> topSuppliers = topSuppliersData != null && (Boolean) topSuppliersData.get("success") ? 
                        (List<Map<String, Object>>) topSuppliersData.get("topSuppliers") : null;
                    
                    double totalRevenue = 0;
                    double avgRating = 0;
                    int totalSuppliers = supplierStats.size();
                    int activeSuppliers = 0;
                    
                    for (Map<String, Object> stat : supplierStats) {
                        double revenue = (Double) stat.get("totalAmount");
                        totalRevenue += revenue;
                        avgRating += (Double) stat.get("rating");
                        if (revenue > 0) activeSuppliers++;
                    }
                    
                    if (totalSuppliers > 0) {
                        avgRating /= totalSuppliers;
                    }
                %>
                
                <div class="stats-grid">
                    <div class="stat-card primary">
                        <div class="stat-header">
                            <div class="stat-label">Active Suppliers</div>
                        </div>
                        <div class="stat-value"><%= activeSuppliers %></div>
                        <div class="stat-details">
                            <%= totalSuppliers %> total suppliers · <%= (totalSuppliers - activeSuppliers) %> inactive
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-label">Total Revenue</div>
                        </div>
                        <div class="stat-value"><%= currencyFormat.format(totalRevenue) %></div>
                        <div class="stat-details">
                            Total purchase amount from all suppliers
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-label">Average Rating</div>
                        </div>
                        <div class="stat-value"><%= numberFormat.format(avgRating) %>/5.0</div>
                        <div class="stat-details">
                            Average supplier rating across all active suppliers
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-label">Date Range</div>
                        </div>
                        <div class="stat-value">
                            <%= request.getParameter("startDate") != null ? 
                                request.getParameter("startDate").replaceAll("-", "/") : "N/A" %>
                        </div>
                        <div class="stat-details">
                            to <%= request.getParameter("endDate") != null ? 
                                request.getParameter("endDate").replaceAll("-", "/") : "Today" %>
                        </div>
                    </div>
                </div>
                
                <!-- Top Suppliers Section -->
                <% if (topSuppliers != null && !topSuppliers.isEmpty()) { %>
                    <div class="analytics-section">
                        <div class="section-header">
                            <h2 class="section-title">Top Performing Suppliers</h2>
                            <div style="font-size: 13px; color: var(--text-muted);">
                                By total purchase amount
                            </div>
                        </div>
                        
                        <div class="top-suppliers-grid">
                            <% for (int i = 0; i < Math.min(topSuppliers.size(), 6); i++) { 
                                Map<String, Object> supplier = topSuppliers.get(i);
                                double rating = (Double) supplier.get("rating");
                                String performanceClass = "performance-fair";
                                if (rating >= 4.5) performanceClass = "performance-excellent";
                                else if (rating >= 4.0) performanceClass = "performance-good";
                                else if (rating >= 3.0) performanceClass = "performance-fair";
                                else performanceClass = "performance-poor";
                            %>
                                <div class="top-supplier-card">
                                    <div class="supplier-rank">#<%= i + 1 %></div>
                                    <div class="supplier-name"><%= supplier.get("supplierName") %></div>
                                    <div style="font-size: 14px; color: var(--text-muted); margin-bottom: 12px;">
                                        <%= supplier.get("contactPerson") %>
                                    </div>
                                    
                                    <div class="supplier-rating">
                                        <div class="rating-stars">
                                            <%
                                                String stars = "";
                                                for (int j = 1; j <= 5; j++) {
                                                    if (j <= Math.floor(rating)) {
                                                        stars += "★";
                                                    } else if (j == Math.ceil(rating) && rating % 1 >= 0.5) {
                                                        stars += "½";
                                                    } else {
                                                        stars += "☆";
                                                    }
                                                }
                                            %>
                                            <%= stars %>
                                        </div>
                                        <div class="rating-value"><%= numberFormat.format(rating) %></div>
                                        <span class="performance-indicator <%= performanceClass %>">
                                            <% if (rating >= 4.5) out.print("Excellent");
                                               else if (rating >= 4.0) out.print("Good");
                                               else if (rating >= 3.0) out.print("Fair");
                                               else out.print("Poor"); %>
                                        </span>
                                    </div>
                                    
                                    <div class="supplier-metrics">
                                        <div class="metric">
                                            <div class="metric-value"><%= supplier.get("orderCount") %></div>
                                            <div class="metric-label">Orders</div>
                                        </div>
                                        <div class="metric">
                                            <div class="metric-value"><%= currencyFormat.format((Double) supplier.get("totalPurchase")) %></div>
                                            <div class="metric-label">Total</div>
                                        </div>
                                    </div>
                                </div>
                            <% } %>
                        </div>
                    </div>
                <% } %>
                
                <!-- Supplier Performance Table -->
                <div class="analytics-section">
                    <div class="section-header">
                        <h2 class="section-title">Supplier Performance Summary</h2>
                        <span style="font-size: 13px; color: var(--text-muted);">
                            <%= supplierStats.size() %> suppliers
                        </span>
                    </div>
                    
                    <% if (!supplierStats.isEmpty()) { %>
                        <div class="table-container">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Supplier</th>
                                        <th>Rating</th>
                                        <th>Orders</th>
                                        <th>Total Amount</th>
                                        <th>Average Order</th>
                                        <th>Performance</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Map<String, Object> stat : supplierStats) { 
                                        double rating = (Double) stat.get("rating");
                                        int orderCount = (Integer) stat.get("orderCount");
                                        double totalAmount = (Double) stat.get("totalAmount");
                                        double avgOrder = (Double) stat.get("avgOrderValue");
                                        
                                        String performanceClass = "performance-fair";
                                        String performanceText = "Fair";
                                        if (rating >= 4.5 && orderCount >= 10) {
                                            performanceClass = "performance-excellent";
                                            performanceText = "Excellent";
                                        } else if (rating >= 4.0 && orderCount >= 5) {
                                            performanceClass = "performance-good";
                                            performanceText = "Good";
                                        } else if (rating >= 3.0) {
                                            performanceClass = "performance-fair";
                                            performanceText = "Fair";
                                        } else {
                                            performanceClass = "performance-poor";
                                            performanceText = "Poor";
                                        }
                                        
                                        String stars = "";
                                        for (int j = 1; j <= 5; j++) {
                                            if (j <= Math.floor(rating)) {
                                                stars += "★";
                                            } else if (j == Math.ceil(rating) && rating % 1 >= 0.5) {
                                                stars += "½";
                                            } else {
                                                stars += "☆";
                                            }
                                        }
                                    %>
                                        <tr>
                                            <td>
                                                <div style="font-weight: 600;"><%= stat.get("supplierName") %></div>
                                                <div style="font-size: 12px; color: var(--text-muted);">
                                                    ID: #<%= stat.get("supplierID") %>
                                                </div>
                                            </td>
                                            <td>
                                                <div class="supplier-rating">
                                                    <div class="rating-stars"><%= stars %></div>
                                                    <div class="rating-value"><%= numberFormat.format(rating) %></div>
                                                </div>
                                            </td>
                                            <td><%= orderCount %></td>
                                            <td><strong><%= currencyFormat.format(totalAmount) %></strong></td>
                                            <td><%= currencyFormat.format(avgOrder) %></td>
                                            <td>
                                                <span class="performance-indicator <%= performanceClass %>">
                                                    <%= performanceText %>
                                                </span>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <h3>No Supplier Data Available</h3>
                            <p>No supplier performance data found for the selected date range.</p>
                        </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
</body>
</html>