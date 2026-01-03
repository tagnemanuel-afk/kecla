<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Item, java.util.List, java.text.DecimalFormat, java.util.Map" %>
<%
    List<Item> lowStockItems = (List<Item>) request.getAttribute("lowStockItems");
    Map<Integer, Integer> itemStockMap = (Map<Integer, Integer>) request.getAttribute("itemStockMap");
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    int totalItems = lowStockItems != null ? lowStockItems.size() : 0;
    int criticalCount = 0;
    int warningCount = 0;
    
    // Calculate counts for different alert levels
    if (lowStockItems != null && itemStockMap != null) {
        for (Item item : lowStockItems) {
            int currentStock = itemStockMap.getOrDefault(item.getItemID(), 0);
            if (currentStock == 0) {
                criticalCount++;
            } else {
                warningCount++;
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Low Stock Alerts - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1200px;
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
        
        .alert-error {
            background: rgba(220, 38, 38, 0.05);
            color: var(--error);
            border-color: rgba(220, 38, 38, 0.2);
        }
        
        .alert-error:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23DC2626"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-success {
            background: rgba(5, 150, 105, 0.05);
            color: var(--success);
            border-color: rgba(5, 150, 105, 0.2);
        }
        
        .alert-success:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23059669"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
            border-color: rgba(245, 158, 11, 0.2);
        }
        
        .alert-warning:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23F59E0B"><path fill-rule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clip-rule="evenodd"/></svg>');
        }
        
        /* Summary cards */
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .summary-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            display: flex;
            align-items: center;
            gap: 16px;
            transition: all 0.3s ease;
        }
        
        .summary-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.08);
        }
        
        .summary-card.critical {
            border-left: 4px solid var(--error);
        }
        
        .summary-card.warning {
            border-left: 4px solid var(--warning);
        }
        
        .summary-card.info {
            border-left: 4px solid var(--primary);
        }
        
        .summary-icon {
            width: 48px;
            height: 48px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        
        .summary-icon.critical {
            background: rgba(220, 38, 38, 0.1);
        }
        
        .summary-icon.warning {
            background: rgba(245, 158, 11, 0.1);
        }
        
        .summary-icon.info {
            background: rgba(44, 95, 93, 0.1);
        }
        
        .summary-content {
            flex: 1;
        }
        
        .summary-count {
            font-size: 24px;
            font-weight: 700;
            margin-bottom: 4px;
        }
        
        .summary-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 2px;
        }
        
        .summary-subtitle {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        /* Data table */
        .data-table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .table-header {
            padding: 24px 28px;
            border-bottom: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .table-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .table-subtitle {
            font-size: 14px;
            color: var(--text-muted);
            margin-top: 4px;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .data-table th {
            padding: 16px 28px;
            text-align: left;
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table td {
            padding: 20px 28px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }
        
        .data-table tbody tr {
            transition: background 0.2s ease;
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table tbody tr.critical {
            background: rgba(220, 38, 38, 0.02);
        }
        
        .data-table tbody tr.critical:hover {
            background: rgba(220, 38, 38, 0.04);
        }
        
        .data-table tbody tr.warning {
            background: rgba(245, 158, 11, 0.02);
        }
        
        .data-table tbody tr.warning:hover {
            background: rgba(245, 158, 11, 0.04);
        }
        
        /* Status badges */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .status-critical {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .status-low {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .stock-value {
            font-weight: 600;
            font-size: 16px;
        }
        
        .stock-value.critical {
            color: var(--error);
        }
        
        .stock-value.warning {
            color: var(--warning);
        }
        
        /* Action buttons */
        .action-buttons {
            display: flex;
            gap: 8px;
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
        
        .btn-sm {
            padding: 8px 16px;
            font-size: 13px;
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
        
        .btn-view {
            background: rgba(44, 95, 93, 0.08);
            color: var(--primary);
            border: 1px solid rgba(44, 95, 93, 0.2);
        }
        
        .btn-view:hover {
            background: var(--primary);
            color: white;
        }
        
        .btn-warning {
            background: linear-gradient(135deg, var(--warning) 0%, #fbbf24 100%);
            color: white;
        }
        
        .btn-warning:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(245, 158, 11, 0.15);
        }
        
        /* Empty state */
        .empty-state {
            text-align: center;
            padding: 80px 20px;
        }
        
        .empty-state-icon {
            width: 80px;
            height: 80px;
            margin: 0 auto 24px;
            background: rgba(5, 150, 105, 0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .empty-state h3 {
            font-family: 'Crimson Pro', serif;
            font-size: 24px;
            color: var(--text);
            margin-bottom: 12px;
        }
        
        .empty-state p {
            color: var(--text-muted);
            max-width: 400px;
            margin: 0 auto 24px;
        }
        
        @media (max-width: 768px) {
            .summary-grid {
                grid-template-columns: 1fr;
            }
            
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .data-table {
                display: block;
                overflow-x: auto;
            }
            
            .data-table th,
            .data-table td {
                padding: 12px 16px;
            }
            
            .action-buttons {
                flex-direction: column;
                gap: 4px;
            }
            
            .btn-sm {
                width: 100%;
                justify-content: center;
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
                        <h1>Low Stock Alerts</h1>
                        <p>Monitor and manage items that require immediate attention</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/items" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Items
                    </a>
                </div>
                
                <% if (error != null) { %>
                    <div class="alert alert-error">
                        <span><%= error %></span>
                    </div>
                <% } %>
                
                <% if (success != null) { %>
                    <div class="alert alert-success">
                        <span><%= success %></span>
                    </div>
                <% } %>
                
                <% if (totalItems > 0) { %>
                    <div class="alert alert-warning">
                        <span>Action Required: <%= totalItems %> item<%= totalItems != 1 ? "s" : "" %> below reorder levels</span>
                    </div>
                <% } %>
                
                <div class="summary-grid">
                    <div class="summary-card critical">
                        <div class="summary-icon critical">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="summary-content">
                            <div class="summary-count"><%= criticalCount %></div>
                            <div class="summary-title">Critical Alerts</div>
                            <div class="summary-subtitle">Items out of stock</div>
                        </div>
                    </div>
                    
                    <div class="summary-card warning">
                        <div class="summary-icon warning">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L4.406 16.5c-.77.833.192 2.5 1.732 2.5z"/>
                            </svg>
                        </div>
                        <div class="summary-content">
                            <div class="summary-count"><%= warningCount %></div>
                            <div class="summary-title">Warning Alerts</div>
                            <div class="summary-subtitle">Low stock items</div>
                        </div>
                    </div>
                    
                    <div class="summary-card info">
                        <div class="summary-icon info">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="summary-content">
                            <div class="summary-count"><%= totalItems %></div>
                            <div class="summary-title">Total Alerts</div>
                            <div class="summary-subtitle">Items requiring attention</div>
                        </div>
                    </div>
                </div>
                
                <div class="data-table-container">
                    <div class="table-header">
                        <h2 class="table-title">Items Below Reorder Levels</h2>
                        <% if (totalItems > 0) { %>
                            <p class="table-subtitle"><%= totalItems %> item<%= totalItems != 1 ? "s" : "" %> require immediate attention</p>
                        <% } %>
                    </div>
                    
                    <% if (totalItems > 0) { %>
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Item ID</th>
                                    <th>Item Name</th>
                                    <th>Category</th>
                                    <th>Current Stock</th>
                                    <th>Reorder Level</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% 
                                    for (Item item : lowStockItems) {
                                        int currentStock = itemStockMap.getOrDefault(item.getItemID(), 0);
                                        int reorderLevel = item.getReorderLevel();
                                        int difference = Math.max(0, reorderLevel - currentStock);
                                        boolean isCritical = currentStock == 0;
                                        int categoryName =item.getCategoryID();
                                %>
                                    <tr class="<%= isCritical ? "critical" : "warning" %>">
                                        <td>
                                            <strong style="color: var(--primary);">#<%= item.getItemID() %></strong>
                                        </td>
                                        <td>
                                            <div style="font-weight: 600;"><%= item.getItemName() %></div>
                                            <% if (item.getDescription() != null && !item.getDescription().isEmpty()) { %>
                                                <div style="font-size: 12px; color: var(--text-muted); margin-top: 2px;">
                                                    <%= item.getDescription().length() > 50 ? 
                                                        item.getDescription().substring(0, 50) + "..." : item.getDescription() %>
                                                </div>
                                            <% } %>
                                        </td>
                                        <td><%= categoryName %></td>
                                        <td>
                                            <div class="stock-value <%= isCritical ? "critical" : "warning" %>">
                                                <%= currentStock %> <%= item.getUnit() %>
                                            </div>
                                        </td>
                                        <td>
                                            <div style="font-weight: 500;">
                                                <%= reorderLevel %> <%= item.getUnit() %>
                                            </div>
                                            <% if (difference > 0) { %>
                                                <div style="font-size: 12px; color: var(--error); margin-top: 2px;">
                                                    Need <%= difference %> more
                                                </div>
                                            <% } %>
                                        </td>
                                        <td>
                                            <% if (isCritical) { %>
                                                <span class="status-badge status-critical">
                                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                        <path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/>
                                                    </svg>
                                                    Critical
                                                </span>
                                            <% } else { %>
                                                <span class="status-badge status-low">
                                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                        <path d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                                    </svg>
                                                    Low Stock
                                                </span>
                                            <% } %>
                                        </td>
                                        <td>
                                            <div class="action-buttons">
                                                <a href="${pageContext.request.contextPath}/items/view?id=<%= item.getItemID() %>" 
                                                   class="btn btn-sm btn-view">
                                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                        <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                                        <circle cx="12" cy="12" r="3"/>
                                                    </svg>
                                                    View
                                                </a>
                                                <a href="${pageContext.request.contextPath}/batches/add?itemID=<%= item.getItemID() %>" 
                                                   class="btn btn-sm btn-primary">
                                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                        <path d="M12 6v6m0 0v6m0-6h6m-6 0H6"/>
                                                    </svg>
                                                    Restock
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    <% } else { %>
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </div>
                            <h3>All Stock Levels Are Good!</h3>
                            <p>No items are currently below their reorder levels. All inventory is at optimal levels.</p>
                            <a href="${pageContext.request.contextPath}/items" class="btn btn-primary" style="margin-top: 20px;">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M19 12H5M12 19l-7-7 7-7"/>
                                </svg>
                                Back to Items
                            </a>
                        </div>
                    <% } %>
                </div>
                
                <% if (totalItems > 0) { %>
                    <div style="margin-top: 24px; display: flex; justify-content: flex-end;">
                        <button type="button" class="btn btn-warning" onclick="generateReorderReport()">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M9 17v-2m3 2v-4m3 4v-6m2 10H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"/>
                            </svg>
                            Generate Reorder Report
                        </button>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Generate reorder report
        function generateReorderReport() {
            const confirmed = confirm('Generate reorder report for all low stock items?');
            if (confirmed) {
                // Show loading state
                const btn = document.querySelector('.btn-warning');
                const originalText = btn.innerHTML;
                btn.disabled = true;
                btn.innerHTML = '<span>Generating Report...</span>';
                
                // In production, this would make an API call to generate the report
                setTimeout(() => {
                    alert('Reorder report generated successfully. Report will be available in the Reports section.');
                    btn.disabled = false;
                    btn.innerHTML = originalText;
                }, 1500);
            }
        }
        
        // Export to CSV functionality
        function exportToCSV() {
            const table = document.querySelector('.data-table');
            const rows = table.querySelectorAll('tbody tr');
            let csvContent = "data:text/csv;charset=utf-8,";
            
            // Add headers
            const headers = [];
            document.querySelectorAll('.data-table th').forEach(th => {
                headers.push(th.textContent.trim());
            });
            csvContent += headers.join(",") + "\n";
            
            // Add data rows
            rows.forEach(row => {
                const rowData = [];
                row.querySelectorAll('td').forEach((td, index) => {
                    // Skip actions column (last one)
                    if (index < row.children.length - 1) {
                        rowData.push(td.textContent.trim().replace(/,/g, ''));
                    }
                });
                csvContent += rowData.join(",") + "\n";
            });
            
            // Download the file
            const encodedUri = encodeURI(csvContent);
            const link = document.createElement("a");
            link.setAttribute("href", encodedUri);
            link.setAttribute("download", "low_stock_alerts_" + new Date().toISOString().split('T')[0] + ".csv");
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
        
        // Sort table by column
        function sortTable(columnIndex) {
            const table = document.querySelector('.data-table');
            const tbody = table.querySelector('tbody');
            const rows = Array.from(tbody.querySelectorAll('tr'));
            
            const isAscending = table.dataset.sortColumn === String(columnIndex) && 
                              table.dataset.sortOrder === 'asc';
            
            rows.sort((a, b) => {
                const aValue = a.children[columnIndex].textContent.trim();
                const bValue = b.children[columnIndex].textContent.trim();
                
                // Try to parse as number first
                const aNum = parseFloat(aValue.replace(/[^0-9.-]+/g, ''));
                const bNum = parseFloat(bValue.replace(/[^0-9.-]+/g, ''));
                
                if (!isNaN(aNum) && !isNaN(bNum)) {
                    return isAscending ? aNum - bNum : bNum - aNum;
                }
                
                // Otherwise compare as strings
                return isAscending ? 
                    aValue.localeCompare(bValue) : 
                    bValue.localeCompare(aValue);
            });
            
            // Remove existing rows
            while (tbody.firstChild) {
                tbody.removeChild(tbody.firstChild);
            }
            
            // Add sorted rows
            rows.forEach(row => tbody.appendChild(row));
            
            // Update sort indicators
            table.dataset.sortColumn = columnIndex;
            table.dataset.sortOrder = isAscending ? 'desc' : 'asc';
        }
        
        // Initialize table sorting
        document.addEventListener('DOMContentLoaded', () => {
            const headers = document.querySelectorAll('.data-table th');
            headers.forEach((header, index) => {
                if (index < headers.length - 1) { // Skip actions column
                    header.style.cursor = 'pointer';
                    header.addEventListener('click', () => sortTable(index));
                }
            });
        });
    </script>
</body>
</html>