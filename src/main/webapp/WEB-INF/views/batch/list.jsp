<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> batchesData = (Map<String, Object>) request.getAttribute("batchesData");
    List<Map<String, Object>> batches = batchesData != null ? 
        (List<Map<String, Object>>) batchesData.get("batches") : new ArrayList<>();
    
    int currentPage = batchesData != null ? (Integer) batchesData.get("currentPage") : 1;
    int totalPages = batchesData != null ? (Integer) batchesData.get("totalPages") : 1;
    int totalBatches = batchesData != null ? (Integer) batchesData.get("totalBatches") : 0;
    
    // Get summary stats
    int expiredCount = batchesData != null ? (Integer) batchesData.getOrDefault("expiredCount", 0) : 0;
    int expiringSoonCount = batchesData != null ? (Integer) batchesData.getOrDefault("expiringSoonCount", 0) : 0;
    int lowStockCount = batchesData != null ? (Integer) batchesData.getOrDefault("lowStockCount", 0) : 0;
    
    String successMsg = request.getParameter("success");
    String errorMsg = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Batch Management - Stock Management System</title>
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
        
        .page-title h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .page-title p {
            color: var(--text-muted);
            font-size: 15px;
        }
        
        .header-actions {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }
        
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
        
        .btn-warning {
            background: linear-gradient(135deg, var(--warning) 0%, #fbbf24 100%);
            color: white;
        }
        
        .btn-warning:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(245, 158, 11, 0.15);
        }
        
        .btn-danger {
            background: linear-gradient(135deg, var(--error) 0%, #ef4444 100%);
            color: white;
        }
        
        .btn-danger:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(220, 38, 38, 0.15);
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        .alert {
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 12px;
            border: 1px solid transparent;
            animation: slideDown 0.3s ease;
        }
        
        .alert:before {
            content: '';
            display: block;
            width: 20px;
            height: 20px;
            background-size: contain;
            background-repeat: no-repeat;
            flex-shrink: 0;
        }
        
        .alert-success {
            background: rgba(5, 150, 105, 0.05);
            color: var(--success);
            border-color: rgba(5, 150, 105, 0.2);
        }
        
        .alert-success:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23059669"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.05);
            color: var(--error);
            border-color: rgba(220, 38, 38, 0.2);
        }
        
        .alert-error:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23DC2626"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>');
        }
        
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .stat-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 16px;
        }
        
        .stat-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(44, 95, 93, 0.1);
        }
        
        .stat-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .stat-trend {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .search-filter-bar {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .search-container {
            display: flex;
            gap: 16px;
            align-items: center;
            flex-wrap: wrap;
        }
        
        .search-box {
            flex: 1;
            min-width: 300px;
            position: relative;
        }
        
        .search-input {
            width: 100%;
            padding: 12px 16px 12px 44px;
            font-size: 15px;
            font-family: 'DM Sans', sans-serif;
            border: 2px solid var(--border);
            border-radius: 10px;
            background: var(--surface);
            color: var(--text);
            transition: all 0.3s ease;
            outline: none;
        }
        
        .search-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .search-icon {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
        }
        
        .filter-buttons {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }
        
        .filter-btn {
            padding: 10px 16px;
            background: var(--surface);
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--text);
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .filter-btn:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .filter-btn.active {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            border-color: var(--primary);
        }
        
        .table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
            margin-bottom: 24px;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .data-table th {
            text-align: left;
            padding: 20px;
            font-size: 13px;
            font-weight: 600;
            color: var(--text);
            background: rgba(44, 95, 93, 0.03);
            border-bottom: 2px solid var(--border);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .data-table td {
            padding: 20px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
        }
        
        .data-table tr:last-child td {
            border-bottom: none;
        }
        
        .data-table tr:hover {
            background: rgba(44, 95, 93, 0.01);
        }
        
        .status-badge {
            display: inline-flex;
            align-items: center;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            gap: 6px;
        }
        
        .status-badge:before {
            content: '';
            display: block;
            width: 8px;
            height: 8px;
            border-radius: 50%;
        }
        
        .status-expired {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .status-expired:before {
            background: var(--error);
        }
        
        .status-critical {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-critical:before {
            background: var(--warning);
        }
        
        .status-warning {
            background: rgba(234, 179, 8, 0.1);
            color: #EAB308;
        }
        
        .status-warning:before {
            background: #EAB308;
        }
        
        .status-good {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-good:before {
            background: var(--success);
        }
        
        .stock-indicator {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .stock-bar {
            flex: 1;
            height: 6px;
            background: var(--border);
            border-radius: 3px;
            overflow: hidden;
        }
        
        .stock-fill {
            height: 100%;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 3px;
        }
        
        .stock-low .stock-fill {
            background: linear-gradient(135deg, var(--warning) 0%, #fbbf24 100%);
        }
        
        .stock-critical .stock-fill {
            background: linear-gradient(135deg, var(--error) 0%, #ef4444 100%);
        }
        
        .action-buttons {
            display: flex;
            gap: 8px;
        }
        
        .action-btn {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: var(--surface);
            border: 1px solid var(--border);
            color: var(--text-muted);
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
        }
        
        .action-btn:hover {
            background: rgba(44, 95, 93, 0.06);
            color: var(--primary);
            border-color: var(--primary);
        }
        
        .empty-state {
            text-align: center;
            padding: 64px 32px;
        }
        
        .empty-state-icon {
            width: 80px;
            height: 80px;
            margin: 0 auto 24px;
            background: rgba(44, 95, 93, 0.05);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .empty-state h3 {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .empty-state p {
            color: var(--text-muted);
            margin-bottom: 24px;
        }
        
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            margin-top: 32px;
        }
        
        .pagination button {
            min-width: 40px;
            height: 40px;
            padding: 0 12px;
            border: 2px solid var(--border);
            background: var(--surface);
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--text);
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .pagination button:hover:not(:disabled) {
            border-color: var(--primary);
            color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .pagination button:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .pagination button.active {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            border-color: var(--primary);
        }
        
        .page-info {
            font-size: 14px;
            color: var(--text-muted);
            margin-left: 16px;
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .header-actions {
                width: 100%;
                justify-content: flex-start;
            }
            
            .search-container {
                flex-direction: column;
                align-items: stretch;
            }
            
            .search-box {
                min-width: 100%;
            }
            
            .table-container {
                overflow-x: auto;
            }
            
            .data-table {
                min-width: 1000px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Batch Management</h1>
                        <p>Manage product batches and track expiration dates</p>
                    </div>
                    <div class="header-actions">
                        <a href="${pageContext.request.contextPath}/batches/expiring" class="btn btn-warning">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </span>
                            <span>Expiring Soon</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/batches/analytics" class="btn btn-secondary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"/>
                                </svg>
                            </span>
                            <span>Analytics</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/batches/add" class="btn btn-primary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 4v16m8-8H4"/>
                                </svg>
                            </span>
                            <span>Add New Batch</span>
                        </a>
                    </div>
                </div>
                
                <% if ("created".equals(successMsg)) { %>
                    <div class="alert alert-success">
                        <span>Batch created successfully! Batch Number: <%= request.getParameter("batchNumber") %></span>
                    </div>
                <% } else if ("updated".equals(successMsg)) { %>
                    <div class="alert alert-success">
                        <span>Batch updated successfully!</span>
                    </div>
                <% } else if ("deleted".equals(successMsg)) { %>
                    <div class="alert alert-success">
                        <span>Batch deleted successfully!</span>
                    </div>
                <% } %>
                
                <% if (errorMsg != null) { %>
                    <div class="alert alert-error">
                        <span><%= errorMsg %></span>
                    </div>
                <% } %>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"/>
                                </svg>
                            </div>
                            <div>
                                <div class="stat-title">Total Batches</div>
                                <div class="stat-trend">Active inventory</div>
                            </div>
                        </div>
                        <div class="stat-value"><%= totalBatches %></div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon" style="background: rgba(245, 158, 11, 0.1);">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </div>
                            <div>
                                <div class="stat-title">Expiring Soon</div>
                                <div class="stat-trend">Within 30 days</div>
                            </div>
                        </div>
                        <div class="stat-value"><%= expiringSoonCount %></div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon" style="background: rgba(220, 38, 38, 0.1);">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M10 14l2-2m0 0l2-2m-2 2l-2-2m2 2l2 2m7-2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </div>
                            <div>
                                <div class="stat-title">Expired</div>
                                <div class="stat-trend">Requires attention</div>
                            </div>
                        </div>
                        <div class="stat-value"><%= expiredCount %></div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon" style="background: rgba(59, 130, 246, 0.1);">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </div>
                            <div>
                                <div class="stat-title">Low Stock</div>
                                <div class="stat-trend">Below threshold</div>
                            </div>
                        </div>
                        <div class="stat-value"><%= lowStockCount %></div>
                    </div>
                </div>
                
                <div class="search-filter-bar">
                    <div class="search-container">
                        <div class="search-box">
                            <span class="search-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                                </svg>
                            </span>
                            <input type="text" 
                                   id="searchInput" 
                                   class="search-input" 
                                   placeholder="Search by batch number, item name..." 
                                   onkeyup="searchBatches()">
                        </div>
                        
                        <div class="filter-buttons">
                            <button class="filter-btn active" onclick="filterBatches('all')">All</button>
                            <button class="filter-btn" onclick="filterBatches('expiring')">Expiring Soon</button>
                            <button class="filter-btn" onclick="filterBatches('expired')">Expired</button>
                            <button class="filter-btn" onclick="filterBatches('low-stock')">Low Stock</button>
                        </div>
                    </div>
                </div>
                
                <% if (batches.isEmpty()) { %>
                    <div class="table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                                </svg>
                            </div>
                            <h3>No Batches Found</h3>
                            <p>Start by adding your first batch to the system.</p>
                            <a href="${pageContext.request.contextPath}/batches/add" class="btn btn-primary" style="margin-top: 16px;">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 4v16m8-8H4"/>
                                    </svg>
                                </span>
                                <span>Add First Batch</span>
                            </a>
                        </div>
                    </div>
                <% } else { %>
                    <div class="table-container">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Batch Details</th>
                                    <th>Item Information</th>
                                    <th>Dates</th>
                                    <th>Stock Status</th>
                                    <th>Expiration Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody id="batchTableBody">
                                <% 
                                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                                for (Map<String, Object> batchInfo : batches) {
                                    Batch batch = (Batch) batchInfo.get("batch");
                                    Item item = (Item) batchInfo.get("item");
                                    int currentStock = (Integer) batchInfo.get("currentStock");
                                    boolean isExpired = (Boolean) batchInfo.get("isExpired");
                                    int daysUntilExpiration = (Integer) batchInfo.get("daysUntilExpiration");
                                    int stockPercentage = currentStock;
                                    
                                    String statusClass = "";
                                    String statusText = "";
                                    if (isExpired) {
                                        statusClass = "status-expired";
                                        statusText = "Expired";
                                    } else if (daysUntilExpiration <= 7) {
                                        statusClass = "status-critical";
                                        statusText = "Critical";
                                    } else if (daysUntilExpiration <= 30) {
                                        statusClass = "status-warning";
                                        statusText = "Warning";
                                    } else {
                                        statusClass = "status-good";
                                        statusText = "Good";
                                    }
                                    
                                    String stockClass = "";
                                    if (stockPercentage <= 10) {
                                        stockClass = "stock-critical";
                                    } else if (stockPercentage <= 30) {
                                        stockClass = "stock-low";
                                    }
                                %>
                                <tr data-batch-number="<%= batch.getBatchNumber() %>" 
                                    data-expiry-days="<%= daysUntilExpiration %>" 
                                    data-stock-percentage="<%= stockPercentage %>">
                                    <td>
                                        <div style="font-weight: 600; color: var(--text);"><%= batch.getBatchNumber() %></div>
                                        <div style="font-size: 12px; color: var(--text-muted); margin-top: 4px;">
                                            ID: <%= batch.getBatchID() %>
                                        </div>
                                    </td>
                                    <td>
                                        <div style="font-weight: 500;"><%= item != null ? item.getItemName() : "N/A" %></div>
                                        <div style="font-size: 12px; color: var(--text-muted); margin-top: 4px;">
                                            <%= item != null ? item.getUnit() : "" %>
                                          
                                        </div>
                                    </td>
                                    <td>
                                        <div>
                                            <div style="font-size: 13px; color: var(--text-muted);">Manufactured</div>
                                            <div style="font-weight: 500;"><%= dateFormat.format(batch.getManufacturingDate()) %></div>
                                        </div>
                                        <div style="margin-top: 8px;">
                                            <div style="font-size: 13px; color: var(--text-muted);">Expires</div>
                                            <div style="font-weight: 500; color: <%= isExpired ? "var(--error)" : "var(--text)" %>;">
                                                <%= dateFormat.format(batch.getExpirationDate()) %>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div style="margin-bottom: 8px;">
                                            <div style="font-size: 13px; color: var(--text-muted);">Current Stock</div>
                                            <div style="font-weight: 600; font-size: 16px;"><%= currentStock %> units</div>
                                        </div>
                                        <div class="stock-indicator <%= stockClass %>">
                                            <div class="stock-bar">
                                                <div class="stock-fill" style="width: <%= stockPercentage %>%"></div>
                                            </div>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                <%= stockPercentage %>%
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="status-badge <%= statusClass %>">
                                            <span><%= statusText %></span>
                                            <span style="font-weight: 400;"><%= daysUntilExpiration %> days</span>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>" 
                                               class="action-btn" title="View Details">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/>
                                                    <path d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>
                                                </svg>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>" 
                                               class="action-btn" title="Edit">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                                </svg>
                                            </a>
                                            <button onclick="deleteBatch(<%= batch.getBatchID() %>, '<%= batch.getBatchNumber() %>')" 
                                                    class="action-btn" title="Delete">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                                                </svg>
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    
                    <% if (totalPages > 1) { %>
                        <div class="pagination">
                            <button onclick="goToPage(<%= currentPage - 1 %>)" 
                                    <%= currentPage <= 1 ? "disabled" : "" %>>
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M15 19l-7-7 7-7"/>
                                </svg>
                            </button>
                            
                            <% for (int i = 1; i <= totalPages; i++) { %>
                                <button onclick="goToPage(<%= i %>)" 
                                        class="<%= i == currentPage ? "active" : "" %>">
                                    <%= i %>
                                </button>
                            <% } %>
                            
                            <button onclick="goToPage(<%= currentPage + 1 %>)" 
                                    <%= currentPage >= totalPages ? "disabled" : "" %>>
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M9 5l7 7-7 7"/>
                                </svg>
                            </button>
                            
                            <div class="page-info">
                                Page <%= currentPage %> of <%= totalPages %> • <%= totalBatches %> batches
                            </div>
                        </div>
                    <% } %>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        function searchBatches() {
            const searchTerm = document.getElementById('searchInput').value.trim().toLowerCase();
            const rows = document.querySelectorAll('#batchTableBody tr');
            
            rows.forEach(row => {
                const batchNumber = row.getAttribute('data-batch-number').toLowerCase();
                if (searchTerm === '' || batchNumber.includes(searchTerm)) {
                    row.style.display = '';
                } else {
                    row.style.display = 'none';
                }
            });
        }
        
        function filterBatches(filterType) {
            // Update active filter button
            document.querySelectorAll('.filter-btn').forEach(btn => {
                btn.classList.remove('active');
            });
            event.target.classList.add('active');
            
            const rows = document.querySelectorAll('#batchTableBody tr');
            
            rows.forEach(row => {
                const expiryDays = parseInt(row.getAttribute('data-expiry-days'));
                const stockPercentage = parseInt(row.getAttribute('data-stock-percentage'));
                let showRow = false;
                
                switch(filterType) {
                    case 'all':
                        showRow = true;
                        break;
                    case 'expiring':
                        showRow = expiryDays <= 30 && expiryDays > 0;
                        break;
                    case 'expired':
                        showRow = expiryDays < 0;
                        break;
                    case 'low-stock':
                        showRow = stockPercentage <= 30;
                        break;
                }
                
                row.style.display = showRow ? '' : 'none';
            });
        }
        
        function goToPage(page) {
            window.location.href = '${pageContext.request.contextPath}/batches?page=' + page;
        }
        
        function deleteBatch(batchID, batchNumber) {
            if (confirm(`Are you sure you want to delete batch "${batchNumber}"?\n\n⚠️ This action cannot be undone.`)) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/batches';
                
                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'delete';
                
                const idInput = document.createElement('input');
                idInput.type = 'hidden';
                idInput.name = 'id';
                idInput.value = batchID;
                
                form.appendChild(actionInput);
                form.appendChild(idInput);
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        // Add keyboard shortcut for search
        document.addEventListener('keydown', function(e) {
            if ((e.ctrlKey || e.metaKey) && e.key === 'k') {
                e.preventDefault();
                document.getElementById('searchInput').focus();
            }
        });
        
        // Show search shortcut hint
        document.getElementById('searchInput').addEventListener('focus', function() {
            this.setAttribute('placeholder', 'Search (Ctrl+K)');
        });
        
        document.getElementById('searchInput').addEventListener('blur', function() {
            this.setAttribute('placeholder', 'Search by batch number, item name...');
        });
    </script>
</body>
</html>