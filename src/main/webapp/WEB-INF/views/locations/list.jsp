<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Location, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Locations Management - Stock Management System</title>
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
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 16px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04);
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
        
        .stat-icon.location {
            background: rgba(44, 95, 93, 0.1);
        }
        
        .stat-icon.item {
            background: rgba(212, 165, 116, 0.1);
        }
        
        .stat-icon.unit {
            background: rgba(232, 149, 111, 0.1);
        }
        
        .stat-icon.value {
            background: rgba(5, 150, 105, 0.1);
        }
        
        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--text);
            font-family: 'Crimson Pro', serif;
            margin-bottom: 4px;
        }
        
        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .search-filter-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 24px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04);
        }
        
        .search-form {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
        }
        
        .search-input {
            flex: 1;
            padding: 12px 16px;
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
        
        .filter-row {
            display: flex;
            gap: 16px;
            align-items: center;
        }
        
        .filter-group {
            display: flex;
            gap: 8px;
            align-items: center;
        }
        
        .filter-label {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .filter-select {
            padding: 10px 16px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            border: 2px solid var(--border);
            border-radius: 8px;
            background: var(--surface);
            color: var(--text);
            cursor: pointer;
            min-width: 180px;
        }
        
        .filter-select:focus {
            border-color: var(--primary);
            outline: none;
        }
        
        .table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        .data-table thead {
            background: rgba(44, 95, 93, 0.03);
        }
        
        .data-table th {
            padding: 20px;
            text-align: left;
            font-size: 13px;
            font-weight: 600;
            color: var(--text);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--border);
        }
        
        .data-table td {
            padding: 20px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }
        
        .data-table tbody tr {
            transition: all 0.2s ease;
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .type-badge {
            display: inline-flex;
            align-items: center;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .type-warehouse { background: rgba(44, 95, 93, 0.1); color: var(--primary); }
        .type-store { background: rgba(212, 165, 116, 0.1); color: var(--secondary); }
        .type-pharmacy { background: rgba(232, 149, 111, 0.1); color: var(--accent); }
        .type-distribution { background: rgba(59, 130, 246, 0.1); color: #3B82F6; }
        .type-cold { background: rgba(6, 182, 212, 0.1); color: #0891B2; }
        .type-retail { background: rgba(245, 158, 11, 0.1); color: var(--warning); }
        
        .status-badge {
            display: inline-flex;
            align-items: center;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .status-active { background: rgba(5, 150, 105, 0.1); color: var(--success); }
        .status-inactive { background: rgba(107, 114, 128, 0.1); color: var(--text-muted); }
        
        .actions {
            display: flex;
            gap: 8px;
        }
        
        .btn-sm {
            padding: 8px 16px;
            font-size: 13px;
            font-weight: 500;
        }
        
        .btn-view {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
            border: 1px solid rgba(44, 95, 93, 0.2);
        }
        
        .btn-view:hover {
            background: rgba(44, 95, 93, 0.15);
        }
        
        .btn-edit {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
            border: 1px solid rgba(245, 158, 11, 0.2);
        }
        
        .btn-edit:hover {
            background: rgba(245, 158, 11, 0.15);
        }
        
        .btn-deactivate {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }
        
        .btn-deactivate:hover {
            background: rgba(220, 38, 38, 0.15);
        }
        
        .btn-activate {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
            border: 1px solid rgba(5, 150, 105, 0.2);
        }
        
        .btn-activate:hover {
            background: rgba(5, 150, 105, 0.15);
        }
        
        .empty-state {
            padding: 60px 40px;
            text-align: center;
        }
        
        .empty-state-icon {
            width: 80px;
            height: 80px;
            background: rgba(44, 95, 93, 0.05);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 24px;
        }
        
        .empty-state h3 {
            font-family: 'Crimson Pro', serif;
            font-size: 24px;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .empty-state p {
            color: var(--text-muted);
            margin-bottom: 24px;
            max-width: 400px;
            margin-left: auto;
            margin-right: auto;
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .header-actions {
                width: 100%;
            }
            
            .btn {
                flex: 1;
                justify-content: center;
            }
            
            .search-form {
                flex-direction: column;
            }
            
            .filter-row {
                flex-direction: column;
                align-items: stretch;
            }
            
            .filter-group {
                flex-direction: column;
                align-items: stretch;
            }
            
            .filter-select {
                min-width: unset;
            }
            
            .data-table {
                display: block;
                overflow-x: auto;
            }
            
            .actions {
                flex-wrap: wrap;
            }
            
            .btn-sm {
                flex: 1;
                min-width: 80px;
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
                        <h1>Locations Management</h1>
                        <p>Manage and monitor all storage locations and their inventory</p>
                    </div>
                    <div class="header-actions">
                        <a href="${pageContext.request.contextPath}/locations/compare" class="btn btn-secondary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M16 8a6 6 0 016 6v7h-4v-7a2 2 0 00-2-2 2 2 0 00-2 2v7h-4v-7a6 6 0 016-6zM2 9h4v12H2z"/>
                                    <circle cx="4" cy="4" r="2"/>
                                </svg>
                            </span>
                            <span>Compare</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/locations/add" class="btn btn-primary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 5v14m-7-7h14"/>
                                </svg>
                            </span>
                            <span>Add Location</span>
                        </a>
                    </div>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        <span><%= request.getParameter("success") %></span>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        <span><%= request.getParameter("error") %></span>
                    </div>
                <% } %>
                
                <%
                    List<Location> locations = (List<Location>) request.getAttribute("locations");
                    List<Map<String, Object>> comparison = (List<Map<String, Object>>) request.getAttribute("comparison");
                    String searchTerm = (String) request.getAttribute("searchTerm");
                    
                    // Calculate statistics
                    int totalLocations = locations != null ? locations.size() : 0;
                    int activeLocations = 0;
                    int totalItems = 0;
                    int totalUnits = 0;
                    double totalValue = 0;
                    
                    if (comparison != null) {
                        for (Map<String, Object> loc : comparison) {
                            activeLocations++;
                            totalItems += (Integer) loc.get("uniqueItems");
                            totalUnits += (Integer) loc.get("totalUnits");
                            totalValue += (Double) loc.get("totalValue");
                        }
                    }
                    
                    DecimalFormat df = new DecimalFormat("#,##0.00");
                %>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon location">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z"/>
                                <circle cx="12" cy="10" r="3"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= totalLocations %></div>
                        <div class="stat-label">Total Locations</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-icon item">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20 14.66V20a2 2 0 01-2 2H6a2 2 0 01-2-2v-5.34M18 2L22 6 12 16 8 12l4-4 6 6z"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= activeLocations %></div>
                        <div class="stat-label">Active Locations</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-icon unit">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M3 3h18v18H3zM3 9h18M9 21V9"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= totalItems %></div>
                        <div class="stat-label">Unique Items</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-icon value">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <circle cx="12" cy="12" r="10"/>
                                <path d="M16 8h-6a2 2 0 00-2 2v4a2 2 0 002 2h6"/>
                            </svg>
                        </div>
                        <div class="stat-value">$<%= df.format(totalValue) %></div>
                        <div class="stat-label">Total Inventory Value</div>
                    </div>
                </div>
                
                <div class="search-filter-container">
                    <form action="${pageContext.request.contextPath}/locations/search" method="get" class="search-form">
                        <input 
                            type="text" 
                            name="q" 
                            class="search-input" 
                            placeholder="Search locations by name, address, or contact..."
                            value="<%= searchTerm != null ? searchTerm : "" %>"
                        >
                        <button type="submit" class="btn btn-primary">Search</button>
                        <% if (searchTerm != null) { %>
                            <a href="${pageContext.request.contextPath}/locations" class="btn btn-secondary">Clear</a>
                        <% } %>
                    </form>
                    
                    <div class="filter-row">
                        <div class="filter-group">
                            <span class="filter-label">Type:</span>
                            <select class="filter-select" id="typeFilter">
                                <option value="">All Types</option>
                                <option value="WAREHOUSE">Warehouse</option>
                                <option value="STORE">Store</option>
                                <option value="PHARMACY">Pharmacy</option>
                                <option value="DISTRIBUTION_CENTER">Distribution Center</option>
                                <option value="COLD_STORAGE">Cold Storage</option>
                                <option value="RETAIL_OUTLET">Retail Outlet</option>
                            </select>
                        </div>
                        
                        <div class="filter-group">
                            <span class="filter-label">Status:</span>
                            <select class="filter-select" id="statusFilter">
                                <option value="">All Status</option>
                                <option value="active">Active</option>
                                <option value="inactive">Inactive</option>
                            </select>
                        </div>
                    </div>
                </div>
                
                <% if (locations != null && !locations.isEmpty()) { %>
                    <div class="table-container">
                        <table class="data-table" id="locationsTable">
                            <thead>
                                <tr>
                                    <th>Location Name</th>
                                    <th>Type</th>
                                    <th>Address</th>
                                    <th>Contact Person</th>
                                    <th>Phone</th>
                                    <th>Status</th>
                                    <th>Stock Items</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Location location : locations) { 
                                    String typeClass = "type-" + location.getLocationType().toLowerCase().replace("_", "-");
                                    int stockItems = 0;
                                    if (comparison != null) {
                                        for (Map<String, Object> loc : comparison) {
                                            if ((Integer) loc.get("locationID") == location.getLocationID()) {
                                                stockItems = (Integer) loc.get("uniqueItems");
                                                break;
                                            }
                                        }
                                    }
                                %>
                                <tr data-type="<%= location.getLocationType() %>" 
                                    data-status="<%= location.isActive() ? "active" : "inactive" %>">
                                    <td>
                                        <strong><%= location.getLocationName() %></strong>
                                        <% if (location.getLocationType() != null && !location.getLocationType().isEmpty()) { %>
                                            <div style="font-size: 13px; color: var(--text-muted); margin-top: 4px;">
                                                <%= location.getLocationType() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <span class="type-badge <%= typeClass %>">
                                            <%= location.getLocationType().replace("_", " ") %>
                                        </span>
                                    </td>
                                    <td>
                                        <%= location.getAddress() != null ? location.getAddress() : "-" %>
                                        <% if (location.getContactPerson() != null && !location.getContactPerson().isEmpty()) { %>
                                            <div style="font-size: 13px; color: var(--text-muted); margin-top: 2px;">
                                                <%= location.getContactPerson() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td><%= location.getContactPerson() != null ? location.getContactPerson() : "-" %></td>
                                    <td><%= location.getPhone() != null ? location.getPhone() : "-" %></td>
                                    <td>
                                        <span class="status-badge <%= location.isActive() ? "status-active" : "status-inactive" %>">
                                            <%= location.isActive() ? "Active" : "Inactive" %>
                                        </span>
                                    </td>
                                    <td>
                                        <strong><%= stockItems %></strong> items
                                    </td>
                                    <td>
                                        <div class="actions">
                                            <a href="${pageContext.request.contextPath}/locations/view?id=<%= location.getLocationID() %>" 
                                               class="btn btn-view btn-sm" title="View Details">
                                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                                    <circle cx="12" cy="12" r="3"/>
                                                </svg>
                                                View
                                            </a>
                                            
                                            <% if (location.isActive()) { %>
                                                <a href="${pageContext.request.contextPath}/locations/edit?id=<%= location.getLocationID() %>" 
                                                   class="btn btn-edit btn-sm" title="Edit Location">
                                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                        <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                                        <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                                                    </svg>
                                                    Edit
                                                </a>
                                                
                                                <form action="${pageContext.request.contextPath}/locations" method="post" style="display: inline;"
                                                      onsubmit="return confirmDeactivate()">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="locationID" value="<%= location.getLocationID() %>">
                                                    <button type="submit" class="btn btn-deactivate btn-sm" title="Deactivate Location">
                                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                            <path d="M19 21H5a2 2 0 01-2-2V5a2 2 0 012-2h11l5 5v11a2 2 0 01-2 2z"/>
                                                            <path d="M17 21v-2a4 4 0 00-4-4H9a4 4 0 00-4 4v2"/>
                                                        </svg>
                                                        Deactivate
                                                    </button>
                                                </form>
                                            <% } else { %>
                                                <form action="${pageContext.request.contextPath}/locations" method="post" style="display: inline;">
                                                    <input type="hidden" name="action" value="reactivate">
                                                    <input type="hidden" name="locationID" value="<%= location.getLocationID() %>">
                                                    <button type="submit" class="btn btn-activate btn-sm" title="Activate Location">
                                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                            <path d="M19 21H5a2 2 0 01-2-2V5a2 2 0 012-2h11l5 5v11a2 2 0 01-2 2z"/>
                                                            <path d="M9 11l3 3 7-7"/>
                                                        </svg>
                                                        Activate
                                                    </button>
                                                </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } else { %>
                    <div class="table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z"/>
                                    <circle cx="12" cy="10" r="3"/>
                                </svg>
                            </div>
                            <h3>No Locations Found</h3>
                            <p>Get started by adding your first storage location. Locations help organize inventory across different physical spaces.</p>
                            <a href="${pageContext.request.contextPath}/locations/add" class="btn btn-primary">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 5v14m-7-7h14"/>
                                </svg>
                                Add First Location
                            </a>
                        </div>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Real-time table filtering
        const typeFilter = document.getElementById('typeFilter');
        const statusFilter = document.getElementById('statusFilter');
        const locationsTable = document.getElementById('locationsTable');
        
        function filterTable() {
            if (!locationsTable) return;
            
            const typeValue = typeFilter.value;
            const statusValue = statusFilter.value;
            const rows = locationsTable.querySelectorAll('tbody tr');
            
            rows.forEach(row => {
                const type = row.getAttribute('data-type');
                const status = row.getAttribute('data-status');
                
                const typeMatch = !typeValue || type === typeValue;
                const statusMatch = !statusValue || status === statusValue;
                
                row.style.display = typeMatch && statusMatch ? '' : 'none';
            });
        }
        
        typeFilter.addEventListener('change', filterTable);
        statusFilter.addEventListener('change', filterTable);
        
        // Confirmation for deactivation
        function confirmDeactivate() {
            return confirm('Are you sure you want to deactivate this location?\n\nDeactivating will make the location unavailable for new stock movements.');
        }
        
        // Initialize filters with URL parameters
        document.addEventListener('DOMContentLoaded', function() {
            const urlParams = new URLSearchParams(window.location.search);
            const typeParam = urlParams.get('type');
            const statusParam = urlParams.get('status');
            
            if (typeParam && typeFilter) {
                typeFilter.value = typeParam.toUpperCase();
            }
            
            if (statusParam && statusFilter) {
                statusFilter.value = statusParam;
            }
            
            filterTable();
        });
    </script>
</body>
</html>