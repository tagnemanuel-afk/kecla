<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<%
    List<Item> items = (List<Item>) request.getAttribute("items");
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
    
    // Preserve form data on error
    Integer itemID = (Integer) request.getAttribute("itemID");
    String batchNumber = (String) request.getAttribute("batchNumber");
    java.sql.Date manufacturingDate = (java.sql.Date) request.getAttribute("manufacturingDate");
    java.sql.Date expirationDate = (java.sql.Date) request.getAttribute("expirationDate");
    Integer initialQuantity = (Integer) request.getAttribute("initialQuantity");
    Double purchasePrice = (Double) request.getAttribute("purchasePrice");
    String storageConditions = (String) request.getAttribute("storageConditions");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add New Batch - Stock Management System</title>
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
        
        .alert-info {
            background: rgba(44, 95, 93, 0.05);
            color: var(--primary);
            border-color: rgba(44, 95, 93, 0.2);
        }
        
        .alert-info:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%232C5F5D"><path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd"/></svg>');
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
        
        .guidelines-box {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .guidelines-box h4 {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .guidelines-list {
            margin: 0;
            padding-left: 20px;
            color: var(--text-muted);
            font-size: 13px;
        }
        
        .guidelines-list li {
            margin-bottom: 6px;
        }
        
        .batch-summary {
            background: linear-gradient(135deg, rgba(44, 95, 93, 0.03) 0%, rgba(58, 123, 120, 0.03) 100%);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-top: 24px;
        }
        
        .batch-summary h4 {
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
                        <h1>Add New Batch</h1>
                        <p>Register a new product batch with expiration tracking</p>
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
                
                <div class="guidelines-box">
                    <h4>
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M13 16h-1v-4h1m0-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                        </svg>
                        Batch Information Guidelines
                    </h4>
                    <ul class="guidelines-list">
                        <li>Batch number must be 3-100 alphanumeric characters and dashes only</li>
                        <li>Manufacturing date must be before expiration date</li>
                        <li>Expiration date must be in the future</li>
                        <li>System will automatically track expiration and generate alerts</li>
                        <li>Initial quantity will be immediately added to inventory</li>
                    </ul>
                </div>
                
                <form action="${pageContext.request.contextPath}/batches/add" method="post" id="batchForm">
                    <input type="hidden" name="action" value="create">
                    
                    <div class="form-container">
                        <div class="form-header">
                            <h2>Batch Details</h2>
                            <p>Enter complete batch information for proper inventory tracking</p>
                        </div>
                        
                        <div class="form-group">
                            <label for="itemID" class="form-label">
                                Product Item
                                <span class="required">*</span>
                            </label>
                            <select id="itemID" name="itemID" class="form-select" required>
                                <option value="">-- Select Product Item --</option>
                                <% 
                                    if (items != null) {
                                        for (Item item : items) { 
                                            boolean selected = (itemID != null && itemID == item.getItemID());
                                %>
                                    <option value="<%= item.getItemID() %>" <%= selected ? "selected" : "" %>>
                                        <%= item.getItemName() %> (<%= item.getUnit() %>) - 
                                    </option>
                                <% 
                                        }
                                    } 
                                %>
                            </select>
                            <div class="form-help">Select the product item this batch belongs to</div>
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
                                value="<%= batchNumber != null ? batchNumber : "" %>"
                                required
                                pattern="[A-Za-z0-9-]{3,100}"
                                title="3-100 alphanumeric characters and dashes only"
                                placeholder="e.g., BATCH-2024-001"
                                maxlength="100"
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
                                    value="<%= manufacturingDate != null ? manufacturingDate.toString() : "" %>"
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
                                    value="<%= expirationDate != null ? expirationDate.toString() : "" %>"
                                    required
                                >
                                <div class="form-help">Date when this batch will expire</div>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="initialQuantity" class="form-label">
                                    Initial Quantity
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="number" 
                                    id="initialQuantity" 
                                    name="initialQuantity" 
                                    class="form-input" 
                                    value="<%= initialQuantity != null ? initialQuantity : "" %>"
                                    required
                                    min="1"
                                    step="1"
                                    placeholder="0"
                                >
                                <div class="form-help">Starting quantity for this batch (minimum 1 unit)</div>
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
                                        value="<%= purchasePrice != null ? purchasePrice : "" %>"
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
                            ><%= storageConditions != null ? storageConditions : "" %></textarea>
                            <div class="form-help">Optional storage requirements for this batch (maximum 500 characters)</div>
                        </div>
                        
                        <div class="batch-summary" id="batchSummary" style="display: none;">
                            <h4>Batch Summary</h4>
                            <div class="summary-grid">
                                <div class="summary-item">
                                    <div class="summary-label">Days to Expiry</div>
                                    <div class="summary-value" id="daysToExpiry">--</div>
                                </div>
                                <div class="summary-item">
                                    <div class="summary-label">Total Batch Value</div>
                                    <div class="summary-value" id="totalValue">--</div>
                                </div>
                                <div class="summary-item">
                                    <div class="summary-label">Expiry Status</div>
                                    <div class="summary-value" id="expiryStatus">--</div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4"/>
                                    </svg>
                                </span>
                                <span>Create Batch</span>
                            </button>
                            
                            <a href="${pageContext.request.contextPath}/batches" class="btn btn-secondary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M6 18L18 6M6 6l12 12"/>
                                    </svg>
                                </span>
                                <span>Cancel</span>
                            </a>
                        </div>
                    </div>
                </form>
            </div>
        </main>
    </div>
    
    <script>
        // Set date limits
        const today = new Date().toISOString().split('T')[0];
        const tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate() + 1);
        const tomorrowStr = tomorrow.toISOString().split('T')[0];
        
        document.getElementById('manufacturingDate').max = today;
        document.getElementById('expirationDate').min = tomorrowStr;
        
        // Form validation
        document.getElementById('batchForm').addEventListener('submit', function(e) {
            const manufacturingDate = document.getElementById('manufacturingDate').value;
            const expirationDate = document.getElementById('expirationDate').value;
            const initialQuantity = document.getElementById('initialQuantity').value;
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
            
            if (parseInt(initialQuantity) < 1) {
                e.preventDefault();
                alert('Error: Initial quantity must be at least 1 unit.');
                document.getElementById('initialQuantity').focus();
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
            submitBtn.innerHTML = '<span>Creating Batch...</span>';
            
            // Revert button text after 5 seconds if still disabled
            setTimeout(() => {
                if (submitBtn.disabled) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = originalText;
                }
            }, 5000);
        });
        
        // Real-time batch summary calculation
        function updateBatchSummary() {
            const manufacturingDate = document.getElementById('manufacturingDate').value;
            const expirationDate = document.getElementById('expirationDate').value;
            const quantity = document.getElementById('initialQuantity').value;
            const price = document.getElementById('purchasePrice').value;
            
            const summaryEl = document.getElementById('batchSummary');
            
            if (manufacturingDate && expirationDate && quantity && price) {
                summaryEl.style.display = 'block';
                
                // Calculate days to expiry
                const expDate = new Date(expirationDate);
                const today = new Date();
                const timeDiff = expDate.getTime() - today.getTime();
                const daysToExpiry = Math.ceil(timeDiff / (1000 * 3600 * 24));
                
                document.getElementById('daysToExpiry').textContent = `${daysToExpiry} days`;
                
                // Calculate total value
                const totalValue = parseFloat(quantity) * parseFloat(price);
                document.getElementById('totalValue').textContent = `$${totalValue.toFixed(2)}`;
                
                // Set expiry status
                let statusText = '';
                let statusColor = '';
                
                if (daysToExpiry < 0) {
                    statusText = 'Expired';
                    statusColor = 'var(--error)';
                } else if (daysToExpiry <= 30) {
                    statusText = 'Expiring Soon';
                    statusColor = 'var(--warning)';
                } else if (daysToExpiry <= 90) {
                    statusText = 'Expires in 3 Months';
                    statusColor = 'var(--text-muted)';
                } else {
                    statusText = 'Valid';
                    statusColor = 'var(--success)';
                }
                
                document.getElementById('expiryStatus').textContent = statusText;
                document.getElementById('expiryStatus').style.color = statusColor;
            } else {
                summaryEl.style.display = 'none';
            }
        }
        
        // Add event listeners for real-time updates
        ['manufacturingDate', 'expirationDate', 'initialQuantity', 'purchasePrice'].forEach(id => {
            document.getElementById(id).addEventListener('input', updateBatchSummary);
        });
        
        // Initial summary update if values exist
        window.addEventListener('DOMContentLoaded', updateBatchSummary);
        
        // Track form changes for unsaved changes warning
        let formChanged = false;
        const originalFormData = new FormData(document.getElementById('batchForm'));
        
        document.querySelectorAll('#batchForm input, #batchForm select, #batchForm textarea').forEach(element => {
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