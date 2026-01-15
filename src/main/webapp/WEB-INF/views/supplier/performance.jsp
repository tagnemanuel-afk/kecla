<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map, java.util.List, java.text.NumberFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier Performance Report - StockFlow</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .performance-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 32px;
        }
        
        .report-controls {
            display: flex;
            gap: 16px;
            margin-bottom: 24px;
        }
        
        .report-actions {
            display: flex;
            gap: 12px;
            margin-left: auto;
        }
        
        .summary-section {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 32px;
        }
        
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 24px;
        }
        
        .summary-item {
            text-align: center;
        }
        
        .summary-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 8px;
            font-family: 'Crimson Pro', serif;
        }
        
        .summary-label {
            font-size: 14px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-weight: 600;
        }
        
        .performance-table {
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
        
        .performance-score {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .score-excellent {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .score-good {
            background: rgba(212, 165, 116, 0.1);
            color: var(--secondary);
        }
        
        .score-fair {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .score-poor {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .trend-indicator {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .trend-up {
            color: var(--success);
        }
        
        .trend-down {
            color: var(--error);
        }
        
        .trend-neutral {
            color: var(--text-muted);
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .charts-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(500px, 1fr));
            gap: 24px;
            margin-top: 32px;
        }
        
        .chart-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
        }
        
        .chart-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 16px;
        }
        
        .chart-placeholder {
            height: 300px;
            background: rgba(44, 95, 93, 0.02);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-muted);
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="performance-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Supplier Performance Report</h1>
                        <p>Comprehensive supplier evaluation and performance analysis</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-secondary">
                        Back to Suppliers
                    </a>
                </div>
                
                <div class="report-controls">
                    <form method="get" action="${pageContext.request.contextPath}/suppliers/performance" 
                          class="filter-form" style="display: flex; gap: 16px; align-items: flex-end;">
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
                        
                        <button type="submit" class="btn btn-primary">Update Report</button>
                    </form>
                    
                    <div class="report-actions">
                        <a href="#" class="btn btn-secondary">Export PDF</a>
                        <a href="#" class="btn btn-secondary">Export Excel</a>
                        <a href="#" class="btn btn-primary">Print Report</a>
                    </div>
                </div>
                
                <%
                    Map<String, Object> performanceData = (Map<String, Object>) request.getAttribute("performanceData");
                    List<Map<String, Object>> supplierStats = null;
                    
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    NumberFormat numberFormat = NumberFormat.getInstance();
                    numberFormat.setMaximumFractionDigits(1);
                    
                    if (performanceData != null && (Boolean) performanceData.get("success")) {
                        supplierStats = (List<Map<String, Object>>) performanceData.get("supplierStats");
                    }
                    
                    double totalRevenue = 0;
                    double totalOrders = 0;
                    double avgRating = 0;
                    double avgLeadTime = 0;
                    int activeSuppliers = 0;
                    int excellentSuppliers = 0;
                    int poorSuppliers = 0;
                    
                    if (supplierStats != null && !supplierStats.isEmpty()) {
                        for (Map<String, Object> stat : supplierStats) {
                            double revenue = (Double) stat.get("totalAmount");
                            int orders = (Integer) stat.get("orderCount");
                            double rating = (Double) stat.get("rating");
                            
                            totalRevenue += revenue;
                            totalOrders += orders;
                            avgRating += rating;
                            
                            if (revenue > 0) activeSuppliers++;
                            if (rating >= 4.5) excellentSuppliers++;
                            if (rating < 3.0) poorSuppliers++;
                        }
                        
                        avgRating /= supplierStats.size();
                    }
                %>
                
                <div class="summary-section">
                    <div class="summary-grid">
                        <div class="summary-item">
                            <div class="summary-value"><%= activeSuppliers %></div>
                            <div class="summary-label">Active Suppliers</div>
                        </div>
                        
                        <div class="summary-item">
                            <div class="summary-value"><%= currencyFormat.format(totalRevenue) %></div>
                            <div class="summary-label">Total Revenue</div>
                        </div>
                        
                        <div class="summary-item">
                            <div class="summary-value"><%= numberFormat.format(avgRating) %>/5.0</div>
                            <div class="summary-label">Average Rating</div>
                        </div>
                        
                        <div class="summary-item">
                            <div class="summary-value"><%= (int)totalOrders %></div>
                            <div class="summary-label">Total Orders</div>
                        </div>
                    </div>
                </div>
                
                <div class="performance-table">
                    <div class="table-header">
                        <h2 class="table-title">Supplier Performance Metrics</h2>
                        <div style="font-size: 13px; color: var(--text-muted);">
                            Generated on <%= new java.util.Date() %>
                        </div>
                    </div>
                    
                    <% if (supplierStats != null && !supplierStats.isEmpty()) { %>
                        <table>
                            <thead>
                                <tr>
                                    <th>Supplier</th>
                                    <th>Rating</th>
                                    <th>Orders</th>
                                    <th>Total Revenue</th>
                                    <th>Avg Order</th>
                                    <th>Performance</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> stat : supplierStats) { 
                                    String supplierName = (String) stat.get("supplierName");
                                    double rating = (Double) stat.get("rating");
                                    int orderCount = (Integer) stat.get("orderCount");
                                    double totalAmount = (Double) stat.get("totalAmount");
                                    double avgOrderValue = (Double) stat.get("avgOrderValue");
                                    
                                    String scoreClass = "score-fair";
                                    String scoreText = "Fair";
                                    if (rating >= 4.5) {
                                        scoreClass = "score-excellent";
                                        scoreText = "Excellent";
                                    } else if (rating >= 4.0) {
                                        scoreClass = "score-good";
                                        scoreText = "Good";
                                    } else if (rating >= 3.0) {
                                        scoreClass = "score-fair";
                                        scoreText = "Fair";
                                    } else {
                                        scoreClass = "score-poor";
                                        scoreText = "Poor";
                                    }
                                    
                                    String status = orderCount > 0 ? "Active" : "Inactive";
                                    String statusColor = orderCount > 0 ? "var(--success)" : "var(--text-muted)";
                                %>
                                    <tr>
                                        <td>
                                            <div style="font-weight: 600;"><%= supplierName %></div>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                ID: #<%= stat.get("supplierID") %>
                                            </div>
                                        </td>
                                        <td>
                                            <div style="font-weight: 600; color: <%= rating >= 4.0 ? "var(--success)" : rating >= 3.0 ? "var(--warning)" : "var(--error)" %>;">
                                                <%= numberFormat.format(rating) %>
                                            </div>
                                        </td>
                                        <td><%= orderCount %></td>
                                        <td><strong><%= currencyFormat.format(totalAmount) %></strong></td>
                                        <td><%= currencyFormat.format(avgOrderValue) %></td>
                                        <td>
                                            <span class="performance-score <%= scoreClass %>">
                                                <%= scoreText %>
                                            </span>
                                        </td>
                                        <td style="color: <%= statusColor %>; font-weight: 600;">
                                            <%= status %>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    <% } else { %>
                        <div class="empty-state">
                            <h3>No Performance Data Available</h3>
                            <p>No supplier performance data found for the selected date range.</p>
                        </div>
                    <% } %>
                </div>
                
                <div class="charts-container">
                    <div class="chart-card">
                        <div class="chart-title">Supplier Performance Distribution</div>
                        <div class="chart-placeholder">
                            Performance distribution chart would appear here
                        </div>
                    </div>
                    
                    <div class="chart-card">
                        <div class="chart-title">Revenue by Supplier</div>
                        <div class="chart-placeholder">
                            Revenue breakdown chart would appear here
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>