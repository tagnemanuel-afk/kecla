<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Summary - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2C5F5D;
            --primary-light: #3A7B78;
            --secondary: #D4A574;
            --accent: #E8956F;
            --background: #F8F6F3;
            --surface: #FFFFFF;
            --text: #1A1A1A;
            --text-muted: #6B7280;
            --border: #E5E7EB;
            --success: #059669;
            --warning: #F59E0B;
            --info: #3B82F6;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Manrope', sans-serif;
            background: var(--background);
            color: var(--text);
            line-height: 1.6;
        }
        
        .layout {
            display: flex;
            min-height: 100vh;
        }
        
        .main-content {
            flex: 1;
            margin-left: 280px;
            transition: margin-left 0.3s ease;
        }
        
        .content {
            padding: 2rem;
        }
        
        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--text-muted);
            font-size: 0.9rem;
            margin-bottom: 1.5rem;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }
        
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }
        
        .header-left h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            color: var(--primary);
            font-weight: 700;
            margin-bottom: 0.5rem;
        }
        
        .header-left p {
            color: var(--text-muted);
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 12px;
            font-family: 'Manrope', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
            box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2);
        }
        
        .btn-primary:hover {
            background: var(--primary-light);
            transform: translateY(-2px);
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-bottom: 2rem;
        }
        
        .stat-card {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            border-left: 4px solid var(--primary);
        }
        
        .stat-icon {
            font-size: 2rem;
            margin-bottom: 0.5rem;
        }
        
        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
            font-family: 'Literata', serif;
            margin-bottom: 0.25rem;
        }
        
        .stat-label {
            color: var(--text-muted);
            font-size: 0.9rem;
        }
        
        .card {
            background: var(--surface);
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            margin-bottom: 2rem;
        }
        
        .card-header {
            padding: 1.5rem 2rem;
            border-bottom: 1px solid var(--border);
        }
        
        .card-header h2 {
            font-family: 'Literata', serif;
            color: var(--primary);
            font-size: 1.5rem;
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        thead {
            background: var(--background);
        }
        
        th {
            padding: 1rem 1.5rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary);
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        td {
            padding: 1rem 1.5rem;
            border-bottom: 1px solid var(--border);
        }
        
        tbody tr:hover {
            background: var(--background);
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 2rem;
            padding: 2rem;
        }
        
        .info-item {
            padding: 1rem 0;
            border-bottom: 1px solid var(--border);
        }
        
        .info-label {
            font-weight: 600;
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 0.5rem;
        }
        
        .info-value {
            color: var(--text);
            font-size: 1.25rem;
            font-weight: 600;
        }
        
        .metric-card {
            background: var(--background);
            padding: 1.5rem;
            border-radius: 12px;
            border: 2px solid var(--border);
        }
        
        .metric-header {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            margin-bottom: 1rem;
        }
        
        .metric-icon {
            font-size: 1.5rem;
        }
        
        .metric-title {
            font-weight: 600;
            color: var(--text-muted);
            font-size: 0.9rem;
        }
        
        .metric-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
            font-family: 'Literata', serif;
        }
        
        .metric-subtitle {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-top: 0.25rem;
        }
        
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            color: var(--text-muted);
        }
        
        .empty-state-icon {
            font-size: 4rem;
            margin-bottom: 1rem;
        }
        
        .progress-bar {
            height: 10px;
            background: var(--border);
            border-radius: 5px;
            overflow: hidden;
            margin-top: 0.5rem;
        }
        
        .progress-fill {
            height: 100%;
            background: var(--primary);
            transition: width 0.3s ease;
        }
        
        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }
            
            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <%
        Location location = (Location) request.getAttribute("location");
        Map<String, Object> stockSummary = (Map<String, Object>) request.getAttribute("stockSummary");
        List<Stock> stockList = (List<Stock>) request.getAttribute("stockList");
        
        if (location == null) {
            response.sendRedirect(request.getContextPath() + "/locations");
            return;
        }
        
        DecimalFormat df = new DecimalFormat("#,##0.00");
        SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
        
        // Extract summary data
        int uniqueItems = 0;
        int totalUnits = 0;
        double totalValue = 0;
        int totalBatches = 0;
        
        if (stockSummary != null && stockSummary.get("success") != null && (Boolean) stockSummary.get("success")) {
            uniqueItems = (Integer) stockSummary.get("uniqueItems");
            totalUnits = (Integer) stockSummary.get("totalUnits");
            totalValue = (Double) stockSummary.get("totalValue");
            totalBatches = (Integer) stockSummary.get("totalBatches");
        }
        
        double avgValuePerItem = uniqueItems > 0 ? totalValue / uniqueItems : 0;
        double avgUnitsPerItem = uniqueItems > 0 ? (double) totalUnits / uniqueItems : 0;
    %>
    
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>›</span>
                    <a href="${pageContext.request.contextPath}/locations">Locations</a>
                    <span>›</span>
                    <a href="${pageContext.request.contextPath}/locations/view?id=<%= location.getLocationID() %>">
                        <%= location.getLocationName() %>
                    </a>
                    <span>›</span>
                    <span>Stock Summary</span>
                </div>
                
                <div class="header">
                    <div class="header-left">
                        <h1>📊 Stock Summary</h1>
                        <p><%= location.getLocationName() %> - Detailed Inventory Analysis</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/locations/view?id=<%= location.getLocationID() %>" 
                       class="btn btn-primary">
                        ← Back to Location
                    </a>
                </div>
                
                <!-- Key Metrics -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon">📦</div>
                        <div class="stat-value"><%= uniqueItems %></div>
                        <div class="stat-label">Unique Items</div>
                    </div>
                    
                    <div class="stat-card" style="border-left-color: var(--secondary);">
                        <div class="stat-icon">📊</div>
                        <div class="stat-value"><%= totalUnits %></div>
                        <div class="stat-label">Total Units</div>
                    </div>
                    
                    <div class="stat-card" style="border-left-color: var(--accent);">
                        <div class="stat-icon">💰</div>
                        <div class="stat-value">$<%= df.format(totalValue) %></div>
                        <div class="stat-label">Total Value</div>
                    </div>
                    
                    <div class="stat-card" style="border-left-color: var(--info);">
                        <div class="stat-icon">🏷️</div>
                        <div class="stat-value"><%= totalBatches %></div>
                        <div class="stat-label">Total Batches</div>
                    </div>
                </div>
                
                <!-- Calculated Metrics -->
                <div class="card">
                    <div class="card-header">
                        <h2>📈 Calculated Metrics</h2>
                    </div>
                    <div class="info-grid">
                        <div class="metric-card">
                            <div class="metric-header">
                                <span class="metric-icon">💵</span>
                                <span class="metric-title">Average Value per Item</span>
                            </div>
                            <div class="metric-value">$<%= df.format(avgValuePerItem) %></div>
                            <div class="metric-subtitle">Total value divided by unique items</div>
                        </div>
                        
                        <div class="metric-card">
                            <div class="metric-header">
                                <span class="metric-icon">📊</span>
                                <span class="metric-title">Average Units per Item</span>
                            </div>
                            <div class="metric-value"><%= df.format(avgUnitsPerItem) %></div>
                            <div class="metric-subtitle">Total units divided by unique items</div>
                        </div>
                        
                        <div class="metric-card">
                            <div class="metric-header">
                                <span class="metric-icon">🏷️</span>
                                <span class="metric-title">Batches per Item</span>
                            </div>
                            <div class="metric-value"><%= uniqueItems > 0 ? df.format((double) totalBatches / uniqueItems) : "0.00" %></div>
                            <div class="metric-subtitle">Average batch diversity</div>
                        </div>
                        
                        <div class="metric-card">
                            <div class="metric-header">
                                <span class="metric-icon">📦</span>
                                <span class="metric-title">Units per Batch</span>
                            </div>
                            <div class="metric-value"><%= totalBatches > 0 ? df.format((double) totalUnits / totalBatches) : "0.00" %></div>
                            <div class="metric-subtitle">Average batch size</div>
                        </div>
                    </div>
                </div>
                
                <!-- Detailed Stock Breakdown -->
                <% if (stockList != null && !stockList.isEmpty()) { %>
                    <div class="card">
                        <div class="card-header">
                            <h2>📦 Detailed Stock Breakdown</h2>
                        </div>
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Stock ID</th>
                                        <th>Item ID</th>
                                        <th>Batch ID</th>
                                        <th>Quantity</th>
                                        <th>% of Total Units</th>
                                        <th>Last Updated</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Stock stock : stockList) { 
                                        double percentOfTotal = totalUnits > 0 ? (stock.getQuantity() / (double) totalUnits * 100) : 0;
                                    %>
                                    <tr>
                                        <td><strong>#<%= stock.getStockID() %></strong></td>
                                        <td>Item #<%= stock.getItemID() %></td>
                                        <td>Batch #<%= stock.getBatchID() %></td>
                                        <td>
                                            <strong><%= stock.getQuantity() %> units</strong>
                                            <div class="progress-bar">
                                                <div class="progress-fill" style="width: <%= percentOfTotal %>%"></div>
                                            </div>
                                        </td>
                                        <td><%= df.format(percentOfTotal) %>%</td>
                                        <td><%= stock.getLastUpdated() != null ? sdf.format(stock.getLastUpdated()) : "N/A" %></td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                <% } else { %>
                    <div class="card">
                        <div class="empty-state">
                            <div class="empty-state-icon">📦</div>
                            <h3>No Stock Data</h3>
                            <p>This location currently has no stock items.</p>
                        </div>
                    </div>
                <% } %>
                
                <!-- Location Information -->
                <div class="card">
                    <div class="card-header">
                        <h2>ℹ️ Location Information</h2>
                    </div>
                    <div class="info-grid">
                        <div class="info-item">
                            <div class="info-label">Location Name</div>
                            <div class="info-value"><%= location.getLocationName() %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Location Type</div>
                            <div class="info-value"><%= location.getLocationType().replace("_", " ") %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Status</div>
                            <div class="info-value" style="color: <%= location.isActive() ? "var(--success)" : "var(--text-muted)" %>">
                                <%= location.isActive() ? "Active" : "Inactive" %>
                            </div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Created Date</div>
                            <div class="info-value">
                                <%= location.getCreatedDate() != null ? sdf.format(location.getCreatedDate()) : "N/A" %>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
