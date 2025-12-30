<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> batchDetails = (Map<String, Object>) request.getAttribute("batchDetails");
    
    Batch batch = batchDetails != null ? (Batch) batchDetails.get("batch") : null;
    Item item = batchDetails != null ? (Item) batchDetails.get("item") : null;
    Integer currentStock = batchDetails != null ? (Integer) batchDetails.get("currentStock") : 0;
    Boolean isExpired = batchDetails != null ? (Boolean) batchDetails.get("isExpired") : false;
    Integer daysUntilExpiration = batchDetails != null ? (Integer) batchDetails.get("daysUntilExpiration") : 0;
    String expirationStatus = batchDetails != null ? (String) batchDetails.get("expirationStatus") : "";
    List<Stock> stockLocations = batchDetails != null ? (List<Stock>) batchDetails.get("stockLocations") : new ArrayList<>();
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMMM dd, yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Batch - PharmStock</title>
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
            max-width: 1200px;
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
            align-items: start;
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

        .action-buttons {
            display: flex;
            gap: 1rem;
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

        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            border-left: 4px solid var(--error);
            color: var(--error);
        }

        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            border-left: 4px solid var(--warning);
            color: var(--warning);
        }

        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 1.5rem;
            margin-bottom: 1.5rem;
        }

        .info-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 2rem;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        .card-title {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            padding: 0.75rem 0;
            border-bottom: 1px solid var(--border);
        }

        .info-row:last-child {
            border-bottom: none;
        }

        .info-label {
            font-weight: 600;
            color: var(--text-muted);
        }

        .info-value {
            color: var(--text);
            font-weight: 500;
        }

        .badge {
            padding: 0.375rem 0.75rem;
            border-radius: 6px;
            font-size: 0.75rem;
            font-weight: 600;
            display: inline-block;
        }

        .badge-expired {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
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

        .badge-good {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }

        .stat-card {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 12px;
            border: 1px solid var(--border);
            text-align: center;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        .stat-icon {
            font-size: 2rem;
            margin-bottom: 0.5rem;
        }

        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
        }

        .stat-label {
            color: var(--text-muted);
            font-size: 0.875rem;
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

        .empty-state {
            text-align: center;
            padding: 2rem;
            color: var(--text-muted);
        }

        @media (max-width: 968px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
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
                gap: 1rem;
            }

            .action-buttons {
                width: 100%;
                flex-direction: column;
            }

            .btn {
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
            
            <div class="content-wrapper">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>/</span>
                    <a href="${pageContext.request.contextPath}/batches">Batches</a>
                    <span>/</span>
                    <span>View Details</span>
                </div>

                <% if (batch == null) { %>
                    <div class="alert alert-error">
                        <span>✕</span>
                        <span>Batch not found.</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                        ← Back to Batches
                    </a>
                <% } else { %>
                    <% if (isExpired) { %>
                        <div class="alert alert-error">
                            <span>⚠️</span>
                            <span>This batch has expired and should be removed from inventory immediately.</span>
                        </div>
                    <% } else if (daysUntilExpiration <= 30) { %>
                        <div class="alert alert-warning">
                            <span>⚠️</span>
                            <span>This batch is expiring soon (<%= daysUntilExpiration %> days remaining). Plan for stock rotation or disposal.</span>
                        </div>
                    <% } %>

                    <div class="page-header">
                        <div>
                            <h1 class="page-title">Batch Details</h1>
                            <p class="page-subtitle"><%= batch.getBatchNumber() %></p>
                        </div>
                        <div class="action-buttons">
                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>" 
                               class="btn btn-secondary">
                                ✏️ Edit
                            </a>
                            <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                                ← Back to List
                            </a>
                        </div>
                    </div>

                    <div class="content-grid">
                        <div>
                            <div class="info-card">
                                <h3 class="card-title">📦 Batch Information</h3>
                                <div class="info-row">
                                    <span class="info-label">Batch ID</span>
                                    <span class="info-value"><%= batch.getBatchID() %></span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Batch Number</span>
                                    <span class="info-value"><strong><%= batch.getBatchNumber() %></strong></span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Item</span>
                                    <span class="info-value"><%= item != null ? item.getItemName() : "N/A" %></span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Initial Quantity</span>
                                    <span class="info-value"><%= batch.getQuantity() %> units</span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Purchase Price</span>
                                    <span class="info-value">$<%= String.format("%.2f", batch.getPurchasePrice()) %> per unit</span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Created Date</span>
                                    <span class="info-value"><%= dateFormat.format(batch.getCreatedDate()) %></span>
                                </div>
                            </div>

                            <div class="info-card" style="margin-top: 1.5rem;">
                                <h3 class="card-title">📅 Date Information</h3>
                                <div class="info-row">
                                    <span class="info-label">Manufacturing Date</span>
                                    <span class="info-value"><%= dateFormat.format(batch.getManufacturingDate()) %></span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Expiration Date</span>
                                    <span class="info-value"><%= dateFormat.format(batch.getExpirationDate()) %></span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Days Until Expiration</span>
                                    <span class="info-value"><%= daysUntilExpiration %> days</span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Status</span>
                                    <span class="info-value">
                                        <% if (isExpired) { %>
                                            <span class="badge badge-expired">EXPIRED</span>
                                        <% } else if (daysUntilExpiration <= 7) { %>
                                            <span class="badge badge-critical">CRITICAL</span>
                                        <% } else if (daysUntilExpiration <= 30) { %>
                                            <span class="badge badge-warning">WARNING</span>
                                        <% } else if (daysUntilExpiration <= 90) { %>
                                            <span class="badge badge-attention">ATTENTION</span>
                                        <% } else { %>
                                            <span class="badge badge-good">GOOD</span>
                                        <% } %>
                                    </span>
                                </div>
                            </div>

                            <% if (batch.getStorageConditions() != null && !batch.getStorageConditions().trim().isEmpty()) { %>
                                <div class="info-card" style="margin-top: 1.5rem;">
                                    <h3 class="card-title">🌡️ Storage Conditions</h3>
                                    <p style="color: var(--text); line-height: 1.8;">
                                        <%= batch.getStorageConditions() %>
                                    </p>
                                </div>
                            <% } %>
                        </div>

                        <div>
                            <div class="stat-card" style="margin-bottom: 1.5rem;">
                                <div class="stat-icon">📊</div>
                                <div class="stat-value"><%= currentStock %></div>
                                <div class="stat-label">Current Stock (units)</div>
                            </div>

                            <div class="stat-card" style="margin-bottom: 1.5rem;">
                                <div class="stat-icon">💰</div>
                                <div class="stat-value">$<%= String.format("%.2f", currentStock * batch.getPurchasePrice()) %></div>
                                <div class="stat-label">Total Batch Value</div>
                            </div>

                            <div class="stat-card">
                                <div class="stat-icon">⏰</div>
                                <div class="stat-value"><%= daysUntilExpiration %></div>
                                <div class="stat-label">Days Remaining</div>
                            </div>
                        </div>
                    </div>

                    <div class="info-card">
                        <h3 class="card-title">📍 Stock Locations</h3>
                        <% if (stockLocations.isEmpty()) { %>
                            <div class="empty-state">
                                <p>No stock locations found for this batch.</p>
                            </div>
                        <% } else { %>
                            <div class="table-container">
                                <table>
                                    <thead>
                                        <tr>
                                            <th>Location </th>
                                            <th>Quantity</th>
                                            <th>Last Updated</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Stock stock : stockLocations) { %>
                                        <tr>
                                            <td><%= stock.getLocationName() %></td>
                                            <td><%= stock.getQuantity() %> units</td>
                                            <td><%= dateFormat.format(stock.getLastUpdated()) %></td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
</body>
</html>
