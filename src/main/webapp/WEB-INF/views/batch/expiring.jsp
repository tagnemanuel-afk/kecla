<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> expiringData = (Map<String, Object>) request.getAttribute("expiringData");
    List<Map<String, Object>> batches = expiringData != null ? 
        (List<Map<String, Object>>) expiringData.get("batches") : new ArrayList<>();
    int totalBatches = expiringData != null ? (Integer) expiringData.get("totalBatches") : 0;
    int daysAhead = (Integer) request.getAttribute("daysAhead");
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Expiring Batches - Stock Management System</title>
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
        
        .alert-warning {
            background: rgba(245, 158, 11, 0.05);
            color: var(--warning);
            border-color: rgba(245, 158, 11, 0.2);
        }
        
        .alert-warning:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23F59E0B"><path fill-rule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-info {
            background: rgba(44, 95, 93, 0.05);
            color: var(--primary);
            border-color: rgba(44, 95, 93, 0.2);
        }
        
        .alert-info:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%232C5F5D"><path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd"/></svg>');
        }
        
        .filter-bar {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }
        
        .filter-group {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .filter-label {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .filter-select {
            padding: 8px 12px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            color: var(--text);
            background: var(--surface);
            cursor: pointer;
            transition: border-color 0.3s ease;
            outline: none;
        }
        
        .filter-select:focus {
            border-color: var(--primary);
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, rgba(245, 158, 11, 0.1) 0%, rgba(245, 158, 11, 0.05) 100%);
        }
        
        .stat-content {
            flex: 1;
        }
        
        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .stat-label {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .data-table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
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
        }
        
        .data-table td {
            padding: 16px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
        }
        
        .data-table tbody tr {
            transition: background-color 0.2s ease;
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .urgency-indicator {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            display: inline-block;
            margin-right: 8px;
        }
        
        .urgency-critical {
            background: var(--error);
            animation: pulse 1.5s ease-in-out infinite;
        }
        
        .urgency-warning {
            background: var(--warning);
        }
        
        .urgency-attention {
            background: #EAB308;
        }
        
        @keyframes pulse {
            0%, 100% { 
                opacity: 1; 
                box-shadow: 0 0 0 0 rgba(220, 38, 38, 0.7);
            }
            50% { 
                opacity: 0.7; 
            }
            70% { 
                box-shadow: 0 0 0 6px rgba(220, 38, 38, 0);
            }
        }
        
        .status-badge {
            display: inline-block;
            padding: 4px 10px;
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
        
        .status-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-attention {
            background: rgba(234, 179, 8, 0.1);
            color: #EAB308;
        }
        
        .action-buttons {
            display: flex;
            gap: 8px;
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            border-radius: 8px;
            border: 1px solid var(--border);
            background: var(--surface);
            color: var(--text-muted);
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
        }
        
        .btn-icon:hover {
            border-color: var(--primary);
            color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .empty-state {
            text-align: center;
            padding: 48px 24px;
        }
        
        .empty-state-icon {
            width: 64px;
            height: 64px;
            margin: 0 auto 16px;
            background: rgba(5, 150, 105, 0.1);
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
            max-width: 400px;
            margin: 0 auto;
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
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .filter-bar {
                flex-direction: column;
                align-items: stretch;
            }
            
            .filter-group {
                width: 100%;
            }
            
            .filter-select {
                flex: 1;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .data-table-container {
                overflow-x: auto;
            }
            
            .data-table {
                min-width: 900px;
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
                        <h1>Batches Expiring Soon</h1>
                        <p>Monitor and manage batches approaching expiration</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Batches
                    </a>
                </div>
                
                <% if (totalBatches > 0) { %>
                    <div class="alert alert-warning">
                        <span>You have <%= totalBatches %> batch<%= totalBatches > 1 ? "es" : "" %> expiring within <%= daysAhead %> days. Plan for stock rotation or disposal.</span>
                    </div>
                <% } else { %>
                    <div class="alert alert-info">
                        <span>No batches are expiring within <%= daysAhead %> days. Great work!</span>
                    </div>
                <% } %>
                
                <div class="filter-bar">
                    <div class="filter-group">
                        <label class="filter-label">Show batches expiring within:</label>
                        <select class="filter-select" onchange="changeDaysFilter(this.value)">
                            <option value="7" <%= daysAhead == 7 ? "selected" : "" %>>7 Days (Critical)</option>
                            <option value="30" <%= daysAhead == 30 ? "selected" : "" %>>30 Days (Warning)</option>
                            <option value="90" <%= daysAhead == 90 ? "selected" : "" %>>90 Days (Attention)</option>
                            <option value="180" <%= daysAhead == 180 ? "selected" : "" %>>180 Days</option>
                        </select>
                    </div>
                    
                    <div style="flex: 1;"></div>
                    
                    <div class="action-buttons">
                        <a href="${pageContext.request.contextPath}/batches/expired" class="btn btn-secondary">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                            </svg>
                            <span>Expired Batches</span>
                        </a>
                        
                        <a href="${pageContext.request.contextPath}/batches/analytics" class="btn btn-secondary">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M11 3.055A9.001 9.001 0 1020.945 13H11V3.055z"/>
                                <path d="M20.488 9H15V3.512A9.025 9.025 0 0120.488 9z"/>
                            </svg>
                            <span>Analytics</span>
                        </a>
                    </div>
                </div>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="var(--warning)" stroke-width="2">
                                <path d="M12 2v4m0 12v4M4.93 4.93l2.83 2.83m8.48 8.48l2.83 2.83M2 12h4m12 0h4M4.93 19.07l2.83-2.83m8.48-8.48l2.83-2.83"/>
                            </svg>
                        </div>
                        <div class="stat-content">
                            <div class="stat-value"><%= totalBatches %></div>
                            <div class="stat-label">Batches Expiring Soon</div>
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-icon">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="var(--primary)" stroke-width="2">
                                <path d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/>
                            </svg>
                        </div>
                        <div class="stat-content">
                            <div class="stat-value"><%= daysAhead %></div>
                            <div class="stat-label">Day<%= daysAhead > 1 ? "s" : "" %> Warning Period</div>
                        </div>
                    </div>
                </div>
                
                <% if (batches.isEmpty()) { %>
                    <div class="data-table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="var(--success)" stroke-width="2">
                                    <path d="M5 13l4 4L19 7"/>
                                </svg>
                            </div>
                            <h3>No Expiring Batches</h3>
                            <p>Great! No batches are expiring within <%= daysAhead %> days.</p>
                        </div>
                    </div>
                <% } else { %>
                    <div class="data-table-container">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Status</th>
                                    <th>Batch Number</th>
                                    <th>Product</th>
                                    <th>Expiration Date</th>
                                    <th>Days Remaining</th>
                                    <th>Current Stock</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> batchInfo : batches) {
                                    Batch batch = (Batch) batchInfo.get("batch");
                                    Item item = (Item) batchInfo.get("item");
                                    int currentStock = (Integer) batchInfo.get("currentStock");
                                    int daysRemaining = (Integer) batchInfo.get("daysUntilExpiration");
                                    String status = (String) batchInfo.get("expirationStatus");
                                    
                                    String urgencyClass = "";
                                    String statusBadge = "";
                                    String statusText = "";
                                    
                                    if (daysRemaining <= 7) {
                                        urgencyClass = "urgency-critical";
                                        statusBadge = "status-critical";
                                        statusText = "CRITICAL";
                                    } else if (daysRemaining <= 30) {
                                        urgencyClass = "urgency-warning";
                                        statusBadge = "status-warning";
                                        statusText = "WARNING";
                                    } else {
                                        urgencyClass = "urgency-attention";
                                        statusBadge = "status-attention";
                                        statusText = "ATTENTION";
                                    }
                                    
                                    // Format expiration date
                                    String expDate = dateFormat.format(batch.getExpirationDate());
                                %>
                                <tr>
                                    <td>
                                        <span class="urgency-indicator <%= urgencyClass %>"></span>
                                        <span class="status-badge <%= statusBadge %>"><%= statusText %></span>
                                    </td>
                                    <td>
                                        <strong style="font-family: 'DM Sans Mono', monospace;"><%= batch.getBatchNumber() %></strong>
                                    </td>
                                    <td>
                                        <div style="font-weight: 500;"><%= item.getItemName() %></div>
<div style="font-size: 12px; color: var(--text-muted);">
    ${empty item.category ? 'Uncategorized' : item.category}
</div>
                                    </td>
                                    <td><%= expDate %></td>
                                    <td>
                                        <span style="font-weight: 600; color: <%= daysRemaining <= 7 ? "var(--error)" : daysRemaining <= 30 ? "var(--warning)" : "#EAB308" %>;">
                                            <%= daysRemaining %> day<%= daysRemaining != 1 ? "s" : "" %>
                                        </span>
                                    </td>
                                    <td>
                                        <span style="font-weight: 500;"><%= currentStock %></span>
                                        <span style="font-size: 12px; color: var(--text-muted); margin-left: 4px;">units</span>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="View Details">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/>
                                                    <path d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>
                                                </svg>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="Edit Batch">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                                    <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                                                </svg>
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        function changeDaysFilter(days) {
            window.location.href = '${pageContext.request.contextPath}/batches/expiring?days=' + days;
        }
        
        // Auto-refresh page every 5 minutes to update expiry status
        setInterval(() => {
            const currentUrl = window.location.href;
            window.location.href = currentUrl;
        }, 300000); // 5 minutes
        
        // Export functionality (placeholder)
        function exportExpiringData() {
            alert('Export functionality would generate a CSV report of expiring batches.');
            // In production, this would make an API call to generate and download a report
        }
        
        // Quick actions for batch management
        function markForDisposal(batchId) {
            if (confirm('Mark this batch for disposal?')) {
                // In production, this would make an API call
                alert('Batch marked for disposal. Action logged.');
            }
        }
        
        function extendExpiry(batchId) {
            const newDate = prompt('Enter new expiration date (YYYY-MM-DD):');
            if (newDate) {
                // In production, this would make an API call
                alert('Expiry date extension request submitted.');
            }
        }
    </script>
</body>
</html>