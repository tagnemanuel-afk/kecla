<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Location Details - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1400px;
            margin: 0 auto;
        }
        
        .page-header {
            margin-bottom: 32px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }
        
        .page-title {
            margin-bottom: 16px;
        }
        
        .page-title h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .location-meta {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 8px;
        }
        
        .location-status {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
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
        
        .status-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
        }
        
        .status-active .status-dot {
            background: var(--success);
        }
        
        .status-inactive .status-dot {
            background: var(--text-muted);
        }
        
        .location-type {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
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
        
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
            font-size: 14px;
            padding: 8px 16px;
            border-radius: 8px;
            transition: all 0.3s ease;
        }
        
        .back-link:hover {
            background: rgba(44, 95, 93, 0.06);
        }
        
        .action-buttons {
            display: flex;
            gap: 12px;
        }
        
        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            transition: all 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08);
        }
        
        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 16px;
        }
        
        .stat-icon.blue {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .stat-icon.green {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .stat-icon.orange {
            background: rgba(212, 165, 116, 0.1);
            color: var(--secondary);
        }
        
        .stat-icon.red {
            background: rgba(232, 149, 111, 0.1);
            color: var(--accent);
        }
        
        .stat-value {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
            font-weight: 500;
        }
        
        /* Information Cards */
        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 32px;
            margin-bottom: 32px;
        }
        
        @media (max-width: 1024px) {
            .info-grid {
                grid-template-columns: 1fr;
            }
        }
        
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .card-header {
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        .card-header h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .info-row {
            display: grid;
            grid-template-columns: 1fr 2fr;
            gap: 16px;
            padding: 16px 0;
            border-bottom: 1px solid var(--border);
        }
        
        .info-row:last-child {
            border-bottom: none;
        }
        
        .info-label {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-muted);
        }
        
        .info-value {
            font-size: 15px;
            color: var(--text);
            font-weight: 500;
        }
        
        /* Alert Sections */
        .alert-section {
            margin-bottom: 32px;
        }
        
        .alert-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
        }
        
        .alert-header {
            padding: 20px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: rgba(245, 158, 11, 0.05);
            border-bottom: 1px solid rgba(245, 158, 11, 0.2);
        }
        
        .alert-header.error {
            background: rgba(220, 38, 38, 0.05);
            border-bottom: 1px solid rgba(220, 38, 38, 0.2);
        }
        
        .alert-title {
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 600;
            color: var(--warning);
        }
        
        .alert-title.error {
            color: var(--error);
        }
        
        .alert-count {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 24px;
            height: 24px;
            padding: 0 8px;
            background: var(--warning);
            color: white;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .alert-count.error {
            background: var(--error);
        }
        
        /* Table Styles */
        .table-container {
            overflow-x: auto;
        }
        
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        .data-table th {
            text-align: left;
            padding: 16px;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            background: rgba(44, 95, 93, 0.03);
            border-bottom: 2px solid var(--border);
            white-space: nowrap;
        }
        
        .data-table td {
            padding: 16px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .empty-state {
            padding: 48px 32px;
            text-align: center;
            color: var(--text-muted);
        }
        
        .empty-state h3 {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 8px;
        }
        
        /* Button Styles */
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 24px;
            font-size: 15px;
            font-weight: 600;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.3s ease;
            font-family: 'DM Sans', sans-serif;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(44, 95, 93, 0.15);
        }
        
        .btn-secondary {
            background: var(--surface);
            color: var(--text);
            border: 2px solid var(--border);
        }
        
        .btn-secondary:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        /* Responsive */
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .action-buttons {
                width: 100%;
                justify-content: space-between;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .card {
                padding: 24px;
            }
            
            .info-row {
                grid-template-columns: 1fr;
                gap: 8px;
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
            
            <div class="content-container">
                <div class="page-header">
                    <div>
                        <a href="${pageContext.request.contextPath}/locations" class="back-link">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M19 12H5M12 19l-7-7 7-7"/>
                            </svg>
                            Back to Locations
                        </a>
                        
                        <div class="page-title">
                            <h1><%= location.getLocationName() %></h1>
                            <div class="location-meta">
                                <span class="location-status <%= location.isActive() ? "status-active" : "status-inactive" %>">
                                    <span class="status-dot"></span>
                                    <%= location.isActive() ? "Active" : "Inactive" %>
                                </span>
                                <span class="location-type <%= typeClass %>">
                                    <%= location.getLocationType().replace("_", " ") %>
                                </span>
                            </div>
                        </div>
                    </div>
                    
                    <div class="action-buttons">
                        <a href="${pageContext.request.contextPath}/locations/stock-summary?id=<%= location.getLocationID() %>" 
                           class="btn btn-secondary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"/>
                                </svg>
                            </span>
                            <span>Stock Summary</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/locations/edit?id=<%= location.getLocationID() %>" 
                           class="btn btn-primary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                </svg>
                            </span>
                            <span>Edit Location</span>
                        </a>
                    </div>
                </div>
                
                <!-- Stats Grid -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon blue">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= totalStockItems != null ? totalStockItems : 0 %></div>
                        <div class="stat-label">Unique Items in Stock</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-icon green">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= totalUnits != null ? totalUnits : 0 %></div>
                        <div class="stat-label">Total Units Available</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-icon orange">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="stat-value">$<%= totalValue != null ? df.format(totalValue) : "0.00" %></div>
                        <div class="stat-label">Total Inventory Value</div>
                    </div>
                    
                    <% if (stockSummary != null && stockSummary.get("success") != null && (Boolean) stockSummary.get("success")) { %>
                        <div class="stat-card">
                            <div class="stat-icon red">
                                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"/>
                                </svg>
                            </div>
                            <div class="stat-value"><%= stockSummary.get("totalBatches") %></div>
                            <div class="stat-label">Total Batches Stored</div>
                        </div>
                    <% } %>
                </div>
                
                <!-- Information Grid -->
                <div class="info-grid">
                    <!-- Location Details Card -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Location Information</h2>
                        </div>
                        
                        <div class="info-row">
                            <div class="info-label">Location Name</div>
                            <div class="info-value"><%= location.getLocationName() %></div>
                        </div>
                        
                        <div class="info-row">
                            <div class="info-label">Location Type</div>
                            <div class="info-value"><%= location.getLocationType().replace("_", " ") %></div>
                        </div>
                        
                        <div class="info-row">
                            <div class="info-label">Address</div>
                            <div class="info-value"><%= location.getAddress() != null ? location.getAddress() : "Not specified" %></div>
                        </div>
                        
                        <div class="info-row">
                            <div class="info-label">Contact Person</div>
                            <div class="info-value"><%= location.getContactPerson() != null ? location.getContactPerson() : "Not specified" %></div>
                        </div>
                        
                        <div class="info-row">
                            <div class="info-label">Phone Number</div>
                            <div class="info-value"><%= location.getPhone() != null ? location.getPhone() : "Not specified" %></div>
                        </div>
                        
                        <div class="info-row">
                            <div class="info-label">Created Date</div>
                            <div class="info-value"><%= location.getCreatedDate() != null ? sdf.format(location.getCreatedDate()) : "N/A" %></div>
                        </div>
                        
                        <% if (location.getLocationType() != null && !location.getLocationType().isEmpty()) { %>
                            <div class="info-row">
                                <div class="info-label">Description</div>
                                <div class="info-value"><%= location.getLocationType() %></div>
                            </div>
                        <% } %>
                    </div>
                    
                    <!-- Stock Summary Card -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Stock Overview</h2>
                        </div>
                        
                        <% if (stockList != null && !stockList.isEmpty()) { %>
                            <div class="table-container">
                                <table class="data-table">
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
                                        <% 
                                            int maxRows = Math.min(stockList.size(), 5);
                                            for (int i = 0; i < maxRows; i++) { 
                                                Stock stock = stockList.get(i);
                                        %>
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
                            
                            <% if (stockList.size() > 5) { %>
                                <div style="text-align: center; padding: 16px; border-top: 1px solid var(--border);">
                                    <a href="${pageContext.request.contextPath}/locations/stock-summary?id=<%= location.getLocationID() %>" 
                                       class="btn btn-secondary" style="padding: 8px 16px; font-size: 14px;">
                                        View All <%= stockList.size() %> Stock Items
                                    </a>
                                </div>
                            <% } %>
                        <% } else { %>
                            <div class="empty-state">
                                <h3>No Stock Available</h3>
                                <p>This location currently has no stock items.</p>
                            </div>
                        <% } %>
                    </div>
                </div>
                
                <!-- Low Stock Alerts -->
                <% if (lowStockItems != null && !lowStockItems.isEmpty()) { %>
                    <div class="alert-section">
                        <div class="alert-card">
                            <div class="alert-header">
                                <div class="alert-title">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L4.732 16.5c-.77.833.192 2.5 1.732 2.5z"/>
                                    </svg>
                                    <span>Low Stock Alerts</span>
                                    <span class="alert-count"><%= lowStockItems.size() %></span>
                                </div>
                                <span style="font-size: 14px; color: var(--text-muted);">
                                    <%= lowStockItems.size() %> item(s) at or below reorder level
                                </span>
                            </div>
                            
                            <div class="table-container">
                                <table class="data-table">
                                    <thead>
                                        <tr>
                                            <th>Item Name</th>
                                            <th>Current Stock</th>
                                            <th>Reorder Level</th>
                                            <th>Deficit</th>
                                            <th>Action</th>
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
                                            <td style="color: var(--error); font-weight: 600;">
                                                <%= deficit %> units
                                            </td>
                                            <td>
                                                <a href="${pageContext.request.contextPath}/stock/entries/add?itemID=<%= item.get("itemID") %>&locationID=<%= location.getLocationID() %>" 
                                                   class="btn btn-secondary" style="padding: 6px 12px; font-size: 13px;">
                                                    Add Stock
                                                </a>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                <% } %>
                
                <!-- Expiring Items Alerts -->
                <% if (expiringItems != null && !expiringItems.isEmpty()) { %>
                    <div class="alert-section">
                        <div class="alert-card">
                            <div class="alert-header error">
                                <div class="alert-title error">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                    </svg>
                                    <span>Items Expiring Soon (Next 30 Days)</span>
                                    <span class="alert-count error"><%= expiringItems.size() %></span>
                                </div>
                                <span style="font-size: 14px; color: var(--error);">
                                    <%= expiringItems.size() %> batch(es) expiring soon
                                </span>
                            </div>
                            
                            <div class="table-container">
                                <table class="data-table">
                                    <thead>
                                        <tr>
                                            <th>Item Name</th>
                                            <th>Batch Number</th>
                                            <th>Expiration Date</th>
                                            <th>Days Left</th>
                                            <th>Quantity</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% 
                                            Calendar today = Calendar.getInstance();
                                            for (Map<String, Object> item : expiringItems) { 
                                                java.sql.Date expDate = (java.sql.Date) item.get("expirationDate");
                                                Calendar expCalendar = Calendar.getInstance();
                                                expCalendar.setTime(expDate);
                                                
                                                long diff = expCalendar.getTimeInMillis() - today.getTimeInMillis();
                                                int daysLeft = (int) (diff / (1000 * 60 * 60 * 24));
                                        %>
                                        <tr>
                                            <td><strong><%= item.get("itemName") %></strong></td>
                                            <td><%= item.get("batchNumber") %></td>
                                            <td style="color: var(--error); font-weight: 600;">
                                                <%= sdf.format(expDate) %>
                                            </td>
                                            <td>
                                                <% if (daysLeft <= 7) { %>
                                                    <span style="color: var(--error); font-weight: 600;">
                                                        <%= daysLeft %> days
                                                    </span>
                                                <% } else if (daysLeft <= 15) { %>
                                                    <span style="color: var(--warning); font-weight: 600;">
                                                        <%= daysLeft %> days
                                                    </span>
                                                <% } else { %>
                                                    <span><%= daysLeft %> days</span>
                                                <% } %>
                                            </td>
                                            <td><%= item.get("quantity") %> units</td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
</body>
</html>