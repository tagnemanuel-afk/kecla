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
    SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMMM dd, yyyy HH:mm");
    
    double totalBatchValue = currentStock * (batch != null ? batch.getPurchasePrice() : 0);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Batch Details - Stock Management System</title>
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
        
        .batch-number {
            font-family: 'DM Sans', monospace;
            font-size: 18px;
            color: var(--primary);
            font-weight: 600;
            margin-top: 4px;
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
            align-items: center;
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
        
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 24px;
            margin-bottom: 32px;
        }
        
        .info-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .card-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        .card-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 16px;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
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
            font-size: 14px;
            color: var(--text);
            font-weight: 500;
            text-align: right;
            max-width: 60%;
        }
        
        .badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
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
        
        .stat-cards {
            display: grid;
            grid-template-columns: 1fr;
            gap: 16px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            text-align: center;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .stat-icon {
            margin-bottom: 12px;
            color: var(--primary);
        }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .storage-conditions {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-top: 16px;
            font-size: 14px;
            line-height: 1.6;
            color: var(--text);
        }
        
        .table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .table-header {
            padding: 24px;
            border-bottom: 1px solid var(--border);
        }
        
        .table-header h3 {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        .data-table th {
            text-align: left;
            padding: 16px 24px;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            background: rgba(44, 95, 93, 0.03);
            border-bottom: 2px solid var(--border);
        }
        
        .data-table td {
            padding: 16px 24px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
        }
        
        .data-table tr:last-child td {
            border-bottom: none;
        }
        
        .data-table tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .empty-state {
            padding: 48px 24px;
            text-align: center;
            color: var(--text-muted);
        }
        
        .empty-state p {
            margin-bottom: 16px;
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
        
        @media (max-width: 1024px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .action-buttons {
                width: 100%;
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
            
            .info-card {
                padding: 24px;
            }
            
            .info-row {
                flex-direction: column;
                gap: 4px;
            }
            
            .info-value {
                text-align: left;
                max-width: 100%;
            }
            
            .data-table th,
            .data-table td {
                padding: 12px 16px;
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
                <% if (batch == null) { %>
                    <div class="page-header">
                        <div class="page-title">
                            <h1>Batch Not Found</h1>
                            <p>The requested batch could not be found</p>
                        </div>
                    </div>
                    
                    <div class="alert alert-error">
                        <span>Batch not found or has been removed.</span>
                    </div>
                    
                    <div style="display: flex; justify-content: center; margin-top: 32px;">
                        <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M19 12H5M12 19l-7-7 7-7"/>
                                </svg>
                            </span>
                            <span>Back to Batches</span>
                        </a>
                    </div>
                <% } else { %>
                    <div class="page-header">
                        <div>
                            <div class="page-title">
                                <h1>Batch Details</h1>
                                <p>Complete information for batch management</p>
                            </div>
                            <div class="batch-number"><%= batch.getBatchNumber() %></div>
                        </div>
                        <div class="action-buttons">
                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>" 
                               class="btn btn-secondary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                    </svg>
                                </span>
                                <span>Edit Batch</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                                    </svg>
                                </span>
                                <span>Back to Batches</span>
                            </a>
                        </div>
                    </div>
                    
                    <% if (isExpired) { %>
                        <div class="alert alert-error">
                            <span>This batch has expired on <%= dateFormat.format(batch.getExpirationDate()) %> and should be removed from inventory immediately.</span>
                        </div>
                    <% } else if (daysUntilExpiration <= 7) { %>
                        <div class="alert alert-error">
                            <span>This batch is critically expiring in <%= daysUntilExpiration %> days. Immediate action required.</span>
                        </div>
                    <% } else if (daysUntilExpiration <= 30) { %>
                        <div class="alert alert-warning">
                            <span>This batch is expiring soon (<%= daysUntilExpiration %> days remaining). Plan for stock rotation or disposal.</span>
                        </div>
                    <% } %>
                    
                    <div class="content-grid">
                        <div>
                            <div class="info-card">
                                <div class="card-header">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M5 8h14M5 8a2 2 0 110-4h14a2 2 0 110 4M5 8v10a2 2 0 002 2h10a2 2 0 002-2V8m-9 4h4"/>
                                    </svg>
                                    <h3 class="card-title">Batch Information</h3>
                                </div>
                                <div class="info-grid">
                                    <div class="info-row">
                                        <div class="info-label">Batch ID</div>
                                        <div class="info-value"><code><%= batch.getBatchID() %></code></div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Batch Number</div>
                                        <div class="info-value" style="font-weight: 600; color: var(--primary);"><%= batch.getBatchNumber() %></div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Product Item</div>
                                        <div class="info-value">
                                            <%= item != null ? item.getItemName() : "N/A" %>
                                            <% if (item != null && item.getUnit() != null) { %>
                                                <span style="color: var(--text-muted); font-size: 13px;">(<%= item.getUnit() %>)</span>
                                            <% } %>
                                        </div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Category</div>
<div class="info-value">
    ${empty item or empty item.category ? 'Uncategorized' : item.category}
</div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Initial Quantity</div>
                                        <div class="info-value"><%= batch.getQuantity() %> units</div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Purchase Price</div>
                                        <div class="info-value">$<%= String.format("%.2f", batch.getPurchasePrice()) %> per unit</div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Created On</div>
                                        <div class="info-value"><%= dateTimeFormat.format(batch.getCreatedDate()) %></div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="info-card" style="margin-top: 24px;">
                                <div class="card-header">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                                    </svg>
                                    <h3 class="card-title">Date Information</h3>
                                </div>
                                <div class="info-grid">
                                    <div class="info-row">
                                        <div class="info-label">Manufacturing Date</div>
                                        <div class="info-value"><%= dateFormat.format(batch.getManufacturingDate()) %></div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Expiration Date</div>
                                        <div class="info-value">
                                            <%= dateFormat.format(batch.getExpirationDate()) %>
                                            <% if (isExpired) { %>
                                                <span style="color: var(--error); font-weight: 600;"> (Expired)</span>
                                            <% } %>
                                        </div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Days Until Expiration</div>
                                        <div class="info-value">
                                            <%= daysUntilExpiration %> days
                                            <% if (daysUntilExpiration < 0) { %>
                                                <span style="color: var(--error);"> (Expired <%= Math.abs(daysUntilExpiration) %> days ago)</span>
                                            <% } %>
                                        </div>
                                    </div>
                                    <div class="info-row">
                                        <div class="info-label">Expiry Status</div>
                                        <div class="info-value">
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
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <% if (batch.getStorageConditions() != null && !batch.getStorageConditions().trim().isEmpty()) { %>
                                <div class="info-card" style="margin-top: 24px;">
                                    <div class="card-header">
                                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/>
                                        </svg>
                                        <h3 class="card-title">Storage Conditions</h3>
                                    </div>
                                    <div class="storage-conditions">
                                        <%= batch.getStorageConditions() %>
                                    </div>
                                </div>
                            <% } %>
                        </div>
                        
                        <div class="stat-cards">
                            <div class="stat-card">
                                <div class="stat-icon">
                                    <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"/>
                                    </svg>
                                </div>
                                <div class="stat-value"><%= currentStock %></div>
                                <div class="stat-label">Current Stock</div>
                                <div style="font-size: 13px; color: var(--text-muted); margin-top: 8px;">
                                    <%= batch.getQuantity() %> units initially
                                </div>
                            </div>
                            
                            <div class="stat-card">
                                <div class="stat-icon">
                                    <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                    </svg>
                                </div>
                                <div class="stat-value">$<%= String.format("%.2f", totalBatchValue) %></div>
                                <div class="stat-label">Total Batch Value</div>
                                <div style="font-size: 13px; color: var(--text-muted); margin-top: 8px;">
                                    $<%= String.format("%.2f", batch.getPurchasePrice()) %> per unit
                                </div>
                            </div>
                            
                            <div class="stat-card">
                                <div class="stat-icon">
                                    <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                    </svg>
                                </div>
                             <div class="stat-value"
     style="color: ${
        isExpired
            ? 'var(--error)'
            : daysUntilExpiration <= 7
                ? 'var(--error)'
                : daysUntilExpiration <= 30
                    ? 'var(--warning)'
                    : 'var(--success)'
     };">
     
    ${daysUntilExpiration < 0 ? -daysUntilExpiration : daysUntilExpiration}
</div>

                                <div class="stat-label">
                                    <% if (daysUntilExpiration < 0) { %>
                                        Days Expired
                                    <% } else { %>
                                        Days Remaining
                                    <% } %>
                                </div>
                                <div style="font-size: 13px; color: var(--text-muted); margin-top: 8px;">
                                    <% if (isExpired) { %>
                                        Expired on <%= dateFormat.format(batch.getExpirationDate()) %>
                                    <% } else { %>
                                        Expires on <%= dateFormat.format(batch.getExpirationDate()) %>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="table-container" style="margin-top: 32px;">
                        <div class="table-header">
                            <h3>Stock Locations</h3>
                        </div>
                        <% if (stockLocations.isEmpty()) { %>
                            <div class="empty-state">
                                <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" style="margin-bottom: 16px;">
                                    <path d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"/>
                                </svg>
                                <p>No stock locations found for this batch.</p>
                                <p style="font-size: 13px;">This batch has not been assigned to any storage location.</p>
                            </div>
                        <% } else { %>
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Location</th>
                                        <th>Type</th>
                                        <th>Quantity</th>
                                        <th>Last Updated</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Stock stock : stockLocations) { %>
                                    <tr>
                                        <td style="font-weight: 500;"><%= stock.getLocationName() %></td>
                                     
                                        <td>
                                            <span style="font-weight: 600;"><%= stock.getQuantity() %></span>
                                            <span style="color: var(--text-muted); font-size: 12px;"> units</span>
                                        </td>
                                        <td>
                                            <span style="font-size: 13px;"><%= dateTimeFormat.format(stock.getLastUpdated()) %></span>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Function to confirm batch deletion
        function confirmDelete() {
            if (confirm('Are you sure you want to delete this batch?\n\nThis action cannot be undone and will remove all associated stock records.')) {
                window.location.href = '${pageContext.request.contextPath}/batches?action=delete&id=<%= batch != null ? batch.getBatchID() : "" %>';
            }
        }
        
        // Function to generate batch report
        function generateReport() {
            // In a real application, this would trigger a report generation
            alert('Batch report generation started. You will be notified when it is ready.');
        }
        
        // Add keyboard shortcuts
        document.addEventListener('keydown', function(e) {
            if (e.ctrlKey || e.metaKey) {
                switch(e.key) {
                    case 'e':
                        e.preventDefault();
                        window.location.href = '${pageContext.request.contextPath}/batches/edit?id=<%= batch != null ? batch.getBatchID() : "" %>';
                        break;
                    case 'b':
                        e.preventDefault();
                        window.location.href = '${pageContext.request.contextPath}/batches';
                        break;
                }
            }
        });
    </script>
</body>
</html>