<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Location Details - Stock Management System</title>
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
            --error: #DC2626;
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
        
        .header-actions {
            display: flex;
            gap: 1rem;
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
        
        .btn-secondary {
            background: var(--secondary);
            color: white;
        }
        
        .btn-secondary:hover {
            background: #C69563;
        }
        
        .status-badge {
            display: inline-block;
            padding: 0.5rem 1rem;
            border-radius: 8px;
            font-size: 0.9rem;
            font-weight: 600;
        }
        
        .status-active {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-inactive {
            background: rgba(107, 114, 128, 0.1);
            color: var(--text-muted);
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
        }
        
        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
            font-family: 'Literata', serif;
        }
        
        .stat-label {
            color: var(--text-muted);
            font-size: 0.9rem;
            margin-top: 0.25rem;
        }
        
        .info-card {
            background: var(--surface);
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            padding: 2rem;
            margin-bottom: 2rem;
        }
        
        .info-card h2 {
            font-family: 'Literata', serif;
            color: var(--primary);
            margin-bottom: 1.5rem;
            font-size: 1.5rem;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
        }
        
        .info-item {
            padding: 1rem 0;
            border-bottom: 1px solid var(--border);
        }
        
        .info-label {
            font-weight: 600;
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 0.25rem;
        }
        
        .info-value {
            color: var(--text);
            font-size: 1rem;
        }
        
        .location-type {
            display: inline-block;
            padding: 0.5rem 1rem;
            border-radius: 8px;
            font-weight: 600;
        }
        
        .type-warehouse {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .type-store {
            background: rgba(212, 165, 116, 0.1);
            color: var(--secondary);
        }
        
        .type-pharmacy {
            background: rgba(232, 149, 111, 0.1);
            color: var(--accent);
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }
        
        .section-header h3 {
            font-family: 'Literata', serif;
            color: var(--primary);
            font-size: 1.25rem;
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
            padding: 1rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary);
            font-size: 0.9rem;
        }
        
        td {
            padding: 1rem;
            border-bottom: 1px solid var(--border);
        }
        
        tbody tr:hover {
            background: var(--background);
        }
        
        .alert-box {
            padding: 1.5rem;
            border-radius: 12px;
            margin-bottom: 1rem;
        }
        
        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            border-left: 4px solid var(--warning);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            border-left: 4px solid var(--error);
        }
        
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            color: var(--text-muted);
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
        if (location == null) {
            response.sendRedirect(request.getContextPath() + "/locations");
            return;
        }
        
        Integer totalStockItems = (Integer) request.getAttribute("totalStockItems");
        Integer totalUnits = (Integer) request.getAttribute("totalUnits");
        Double totalValue = (Double) request.getAttribute("totalValue");
        List<Stock> stockList = (List<Stock>) request.getAttribute("stockList");
        Map<String, Object> stockSummary = (Map<String, Object>) request.getAttribute("stockSummary");
        List<Map<String, Object>> lowStockItems = (List<Map<String, Object>>) request.getAttribute("lowStockItems");
        List<Map<String, Object>> expiringItems = (List<Map<String, Object>>) request.getAttribute("expiringItems");
        
        DecimalFormat df = new DecimalFormat("#,##0.00");
        SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
        
        String typeClass = "";
        switch (location.getLocationType().toUpperCase()) {
            case "WAREHOUSE": typeClass = "type-warehouse"; break;
            case "STORE": typeClass = "type-store"; break;
            case "PHARMACY": typeClass = "type-pharmacy"; break;
            default: typeClass = "type-warehouse";
        }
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
                    <span><%= location.getLocationName() %></span>
                </div>
                
                <div class="header">
                    <div class="header-left">
                        <h1>📍 <%= location.getLocationName() %></h1>
                        <span class="location-type <%= typeClass %>">
                            <%= location.getLocationType().replace("_", " ") %>
                        </span>
                        <span class="status-badge <%= location.isActive() ? "status-active" : "status-inactive" %>">
                            <%= location.isActive() ? "Active" : "Inactive" %>
                        </span>
                    </div>
                    <div class="header-actions">
                        <a href="${pageContext.request.contextPath}/locations/stock-summary?id=<%= location.getLocationID() %>" 
                           class="btn btn-secondary">
                            📊 Stock Summary
                        </a>
                        <a href="${pageContext.request.contextPath}/locations/edit?id=<%= location.getLocationID() %>" 
                           class="btn btn-primary">
                            ✏️ Edit Location
                        </a>
                    </div>
                </div>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value"><%= totalStockItems != null ? totalStockItems : 0 %></div>
                        <div class="stat-label">Unique Items</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= totalUnits != null ? totalUnits : 0 %></div>
                        <div class="stat-label">Total Units</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">$<%= totalValue != null ? df.format(totalValue) : "0.00" %></div>
                        <div class="stat-label">Inventory Value</div>
                    </div>
                    <% if (stockSummary != null && stockSummary.get("success") != null && (Boolean) stockSummary.get("success")) { %>
                        <div class="stat-card">
                            <div class="stat-value"><%= stockSummary.get("totalBatches") %></div>
                            <div class="stat-label">Total Batches</div>
                        </div>
                    <% } %>
                </div>
                
                <div class="info-card">
                    <h2>Location Information</h2>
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
                            <div class="info-label">Address</div>
                            <div class="info-value"><%= location.getAddress() != null ? location.getAddress() : "Not specified" %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Contact Person</div>
                            <div class="info-value"><%= location.getContactPerson() != null ? location.getContactPerson() : "Not specified" %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Phone</div>
                            <div class="info-value"><%= location.getPhone() != null ? location.getPhone() : "Not specified" %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Created Date</div>
                            <div class="info-value"><%= location.getCreatedDate() != null ? sdf.format(location.getCreatedDate()) : "N/A" %></div>
                        </div>
                    </div>
                </div>
                
                <% if (lowStockItems != null && !lowStockItems.isEmpty()) { %>
                    <div class="info-card">
                        <div class="section-header">
                            <h3>⚠️ Low Stock Alerts</h3>
                        </div>
                        <div class="alert-box alert-warning">
                            <strong>Warning:</strong> <%= lowStockItems.size() %> item(s) are at or below reorder level at this location.
                        </div>
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Item Name</th>
                                        <th>Current Stock</th>
                                        <th>Reorder Level</th>
                                        <th>Deficit</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Map<String, Object> item : lowStockItems) { 
                                        int currentStock = (Integer) item.get("currentStock");
                                        int reorderLevel = (Integer) item.get("reorderLevel");
                                        int deficit = reorderLevel - currentStock;
                                    %>
                                    <tr>
                                        <td><strong><%= item.get("itemName") %></strong></td>
                                        <td><%= currentStock %> units</td>
                                        <td><%= reorderLevel %> units</td>
                                        <td style="color: var(--error);"><%= deficit %> units</td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                <% } %>
                
                <% if (expiringItems != null && !expiringItems.isEmpty()) { %>
                    <div class="info-card">
                        <div class="section-header">
                            <h3>📅 Expiring Soon (Next 30 Days)</h3>
                        </div>
                        <div class="alert-box alert-error">
                            <strong>Alert:</strong> <%= expiringItems.size() %> batch(es) will expire in the next 30 days at this location.
                        </div>
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Item Name</th>
                                        <th>Batch Number</th>
                                        <th>Expiration Date</th>
                                        <th>Quantity</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Map<String, Object> item : expiringItems) { %>
                                    <tr>
                                        <td><strong><%= item.get("itemName") %></strong></td>
                                        <td><%= item.get("batchNumber") %></td>
                                        <td style="color: var(--error);">
                                            <%= sdf.format((java.sql.Date) item.get("expirationDate")) %>
                                        </td>
                                        <td><%= item.get("quantity") %> units</td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                <% } %>
                
                <% if (stockList != null && !stockList.isEmpty()) { %>
                    <div class="info-card">
                        <div class="section-header">
                            <h3>📦 Current Stock at this Location</h3>
                        </div>
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Stock ID</th>
                                        <th>Item ID</th>
                                        <th>Batch ID</th>
                                        <th>Quantity</th>
                                        <th>Last Updated</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Stock stock : stockList) { %>
                                    <tr>
                                        <td>#<%= stock.getStockID() %></td>
                                        <td>Item #<%= stock.getItemID() %></td>
                                        <td>Batch #<%= stock.getBatchID() %></td>
                                        <td><strong><%= stock.getQuantity() %> units</strong></td>
                                        <td><%= stock.getLastUpdated() != null ? sdf.format(stock.getLastUpdated()) : "N/A" %></td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                <% } else { %>
                    <div class="info-card">
                        <div class="empty-state">
                            <h3>No Stock Available</h3>
                            <p>This location currently has no stock items.</p>
                        </div>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
</body>
</html>
