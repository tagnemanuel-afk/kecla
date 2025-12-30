<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Location, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Locations Management - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2C5F5D;
            --primary-light: #3A7B78;
            --primary-dark: #1F4543;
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
        
        .topbar {
            background: var(--surface);
            padding: 1.5rem 2rem;
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
            z-index: 100;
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
        
        .header h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            color: var(--primary);
            font-weight: 700;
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
            box-shadow: 0 6px 16px rgba(44, 95, 93, 0.3);
        }
        
        .btn-secondary {
            background: var(--secondary);
            color: white;
        }
        
        .btn-secondary:hover {
            background: #C69563;
            transform: translateY(-2px);
        }
        
        .alert {
            padding: 1rem 1.5rem;
            border-radius: 12px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 1rem;
            animation: slideDown 0.3s ease;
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
        
        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
            border-left: 4px solid var(--success);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border-left: 4px solid var(--error);
        }
        
        .search-filter {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            margin-bottom: 1.5rem;
        }
        
        .search-box {
            display: flex;
            gap: 1rem;
        }
        
        .search-input {
            flex: 1;
            padding: 0.75rem 1rem;
            border: 2px solid var(--border);
            border-radius: 12px;
            font-family: 'Manrope', sans-serif;
            font-size: 1rem;
            transition: all 0.3s ease;
        }
        
        .search-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .filter-group {
            display: flex;
            gap: 1rem;
            margin-top: 1rem;
        }
        
        .filter-select {
            padding: 0.75rem 1rem;
            border: 2px solid var(--border);
            border-radius: 12px;
            font-family: 'Manrope', sans-serif;
            font-size: 1rem;
            background: white;
            cursor: pointer;
        }
        
        .card {
            background: var(--surface);
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            overflow: hidden;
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
        
        .location-type {
            display: inline-block;
            padding: 0.35rem 0.75rem;
            border-radius: 8px;
            font-size: 0.85rem;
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
        
        .type-distribution {
            background: rgba(59, 130, 246, 0.1);
            color: var(--info);
        }
        
        .type-cold {
            background: rgba(6, 182, 212, 0.1);
            color: #0891B2;
        }
        
        .type-retail {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-badge {
            display: inline-block;
            padding: 0.35rem 0.75rem;
            border-radius: 8px;
            font-size: 0.85rem;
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
        
        .actions {
            display: flex;
            gap: 0.5rem;
        }
        
        .btn-sm {
            padding: 0.5rem 1rem;
            font-size: 0.875rem;
        }
        
        .btn-view {
            background: var(--info);
            color: white;
        }
        
        .btn-view:hover {
            background: #2563EB;
        }
        
        .btn-edit {
            background: var(--warning);
            color: white;
        }
        
        .btn-edit:hover {
            background: #D97706;
        }
        
        .btn-delete {
            background: var(--error);
            color: white;
        }
        
        .btn-delete:hover {
            background: #B91C1C;
        }
        
        .btn-activate {
            background: var(--success);
            color: white;
        }
        
        .btn-activate:hover {
            background: #047857;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-bottom: 1.5rem;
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
        
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
        }
        
        .empty-state-icon {
            font-size: 4rem;
            margin-bottom: 1rem;
        }
        
        .empty-state h3 {
            font-family: 'Literata', serif;
            color: var(--primary);
            margin-bottom: 0.5rem;
        }
        
        .empty-state p {
            color: var(--text-muted);
            margin-bottom: 1.5rem;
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
            
            .search-box {
                flex-direction: column;
            }
            
            .filter-group {
                flex-direction: column;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .table-container {
                overflow-x: auto;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>›</span>
                    <span>Locations</span>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        <span>✓</span>
                        <span><%= request.getParameter("success") %></span>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        <span>✕</span>
                        <span><%= request.getParameter("error") %></span>
                    </div>
                <% } %>
                
                <div class="header">
                    <h1>📍 Locations Management</h1>
                    <div class="header-actions">
                        <a href="${pageContext.request.contextPath}/locations/compare" class="btn btn-secondary btn-sm">
                            📊 Compare Locations
                        </a>
                        <a href="${pageContext.request.contextPath}/locations/add" class="btn btn-primary">
                            ➕ Add Location
                        </a>
                    </div>
                </div>
                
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
                        <div class="stat-value"><%= totalLocations %></div>
                        <div class="stat-label">Total Locations</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= activeLocations %></div>
                        <div class="stat-label">Active Locations</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= totalItems %></div>
                        <div class="stat-label">Unique Items</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">$<%= df.format(totalValue) %></div>
                        <div class="stat-label">Total Inventory Value</div>
                    </div>
                </div>
                
                <div class="search-filter">
                    <form action="${pageContext.request.contextPath}/locations/search" method="get">
                        <div class="search-box">
                            <input type="text" name="q" class="search-input" 
                                   placeholder="Search locations by name..." 
                                   value="<%= searchTerm != null ? searchTerm : "" %>">
                            <button type="submit" class="btn btn-primary">🔍 Search</button>
                            <% if (searchTerm != null) { %>
                                <a href="${pageContext.request.contextPath}/locations" class="btn btn-secondary">Clear</a>
                            <% } %>
                        </div>
                    </form>
                    
                    <div class="filter-group">
                        <select class="filter-select" id="typeFilter">
                            <option value="">All Types</option>
                            <option value="WAREHOUSE">Warehouse</option>
                            <option value="STORE">Store</option>
                            <option value="PHARMACY">Pharmacy</option>
                            <option value="DISTRIBUTION_CENTER">Distribution Center</option>
                            <option value="COLD_STORAGE">Cold Storage</option>
                            <option value="RETAIL_OUTLET">Retail Outlet</option>
                        </select>
                        
                        <select class="filter-select" id="statusFilter">
                            <option value="">All Status</option>
                            <option value="active">Active</option>
                            <option value="inactive">Inactive</option>
                        </select>
                    </div>
                </div>
                
                <% if (locations != null && !locations.isEmpty()) { %>
                    <div class="card">
                        <div class="table-container">
                            <table id="locationsTable">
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
                                        String typeClass = "";
                                        switch (location.getLocationType().toUpperCase()) {
                                            case "WAREHOUSE": typeClass = "type-warehouse"; break;
                                            case "STORE": typeClass = "type-store"; break;
                                            case "PHARMACY": typeClass = "type-pharmacy"; break;
                                            case "DISTRIBUTION_CENTER": typeClass = "type-distribution"; break;
                                            case "COLD_STORAGE": typeClass = "type-cold"; break;
                                            case "RETAIL_OUTLET": typeClass = "type-retail"; break;
                                            default: typeClass = "type-warehouse";
                                        }
                                        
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
                                        <td><strong><%= location.getLocationName() %></strong></td>
                                        <td>
                                            <span class="location-type <%= typeClass %>">
                                                <%= location.getLocationType().replace("_", " ") %>
                                            </span>
                                        </td>
                                        <td><%= location.getAddress() != null ? location.getAddress() : "-" %></td>
                                        <td><%= location.getContactPerson() != null ? location.getContactPerson() : "-" %></td>
                                        <td><%= location.getPhone() != null ? location.getPhone() : "-" %></td>
                                        <td>
                                            <span class="status-badge <%= location.isActive() ? "status-active" : "status-inactive" %>">
                                                <%= location.isActive() ? "Active" : "Inactive" %>
                                            </span>
                                        </td>
                                        <td><%= stockItems %> items</td>
                                        <td>
                                            <div class="actions">
                                                <a href="${pageContext.request.contextPath}/locations/view?id=<%= location.getLocationID() %>" 
                                                   class="btn btn-view btn-sm">View</a>
                                                
                                                <% if (location.isActive()) { %>
                                                    <a href="${pageContext.request.contextPath}/locations/edit?id=<%= location.getLocationID() %>" 
                                                       class="btn btn-edit btn-sm">Edit</a>
                                                    
                                                    <form action="${pageContext.request.contextPath}/locations" method="post" 
                                                          style="display: inline;"
                                                          onsubmit="return confirm('Are you sure you want to deactivate this location?');">
                                                        <input type="hidden" name="action" value="delete">
                                                        <input type="hidden" name="locationID" value="<%= location.getLocationID() %>">
                                                        <button type="submit" class="btn btn-delete btn-sm">Deactivate</button>
                                                    </form>
                                                <% } else { %>
                                                    <form action="${pageContext.request.contextPath}/locations" method="post" style="display: inline;">
                                                        <input type="hidden" name="action" value="reactivate">
                                                        <input type="hidden" name="locationID" value="<%= location.getLocationID() %>">
                                                        <button type="submit" class="btn btn-activate btn-sm">Activate</button>
                                                    </form>
                                                <% } %>
                                            </div>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                <% } else { %>
                    <div class="card">
                        <div class="empty-state">
                            <div class="empty-state-icon">📍</div>
                            <h3>No Locations Found</h3>
                            <p>Get started by adding your first location</p>
                            <a href="${pageContext.request.contextPath}/locations/add" class="btn btn-primary">
                                ➕ Add First Location
                            </a>
                        </div>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Real-time filtering
        const typeFilter = document.getElementById('typeFilter');
        const statusFilter = document.getElementById('statusFilter');
        const table = document.getElementById('locationsTable');
        
        function filterTable() {
            const typeValue = typeFilter.value;
            const statusValue = statusFilter.value;
            const rows = table.querySelectorAll('tbody tr');
            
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
    </script>
</body>
</html>
