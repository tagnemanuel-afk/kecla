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
    <title>Expiring Batches - PharmStock</title>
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

        .content-wrapper {
            padding: 2rem;
            max-width: 1400px;
            margin: 0 auto;
        }

        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 1.5rem;
        }

        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }

        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }

        .page-title {
            font-family: 'Literata', serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
        }

        .page-subtitle {
            color: var(--text-muted);
            margin-top: 0.25rem;
        }

        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            cursor: pointer;
            border: none;
            transition: all 0.2s ease;
            font-size: 0.875rem;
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
            background: var(--surface);
            color: var(--text);
            border: 1px solid var(--border);
        }

        .btn-secondary:hover {
            background: var(--background);
        }

        .alert {
            padding: 1rem 1.5rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            border-left: 4px solid var(--warning);
            color: var(--warning);
        }

        .filter-bar {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 12px;
            margin-bottom: 1.5rem;
            border: 1px solid var(--border);
            display: flex;
            gap: 1rem;
            align-items: center;
            flex-wrap: wrap;
        }

        .filter-group {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .filter-label {
            font-weight: 600;
            color: var(--text);
            font-size: 0.875rem;
        }

        .filter-select {
            padding: 0.5rem 1rem;
            border: 1px solid var(--border);
            border-radius: 6px;
            font-size: 0.875rem;
            cursor: pointer;
        }

        .stat-card {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            margin-bottom: 1.5rem;
        }

        .stat-value {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--warning);
        }

        .stat-label {
            color: var(--text-muted);
            margin-top: 0.25rem;
        }

        .table-container {
            background: var(--surface);
            border-radius: 12px;
            overflow: hidden;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th {
            background: var(--background);
            padding: 1rem;
            text-align: left;
            font-weight: 600;
            color: var(--text);
            font-size: 0.875rem;
            border-bottom: 1px solid var(--border);
        }

        td {
            padding: 1rem;
            border-bottom: 1px solid var(--border);
            font-size: 0.875rem;
        }

        tr:last-child td {
            border-bottom: none;
        }

        tr:hover {
            background: var(--background);
        }

        .badge {
            padding: 0.375rem 0.75rem;
            border-radius: 6px;
            font-size: 0.75rem;
            font-weight: 600;
            display: inline-block;
        }

        .badge-critical {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .badge-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }

        .badge-attention {
            background: rgba(234, 179, 8, 0.1);
            color: #EAB308;
        }

        .action-buttons {
            display: flex;
            gap: 0.5rem;
        }

        .btn-icon {
            padding: 0.5rem;
            border-radius: 6px;
            border: none;
            cursor: pointer;
            transition: all 0.2s ease;
            background: transparent;
            color: var(--text-muted);
        }

        .btn-icon:hover {
            background: var(--background);
            color: var(--primary);
        }

        .empty-state {
            text-align: center;
            padding: 3rem;
            color: var(--text-muted);
        }

        .empty-state-icon {
            font-size: 3rem;
            margin-bottom: 1rem;
        }

        .urgency-indicator {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            display: inline-block;
            margin-right: 0.5rem;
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
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }

        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }

            .content-wrapper {
                padding: 1rem;
            }

            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }

            .filter-bar {
                flex-direction: column;
                align-items: stretch;
            }

            .table-container {
                overflow-x: auto;
            }

            table {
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
            
            <div class="content-wrapper">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>/</span>
                    <a href="${pageContext.request.contextPath}/batches">Batches</a>
                    <span>/</span>
                    <span>Expiring Soon</span>
                </div>

                <div class="page-header">
                    <div>
                        <h1 class="page-title">Batches Expiring Soon</h1>
                        <p class="page-subtitle">Monitor and manage batches approaching expiration</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                        ← Back to Batches
                    </a>
                </div>

                <% if (totalBatches > 0) { %>
                    <div class="alert alert-warning">
                        <span>⚠️</span>
                        <span>You have <%= totalBatches %> batch(es) expiring within <%= daysAhead %> days. Plan for stock rotation or disposal.</span>
                    </div>
                <% } %>

                <div class="filter-bar">
                    <div class="filter-group">
                        <label class="filter-label">Time Period:</label>
                        <select class="filter-select" onchange="changeDaysFilter(this.value)">
                            <option value="7" <%= daysAhead == 7 ? "selected" : "" %>>Next 7 Days (Critical)</option>
                            <option value="30" <%= daysAhead == 30 ? "selected" : "" %>>Next 30 Days (Warning)</option>
                            <option value="90" <%= daysAhead == 90 ? "selected" : "" %>>Next 90 Days (Attention)</option>
                            <option value="180" <%= daysAhead == 180 ? "selected" : "" %>>Next 6 Months</option>
                        </select>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches/expired" class="btn btn-secondary">
                        🗑️ View Expired Batches
                    </a>
                    <a href="${pageContext.request.contextPath}/batches/analytics" class="btn btn-secondary">
                        📊 View Analytics
                    </a>
                </div>

                <div class="stat-card">
                    <div class="stat-value"><%= totalBatches %></div>
                    <div class="stat-label">Batches expiring within <%= daysAhead %> days</div>
                </div>

                <% if (batches.isEmpty()) { %>
                    <div class="table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">✅</div>
                            <h3>No Expiring Batches</h3>
                            <p>Great! No batches are expiring within <%= daysAhead %> days.</p>
                        </div>
                    </div>
                <% } else { %>
                    <div class="table-container">
                        <table>
                            <thead>
                                <tr>
                                    <th>Urgency</th>
                                    <th>Batch Number</th>
                                    <th>Item</th>
                                    <th>Expiration Date</th>
                                    <th>Days Remaining</th>
                                    <th>Current Stock</th>
                                    <th>Status</th>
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
                                    
                                    if (daysRemaining <= 7) {
                                        urgencyClass = "urgency-critical";
                                        statusBadge = "<span class='badge badge-critical'>CRITICAL</span>";
                                    } else if (daysRemaining <= 30) {
                                        urgencyClass = "urgency-warning";
                                        statusBadge = "<span class='badge badge-warning'>WARNING</span>";
                                    } else {
                                        urgencyClass = "urgency-attention";
                                        statusBadge = "<span class='badge badge-attention'>ATTENTION</span>";
                                    }
                                %>
                                <tr>
                                    <td>
                                        <span class="urgency-indicator <%= urgencyClass %>"></span>
                                    </td>
                                    <td><strong><%= batch.getBatchNumber() %></strong></td>
                                    <td><%= item.getItemName() %></td>
                                    <td><%= dateFormat.format(batch.getExpirationDate()) %></td>
                                    <td>
                                        <strong style="color: <%= daysRemaining <= 7 ? "var(--error)" : daysRemaining <= 30 ? "var(--warning)" : "#EAB308" %>;">
                                            <%= daysRemaining %> days
                                        </strong>
                                    </td>
                                    <td><%= currentStock %> units</td>
                                    <td><%= statusBadge %></td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="View Details">👁️</a>
                                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="Edit">✏️</a>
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
    </script>
</body>
</html>
