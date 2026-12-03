<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>`r`n<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> expiredData = (Map<String, Object>) request.getAttribute("expiredData");
    List<Map<String, Object>> batches = expiredData != null ? 
        (List<Map<String, Object>>) expiredData.get("batches") : new ArrayList<>();
    int totalBatches = expiredData != null ? (Integer) expiredData.get("totalBatches") : 0;
    int totalExpiredStock = expiredData != null ? (Integer) expiredData.get("totalExpiredStock") : 0;
    double totalExpiredValue = expiredData != null ? (Double) expiredData.get("totalExpiredValue") : 0.0;
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
    SimpleDateFormat fullDateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Expired Batches - KeclaSARL</title>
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
            background: rgba(245, 158, 11, 0.05);
            color: var(--warning);
            border-color: rgba(245, 158, 11, 0.2);
        }
        
        .alert-warning:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23F59E0B"><path fill-rule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clip-rule="evenodd"/></svg>');
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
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
        }
        
        .stat-icon.expired {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .stat-icon.stock {
            background: rgba(59, 130, 246, 0.1);
            color: #3b82f6;
        }
        
        .stat-icon.value {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .stat-title {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--text);
            margin: 8px 0 4px;
        }
        
        .stat-label {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }
        
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        .data-table th {
            text-align: left;
            padding: 16px;
            font-size: 13px;
            font-weight: 600;
            color: var(--text);
            background: rgba(44, 95, 93, 0.03);
            border-bottom: 2px solid var(--border);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .data-table td {
            padding: 16px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
        }
        
        .data-table tr:last-child td {
            border-bottom: none;
        }
        
        .data-table tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table tr.expired-row {
            background: rgba(220, 38, 38, 0.02);
        }
        
        .data-table tr.expired-row:hover {
            background: rgba(220, 38, 38, 0.04);
        }
        
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .status-expired {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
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
            background: rgba(44, 95, 93, 0.05);
        }
        
        .btn-icon.danger:hover {
            border-color: var(--error);
            color: var(--error);
            background: rgba(220, 38, 38, 0.05);
        }
        
        .empty-state {
            text-align: center;
            padding: 80px 40px;
        }
        
        .empty-state-icon {
            width: 80px;
            height: 80px;
            background: rgba(5, 150, 105, 0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 24px;
            color: var(--success);
        }
        
        .empty-state h3 {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .empty-state p {
            color: var(--text-muted);
            font-size: 14px;
        }
        
        .instructions-box {
            background: rgba(245, 158, 11, 0.05);
            border: 1px solid rgba(245, 158, 11, 0.2);
            border-radius: 12px;
            padding: 24px;
            margin-top: 24px;
        }
        
        .instructions-box h4 {
            font-size: 14px;
            font-weight: 600;
            color: var(--warning);
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .instructions-list {
            margin: 0;
            padding-left: 20px;
            color: var(--text-muted);
            font-size: 13px;
        }
        
        .instructions-list li {
            margin-bottom: 8px;
            line-height: 1.5;
        }
        
        .date-selector {
            display: flex;
            gap: 12px;
            align-items: center;
            margin-bottom: 24px;
            padding: 16px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
        }
        
        .date-input {
            padding: 8px 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-family: 'DM Sans', sans-serif;
            font-size: 14px;
        }
        
        .date-input:focus {
            outline: none;
            border-color: var(--primary);
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .table-container {
                overflow-x: auto;
            }
            
            .data-table {
                min-width: 1000px;
            }
            
            .date-selector {
                flex-direction: column;
                align-items: stretch;
            }
            
            .action-buttons {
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
                        <h1>Expired Batches</h1>
                        <p>Manage expired inventory requiring immediate disposal</p>
                    </div>
                    <div>
                        <a href="${pageContext.request.contextPath}/batches/expiring" class="back-link" style="margin-right: 12px;">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                            Expiring Soon
                        </a>
                        <a href="${pageContext.request.contextPath}/batches" class="back-link">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M19 12H5M12 19l-7-7 7-7"/>
                            </svg>
                            All Batches
                        </a>
                    </div>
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
                
                <% if (totalBatches > 0) { %>
                    <div class="alert alert-warning">
                        <span>
                            <strong>Action Required:</strong> You have <%= totalBatches %> expired batch(es) with 
                            <%= totalExpiredStock %> units requiring immediate disposal. 
                            Total value at risk: $<%= String.format("%.2f", totalExpiredValue) %>
                        </span>
                    </div>
                <% } %>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon expired">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/>
                                    <path d="M12 9v4m0 4h.01"/>
                                </svg>
                            </div>
                            <div>
                                <div class="stat-title">Expired Batches</div>
                                <div class="stat-value"><%= totalBatches %></div>
                                <div class="stat-label">Requiring disposal</div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon stock">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                                </svg>
                            </div>
                            <div>
                                <div class="stat-title">Expired Units</div>
                                <div class="stat-value"><%= totalExpiredStock %></div>
                                <div class="stat-label">Units to be disposed</div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon value">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </div>
                            <div>
                                <div class="stat-title">Value at Risk</div>
                                <div class="stat-value">$<%= String.format("%.2f", totalExpiredValue) %></div>
                                <div class="stat-label">Total expired value</div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <% if (batches.isEmpty()) { %>
                    <div class="table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </div>
                            <h3>No Expired Batches Found</h3>
                            <p>Great! There are currently no expired batches in the system.</p>
                        </div>
                    </div>
                <% } else { %>
                    <div class="table-container">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Batch Details</th>
                                    <th>Item Information</th>
                                    <th>Expiration</th>
                                    <th>Stock</th>
                                    <th>Value</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> batchInfo : batches) {
                                    Batch batch = (Batch) batchInfo.get("batch");
                                    Item item = (Item) batchInfo.get("item");
                                    int currentStock = (Integer) batchInfo.get("currentStock");
                                    double batchValue = (Double) batchInfo.get("batchValue");
                                    int daysOverdue = (Integer) batchInfo.get("daysOverdue");
                                %>
                                <tr class="expired-row">
                                    <td>
                                        <div style="font-weight: 600; color: var(--text); margin-bottom: 4px;">
                                            <%= batch.getBatchNumber() %>
                                        </div>
                                        <div style="font-size: 12px; color: var(--text-muted);">
                                            Created: <%= batch.getManufacturingDate() != null ? dateFormat.format(batch.getManufacturingDate()) : "N/A" %>
                                        </div>
                                    </td>
                                    <td>
                                        <div style="font-weight: 500; margin-bottom: 4px;">
                                            <%= item.getItemName() %>
                                        </div>
                                        <div style="font-size: 12px; color: var(--text-muted);">
                                            <%= item.getUnit() %>
                                        </div>
                                    </td>
                                    <td>
                                        <div style="font-weight: 500; color: var(--error); margin-bottom: 4px;">
                                            <%= dateFormat.format(batch.getExpirationDate()) %>
                                        </div>
                                        <div style="font-size: 12px; color: var(--error);">
                                            <%= daysOverdue %> days overdue
                                        </div>
                                    </td>
                                    <td>
                                        <div style="font-weight: 500; margin-bottom: 4px;">
                                            <%= currentStock %> units
                                        </div>
                                        <div style="font-size: 12px; color: var(--text-muted);">
                                        </div>
                                    </td>
                                    <td>
                                        <div style="font-weight: 500; color: var(--text); margin-bottom: 4px;">
                                            $<%= String.format("%.2f", batchValue) %>
                                        </div>
                                        <div style="font-size: 12px; color: var(--text-muted);">
                                            @ $<%= String.format("%.2f", batch.getPurchasePrice()) %>/unit
                                        </div>
                                    </td>
                                    <td>
                                        <span class="status-badge status-expired">
                                            Expired
                                        </span>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="View Details">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                                    <circle cx="12" cy="12" r="3"/>
                                                </svg>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/stock/adjustments/add?batchID=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="Adjust Stock">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                                </svg>
                                            </a>
                                            <button onclick="confirmDisposal(<%= batch.getBatchID() %>, '<%= batch.getBatchNumber() %>', <%= currentStock %>)" 
                                                    class="btn-icon danger" title="Record Disposal">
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
                    
                    <div class="instructions-box">
                        <h4>
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M13 16h-1v-4h1m0-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                            Disposal Instructions & Compliance Guidelines
                        </h4>
                        <ul class="instructions-list">
                            <li>Remove expired batches from active inventory immediately to prevent accidental use</li>
                            <li>Document all disposal activities with proper disposal certificates for compliance</li>
                            <li>Follow pharmaceutical waste disposal regulations (OSHA, EPA, and local guidelines)</li>
                            <li>Update inventory records after disposal to maintain accurate stock levels</li>
                            <li>Analyze expired batches to identify patterns and prevent future losses</li>
                            <li>Consider implementing FIFO (First-In-First-Out) stock rotation system</li>
                        </ul>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        function confirmDisposal(batchID, batchNumber, currentStock) {
            const disposalForm = `
                <div style="padding: 20px; max-width: 500px;">
                    <h3 style="margin-bottom: 16px; color: var(--text);">Record Batch Disposal</h3>
                    <p style="color: var(--text-muted); margin-bottom: 20px; font-size: 14px;">
                        You are recording disposal for batch: <strong>${batchNumber}</strong><br>
                        Current stock to dispose: <strong>${currentStock} units</strong>
                    </p>
                    
                    <div style="margin-bottom: 20px;">
                        <label style="display: block; margin-bottom: 8px; font-weight: 600; color: var(--text);">
                            Disposal Date
                        </label>
                 
                            <fmt:formatDate value="${now}" pattern="yyyy-MM-dd" var="today" />

                            <input type="date" value="${today}">

                    </div>
                    
                    <div style="margin-bottom: 20px;">
                        <label style="display: block; margin-bottom: 8px; font-weight: 600; color: var(--text);">
                            Disposal Method
                        </label>
                        <select id="disposalMethod" style="width: 100%; padding: 10px; border: 1px solid var(--border); border-radius: 8px;">
                            <option value="destroyed">Destroyed</option>
                            <option value="incinerated">Incinerated</option>
                            <option value="returned">Returned to Supplier</option>
                            <option value="donated">Donated (if permitted)</option>
                            <option value="other">Other</option>
                        </select>
                    </div>
                    
                    <div style="margin-bottom: 20px;">
                        <label style="display: block; margin-bottom: 8px; font-weight: 600; color: var(--text);">
                            Disposal Notes
                        </label>
                        <textarea id="disposalNotes" rows="3" placeholder="Optional notes about the disposal process" 
                                  style="width: 100%; padding: 10px; border: 1px solid var(--border); border-radius: 8px; resize: vertical;"></textarea>
                    </div>
                    
                    <div style="display: flex; gap: 12px; justify-content: flex-end;">
                        <button onclick="cancelDisposal()" style="padding: 10px 20px; border: 1px solid var(--border); background: var(--surface); border-radius: 8px; cursor: pointer;">
                            Cancel
                        </button>
                        <button onclick="submitDisposal(${batchID}, ${currentStock})" 
                                style="padding: 10px 20px; background: var(--primary); color: white; border: none; border-radius: 8px; cursor: pointer;">
                            Record Disposal
                        </button>
                    </div>
                </div>
            `;
            
            // Create modal dialog
            const modal = document.createElement('div');
            modal.style.position = 'fixed';
            modal.style.top = '0';
            modal.style.left = '0';
            modal.style.width = '100%';
            modal.style.height = '100%';
            modal.style.backgroundColor = 'rgba(0, 0, 0, 0.5)';
            modal.style.display = 'flex';
            modal.style.alignItems = 'center';
            modal.style.justifyContent = 'center';
            modal.style.zIndex = '1000';
            modal.innerHTML = disposalForm;
            
            // Add close functionality
            modal.addEventListener('click', function(e) {
                if (e.target === modal) {
                    document.body.removeChild(modal);
                }
            });
            
            document.body.appendChild(modal);
            
            // Focus on the first input
            setTimeout(() => {
                document.getElementById('disposalDate').focus();
            }, 100);
        }
        
        function cancelDisposal() {
            const modal = document.querySelector('div[style*="position: fixed"]');
            if (modal) {
                document.body.removeChild(modal);
            }
        }
        
        function submitDisposal(batchID, currentStock) {
            const disposalDate = document.getElementById('disposalDate').value;
            const disposalMethod = document.getElementById('disposalMethod').value;
            const disposalNotes = document.getElementById('disposalNotes').value;
            
            if (!disposalDate) {
                alert('Please select a disposal date.');
                return;
            }
            
            // Create form for submission
            const form = document.createElement('form');
            form.method = 'POST';
            form.action = '${pageContext.request.contextPath}/batches';
            form.style.display = 'none';
            
            const actionInput = document.createElement('input');
            actionInput.type = 'hidden';
            actionInput.name = 'action';
            actionInput.value = 'dispose';
            
            const idInput = document.createElement('input');
            idInput.type = 'hidden';
            idInput.name = 'id';
            idInput.value = batchID;
            
            const dateInput = document.createElement('input');
            dateInput.type = 'hidden';
            dateInput.name = 'disposalDate';
            dateInput.value = disposalDate;
            
            const methodInput = document.createElement('input');
            methodInput.type = 'hidden';
            methodInput.name = 'disposalMethod';
            methodInput.value = disposalMethod;
            
            const notesInput = document.createElement('input');
            notesInput.type = 'hidden';
            notesInput.name = 'disposalNotes';
            notesInput.value = disposalNotes;
            
            const quantityInput = document.createElement('input');
            quantityInput.type = 'hidden';
            quantityInput.name = 'quantity';
            quantityInput.value = currentStock;
            
            form.appendChild(actionInput);
            form.appendChild(idInput);
            form.appendChild(dateInput);
            form.appendChild(methodInput);
            form.appendChild(notesInput);
            form.appendChild(quantityInput);
            document.body.appendChild(form);
            
            // Close modal
            cancelDisposal();
            
            // Show loading
            alert('Processing disposal... Please wait.');
            
            form.submit();
        }
        
        // Export functionality
        function exportExpiredData() {
            const exportForm = document.createElement('form');
            exportForm.method = 'POST';
            exportForm.action = '${pageContext.request.contextPath}/batches/expired';
            exportForm.style.display = 'none';
            
            const exportInput = document.createElement('input');
            exportInput.type = 'hidden';
            exportInput.name = 'export';
            exportInput.value = 'true';
            
            exportForm.appendChild(exportInput);
            document.body.appendChild(exportForm);
            exportForm.submit();
        }
        
        // Add export button to page
        document.addEventListener('DOMContentLoaded', function() {
            <% if (!batches.isEmpty()) { %>
                const actionsDiv = document.querySelector('.page-header div');
                const exportBtn = document.createElement('a');
                exportBtn.href = '#';
                exportBtn.className = 'back-link';
                exportBtn.style.marginRight = '12px';
                exportBtn.onclick = exportExpiredData;
                exportBtn.innerHTML = `
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M12 8v12m0 0l-3-3m3 3l3-3M4 4h16a2 2 0 012 2v12a2 2 0 01-2 2H4a2 2 0 01-2-2V6a2 2 0 012-2z"/>
                    </svg>
                    Export Report
                `;
                actionsDiv.insertBefore(exportBtn, actionsDiv.firstChild);
            <% } %>
        });
    </script>
</body>
</html>