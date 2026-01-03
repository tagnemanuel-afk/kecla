<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<%
    Map<String, Object> batchDetails = (Map<String, Object>) request.getAttribute("batchDetails");
    List<Item> items = (List<Item>) request.getAttribute("items");
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
    
    Batch batch = batchDetails != null ? (Batch) batchDetails.get("batch") : null;
    Item currentItem = batchDetails != null ? (Item) batchDetails.get("item") : null;
    Integer currentStock = batchDetails != null ? (Integer) batchDetails.get("currentStock") : 0;
    double TotalPrice = currentStock* currentItem.getUnitPrice();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Batch - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1000px;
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
        
        .form-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 40px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .form-header {
            margin-bottom: 32px;
            padding-bottom: 24px;
            border-bottom: 1px solid var(--border);
        }
        
        .form-header h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 24px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .form-header p {
            color: var(--text-muted);
            font-size: 15px;
        }
        
        .batch-info-card {
            background: linear-gradient(135deg, rgba(44, 95, 93, 0.03) 0%, rgba(58, 123, 120, 0.03) 100%);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 32px;
        }
        
        .batch-info-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .batch-info-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
        }
        
        .batch-status {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-expired {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .status-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-valid {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
        }
        
        .info-item {
            font-size: 13px;
        }
        
        .info-label {
            color: var(--text-muted);
            margin-bottom: 4px;
        }
        
        .info-value {
            color: var(--text);
            font-weight: 500;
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
        
        .form-row {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 24px;
            margin-bottom: 24px;
        }
        
        .form-group {
            margin-bottom: 24px;
        }
        
        .form-group.full-width {
            grid-column: 1 / -1;
        }
        
        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .form-label .required {
            color: var(--error);
            margin-left: 2px;
        }
        
        .form-input,
        .form-select,
        .form-textarea {
            width: 100%;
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
        
        .form-input:focus,
        .form-select:focus,
        .form-textarea:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .form-input:disabled,
        .form-select:disabled {
            background: rgba(0, 0, 0, 0.02);
            cursor: not-allowed;
            opacity: 0.7;
        }
        
        .form-textarea {
            min-height: 100px;
            resize: vertical;
            line-height: 1.5;
        }
        
        .form-help {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 6px;
        }
        
        .update-summary {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-top: 24px;
        }
        
        .update-summary h4 {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 12px;
        }
        
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }
        
        .summary-item {
            font-size: 13px;
        }
        
        .summary-label {
            color: var(--text-muted);
            margin-bottom: 4px;
        }
        
        .summary-value {
            color: var(--text);
            font-weight: 500;
        }
        
        .form-actions {
            display: flex;
            gap: 12px;
            margin-top: 40px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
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
        
        @media (max-width: 768px) {
            .form-row {
                grid-template-columns: 1fr;
            }
            
            .form-container {
                padding: 24px;
            }
            
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .info-grid,
            .summary-grid {
                grid-template-columns: 1fr;
            }
            
            .form-actions {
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
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Edit Batch</h1>
                        <p>Update batch information and tracking details</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Batches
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
                
                <% if (batch == null) { %>
                    <div class="alert alert-error">
                        <span>Batch not found or you don't have permission to edit it.</span>
                    </div>
                    <div class="form-actions">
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
                    <% 
                        boolean isExpired = batch.isExpired();
                        int daysUntilExpiration = batch.getDaysUntilExpiration();
                        String statusClass = "";
                        String statusText = "";
                        
                        if (isExpired) {
                            statusClass = "status-expired";
                            statusText = "Expired";
                        } else if (daysUntilExpiration <= 30) {
                            statusClass = "status-warning";
                            statusText = "Expiring Soon";
                        } else {
                            statusClass = "status-valid";
                            statusText = "Valid";
                        }
                    %>
                    
                    <div class="batch-info-card">
                        <div class="batch-info-header">
                            <div class="batch-info-title">Batch Information</div>
                            <div class="batch-status <%= statusClass %>">
                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="12" cy="12" r="10"/>
                                </svg>
                                <%= statusText %>
                            </div>
                        </div>
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Batch ID</div>
                                <div class="info-value"><%= batch.getBatchID() %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Product Item</div>
                                <div class="info-value">
                                    <%= currentItem != null ? currentItem.getItemName() : "N/A" %>
                                    <% if (currentItem != null && currentItem.getUnit() != null) { %>
                                        <span style="color: var(--text-muted);"> (<%= currentItem.getUnit() %>)</span>
                                    <% } %>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Current Stock</div>
                                <div class="info-value"><%= currentStock %> units</div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Days Until Expiration</div>
                              <div class="info-value"
     style="color: ${isExpired
        ? 'var(--error)'
        : daysUntilExpiration <= 30
            ? 'var(--warning)'
            : 'var(--success)'
     };">
    ${daysUntilExpiration} days
</div>

                            </div>
                        </div>
                    </div>
                    
                    <% if (isExpired) { %>
                        <div class="alert alert-warning">
                            <span>This batch has expired. Consider removing it from active inventory or adjusting stock levels.</span>
                        </div>
                    <% } %>
                    
                    <form action="${pageContext.request.contextPath}/batches/edit" method="post" id="batchForm">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="batchID" value="<%= batch.getBatchID() %>">
                        
                        <div class="form-container">
                            <div class="form-header">
                                <h2>Update Batch Details</h2>
                                <p>Modify batch information as needed. Note that item cannot be changed after creation.</p>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">
                                    Product Item
                                </label>
                                <input 
                                    type="text" 
                                    class="form-input" 
                                    value="<%= currentItem != null ? currentItem.getItemName() : "N/A" %>"
                                    disabled
                                >
                                <div class="form-help">Item cannot be changed after batch creation</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="batchNumber" class="form-label">
                                    Batch Number
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="text" 
                                    id="batchNumber" 
                                    name="batchNumber" 
                                    class="form-input" 
                                    value="<%= batch.getBatchNumber() %>"
                                    required
                                    pattern="[A-Za-z0-9-]{3,100}"
                                    title="3-100 alphanumeric characters and dashes only"
                                    maxlength="100"
                                    placeholder="e.g., BATCH-2024-001"
                                >
                                <div class="form-help">Unique identifier for this batch (3-100 characters, alphanumeric and dashes only)</div>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="manufacturingDate" class="form-label">
                                        Manufacturing Date
                                        <span class="required">*</span>
                                    </label>
                                    <input 
                                        type="date" 
                                        id="manufacturingDate" 
                                        name="manufacturingDate" 
                                        class="form-input" 
                                        value="<%= batch.getManufacturingDate() %>"
                                        required
                                    >
                                    <div class="form-help">Date when this batch was manufactured</div>
                                </div>
                                
                                <div class="form-group">
                                    <label for="expirationDate" class="form-label">
                                        Expiration Date
                                        <span class="required">*</span>
                                    </label>
                                    <input 
                                        type="date" 
                                        id="expirationDate" 
                                        name="expirationDate" 
                                        class="form-input" 
                                        value="<%= batch.getExpirationDate() %>"
                                        required
                                    >
                                    <div class="form-help">Date when this batch will expire</div>
                                </div>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="quantity" class="form-label">
                                        Initial Quantity
                                        <span class="required">*</span>
                                    </label>
                                    <input 
                                        type="number" 
                                        id="quantity" 
                                        name="quantity" 
                                        class="form-input" 
                                        value="<%= batch.getQuantity() %>"
                                        required
                                        min="1"
                                        step="1"
                                    >
                                    <div class="form-help">Original quantity for this batch (minimum 1 unit)</div>
                                </div>
                                
                                <div class="form-group">
                                    <label for="purchasePrice" class="form-label">
                                        Purchase Price per Unit
                                        <span class="required">*</span>
                                    </label>
                                    <div style="position: relative;">
                                        <span style="position: absolute; left: 12px; top: 50%; transform: translateY(-50%); color: var(--text-muted);">$</span>
                                        <input 
                                            type="number" 
                                            id="purchasePrice" 
                                            name="purchasePrice" 
                                            class="form-input" 
                                            style="padding-left: 30px;"
                                            value="<%= batch.getPurchasePrice() %>"
                                            required
                                            min="0.01"
                                            step="0.01"
                                            placeholder="0.00"
                                        >
                                    </div>
                                    <div class="form-help">Cost per unit for this batch (in USD)</div>
                                </div>
                            </div>
                            
                            <div class="form-group">
                                <label for="storageConditions" class="form-label">
                                    Storage Conditions
                                </label>
                                <textarea 
                                    id="storageConditions" 
                                    name="storageConditions" 
                                    class="form-textarea" 
                                    maxlength="500" 
                                    placeholder="e.g., Store in a cool, dry place at 15-25°C. Protect from direct light and moisture."
                                ><%= batch.getStorageConditions() != null ? batch.getStorageConditions() : "" %></textarea>
                                <div class="form-help">Optional storage requirements for this batch (maximum 500 characters)</div>
                            </div>
                            
                            <div class="update-summary" id="updateSummary">
                                <h4>Update Preview</h4>
                                <div class="summary-grid">
                                    <div class="summary-item">
                                        <div class="summary-label">New Days to Expiry</div>
                                        <div class="summary-value" id="newDaysToExpiry">--</div>
                                    </div>
                                    <div class="summary-item">
                                        <div class="summary-label">Total Batch Value</div>
                                        <div class="summary-value" id="newTotalValue">--</div>
                                    </div>
                                    <div class="summary-item">
                                        <div class="summary-label">Updated Status</div>
                                        <div class="summary-value" id="updatedStatus">--</div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="form-actions">
                                <button type="submit" class="btn btn-primary">
                                    <span class="btn-icon">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M5 13l4 4L19 7"/>
                                        </svg>
                                    </span>
                                    <span>Save Changes</span>
                                </button>
                                
                                <a href="${pageContext.request.contextPath}/batches" class="btn btn-secondary">
                                    <span class="btn-icon">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M6 18L18 6M6 6l12 12"/>
                                        </svg>
                                    </span>
                                    <span>Cancel</span>
                                </a>
                                
                                <button type="button" class="btn btn-danger" onclick="confirmDelete()">
                                    <span class="btn-icon">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M3 6h18M19 6v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"/>
                                        </svg>
                                    </span>
                                    <span>Delete Batch</span>
                                </button>
                            </div>
                        </div>
                    </form>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Form validation
        document.getElementById('batchForm').addEventListener('submit', function(e) {
            const manufacturingDate = document.getElementById('manufacturingDate').value;
            const expirationDate = document.getElementById('expirationDate').value;
            const quantity = document.getElementById('quantity').value;
            const purchasePrice = document.getElementById('purchasePrice').value;
            
            if (!manufacturingDate || !expirationDate) {
                e.preventDefault();
                alert('Error: Please select both manufacturing and expiration dates.');
                return false;
            }
            
            if (new Date(manufacturingDate) >= new Date(expirationDate)) {
                e.preventDefault();
                alert('Error: Manufacturing date must be before expiration date.');
                document.getElementById('manufacturingDate').focus();
                return false;
            }
            
            if (parseInt(quantity) < 1) {
                e.preventDefault();
                alert('Error: Quantity must be at least 1 unit.');
                document.getElementById('quantity').focus();
                return false;
            }
            
            if (parseFloat(purchasePrice) <= 0) {
                e.preventDefault();
                alert('Error: Purchase price must be greater than 0.');
                document.getElementById('purchasePrice').focus();
                return false;
            }
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<span>Saving Changes...</span>';
            
            // Revert button text after 5 seconds if still disabled
            setTimeout(() => {
                if (submitBtn.disabled) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = originalText;
                }
            }, 5000);
        });
        
        // Delete confirmation
        function confirmDelete() {
            if (confirm('Are you sure you want to delete this batch?\n\nThis will permanently remove all batch information. Stock adjustments may be required for inventory accuracy.')) {
                window.location.href = '${pageContext.request.contextPath}/batches/edit?action=delete&batchID=<%= batch.getBatchID() %>';
            }
        }
        
        // Real-time update preview
        function updatePreview() {
            const manufacturingDate = document.getElementById('manufacturingDate').value;
            const expirationDate = document.getElementById('expirationDate').value;
            const quantity = document.getElementById('quantity').value;
            const price = document.getElementById('purchasePrice').value;
            
            if (manufacturingDate && expirationDate && quantity && price) {
                document.getElementById('updateSummary').style.display = 'block';
                
                // Calculate new days to expiry
                const expDate = new Date(expirationDate);
                const today = new Date();
                const timeDiff = expDate.getTime() - today.getTime();
                const daysToExpiry = Math.ceil(timeDiff / (1000 * 3600 * 24));
                
                document.getElementById('newDaysToExpiry').textContent = `${daysToExpiry} days`;
                document.getElementById('newDaysToExpiry').style.color = 
                    daysToExpiry < 0 ? 'var(--error)' : 
                    (daysToExpiry <= 30 ? 'var(--warning)' : 'var(--success)');
                
                // Calculate total value
                const totalValue = parseFloat(quantity) * parseFloat(price);
                document.getElementById('newTotalValue').textContent = `$${totalValue.toFixed(2)}`;
                
                // Set updated status
                let statusText = '';
                let statusColor = '';
                
                if (daysToExpiry < 0) {
                    statusText = 'Expired';
                    statusColor = 'var(--error)';
                } else if (daysToExpiry <= 30) {
                    statusText = 'Expiring Soon';
                    statusColor = 'var(--warning)';
                } else if (daysToExpiry <= 90) {
                    statusText = 'Valid (3 Months)';
                    statusColor = 'var(--text-muted)';
                } else {
                    statusText = 'Valid';
                    statusColor = 'var(--success)';
                }
                
                document.getElementById('updatedStatus').textContent = statusText;
                document.getElementById('updatedStatus').style.color = statusColor;
            } else {
                document.getElementById('updateSummary').style.display = 'none';
            }
        }
        
        // Add event listeners for real-time updates
        ['manufacturingDate', 'expirationDate', 'quantity', 'purchasePrice'].forEach(id => {
            const element = document.getElementById(id);
            if (element) {
                element.addEventListener('input', updatePreview);
                element.addEventListener('change', updatePreview);
            }
        });
        
        // Initial preview update
        window.addEventListener('DOMContentLoaded', updatePreview);
        
        // Track form changes for unsaved changes warning
        let formChanged = false;
        const originalFormData = new FormData(document.getElementById('batchForm'));
        
        document.querySelectorAll('#batchForm input, #batchForm textarea').forEach(element => {
            element.addEventListener('change', () => {
                formChanged = true;
            });
            
            element.addEventListener('input', () => {
                formChanged = true;
            });
        });
        
        // Warn user if they try to leave with unsaved changes
        window.addEventListener('beforeunload', function(e) {
            if (formChanged) {
                e.preventDefault();
                e.returnValue = 'You have unsaved changes. Are you sure you want to leave?';
            }
        });
        
        // Reset formChanged flag when form is submitted
        document.getElementById('batchForm').addEventListener('submit', function() {
            formChanged = false;
        });
    </script>
</body>
</html>