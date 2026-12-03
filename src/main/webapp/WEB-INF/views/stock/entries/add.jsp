<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>New Stock Entry - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../../common/styles.css" %>
        
        .content {
            padding: 32px 40px;
        }
        
        .breadcrumb {
            color: var(--text-muted);
            font-size: 14px;
            margin-bottom: 24px;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
        }
        
        .breadcrumb a:hover {
            text-decoration: underline;
        }
        
        .breadcrumb span {
            color: var(--text-muted);
        }
        
        .page-header {
            margin-bottom: 32px;
        }
        
        .page-header h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 36px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .page-header p {
            color: var(--text-muted);
            font-size: 15px;
        }
        
        .form-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 32px;
        }
        
        .info-box {
            background: rgba(44, 95, 93, 0.05);
            border: 1px solid rgba(44, 95, 93, 0.2);
            border-left: 4px solid var(--primary);
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 24px;
        }
        
        .info-box strong {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: var(--primary);
            margin-bottom: 12px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .info-box ul {
            margin-left: 20px;
            margin-top: 8px;
        }
        
        .info-box li {
            font-size: 14px;
            color: var(--text);
            margin-bottom: 6px;
            line-height: 1.5;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 24px;
            margin-bottom: 24px;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        
        .form-group.full-width {
            grid-column: span 2;
        }
        
        .form-group label {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .form-group label .required {
            color: var(--error);
        }
        
        .form-group input,
        .form-group select,
        .form-group textarea {
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: white;
            transition: all 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.08);
        }
        
        .form-group textarea {
            resize: vertical;
            min-height: 100px;
            line-height: 1.5;
        }
        
        .form-group small {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 4px;
        }
        
        .total-amount-display {
            background: rgba(44, 95, 93, 0.03);
            border: 2px solid var(--primary);
            border-radius: 8px;
            padding: 12px 16px;
            font-size: 16px;
            font-weight: 600;
            font-family: 'DM Sans', monospace;
            color: var(--primary);
            text-align: right;
        }
        
        .form-actions {
            display: flex;
            gap: 16px;
            justify-content: flex-end;
            margin-top: 32px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
        }
        
        .alert {
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }
        
        @media (max-width: 768px) {
            .content {
                padding: 20px;
            }
            
            .form-grid {
                grid-template-columns: 1fr;
            }
            
            .form-group.full-width {
                grid-column: span 1;
            }
            
            .form-actions {
                flex-direction: column-reverse;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/stock">Stock</a> / 
                    <a href="${pageContext.request.contextPath}/stock/entries">Entries</a> / 
                    <span>New Entry</span>
                </div>
                
                <div class="page-header">
                    <h1>Receive Stock</h1>
                    <p>Record incoming stock from suppliers</p>
                </div>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error">
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>
                
                <div class="info-box">
                    <strong>Stock Entry Guidelines</strong>
                    <ul>
                        <li>Select the correct item and batch number</li>
                        <li>Verify expiration date before receiving</li>
                        <li>Double-check quantities and unit prices</li>
                        <li>Choose the storage location carefully</li>
                    </ul>
                </div>
                
                <div class="form-card">
                    <form method="post" action="${pageContext.request.contextPath}/stock/entries/add" id="entryForm">
                        <input type="hidden" name="action" value="createEntry">
                        
                        <div class="form-grid">
                            <div class="form-group">
                                <label for="supplierID">Supplier <span class="required">*</span></label>
                                <select id="supplierID" name="supplierID" required>
                                    <option value="">Select Supplier</option>
                                    <!-- This should be populated from Supplier table -->
                                    <option value="1">Supplier 1</option>
                                    <option value="2">Supplier 2</option>
                                </select>
                                <small>Select the supplier for this stock</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="itemID">Item <span class="required">*</span></label>
                                <select id="itemID" name="itemID" required onchange="loadBatches()">
                                    <option value="">Select Item</option>
                                    <%
                                        List<Item> items = (List<Item>) request.getAttribute("items");
                                        if (items != null) {
                                            for (Item item : items) {
                                    %>
                                        <option value="<%= item.getItemID() %>"><%= item.getItemName() %></option>
                                    <%
                                            }
                                        }
                                    %>
                                </select>
                                <small>Select the item being received</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="batchID">Batch Number <span class="required">*</span></label>
                                <select id="batchID" name="batchID" required>
                                    <option value="">Select Item First</option>
                                </select>
                                <small>Select the batch number</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="locationID">Storage Location <span class="required">*</span></label>
                                <select id="locationID" name="locationID" required>
                                    <option value="">Select Location</option>
                                    <%
                                        List<Location> locations = (List<Location>) request.getAttribute("locations");
                                        if (locations != null) {
                                            for (Location location : locations) {
                                    %>
                                        <option value="<%= location.getLocationID() %>">
                                            <%= location.getLocationName() %> (<%= location.getLocationType() %>)
                                        </option>
                                    <%
                                            }
                                        }
                                    %>
                                </select>
                                <small>Where will this stock be stored?</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="quantity">Quantity <span class="required">*</span></label>
                                <input type="number" id="quantity" name="quantity" min="1" required 
                                       placeholder="Enter quantity" onchange="calculateTotal()">
                                <small>Number of units received</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="unitPrice">Unit Price <span class="required">*</span></label>
                                <input type="number" id="unitPrice" name="unitPrice" min="0.01" step="0.01" required 
                                       placeholder="0.00" onchange="calculateTotal()">
                                <small>Purchase price per unit</small>
                            </div>
                            
                            <div class="form-group full-width">
                                <label>Total Amount</label>
                                <div class="total-amount-display" id="totalAmount">
                                    $0.00
                                </div>
                                <small>Calculated: Quantity × Unit Price</small>
                            </div>
                            
                            <div class="form-group full-width">
                                <label for="notes">Notes (Optional)</label>
                                <textarea id="notes" name="notes" placeholder="Any additional notes about this stock entry..."></textarea>
                            </div>
                        </div>
                        
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/stock/entries" class="btn btn-secondary">
                                Cancel
                            </a>
                            <button type="submit" class="btn btn-primary">
                                Receive Stock
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        function calculateTotal() {
            const quantity = parseFloat(document.getElementById('quantity').value) || 0;
            const unitPrice = parseFloat(document.getElementById('unitPrice').value) || 0;
            const total = quantity * unitPrice;
            
            document.getElementById('totalAmount').textContent = '$' + total.toFixed(2);
        }
        
        function loadBatches() {
            const itemID = document.getElementById('itemID').value;
            const batchSelect = document.getElementById('batchID');
            
            if (!itemID) {
                batchSelect.innerHTML = '<option value="">Select Item First</option>';
                return;
            }
            
            // In a real implementation, this would make an AJAX call to get batches for the selected item
            // For now, we'll just show a placeholder
            batchSelect.innerHTML = '<option value="">Loading batches...</option>';
            
            // Simulate API call
            setTimeout(() => {
                batchSelect.innerHTML = `
                    <option value="">Select Batch</option>
                    <option value="1">BATCH-001 (Exp: 2025-12-31)</option>
                    <option value="2">BATCH-002 (Exp: 2026-01-15)</option>
                `;
            }, 500);
        }
        
        // Form validation
        document.getElementById('entryForm').addEventListener('submit', function(e) {
            const quantity = parseInt(document.getElementById('quantity').value);
            const unitPrice = parseFloat(document.getElementById('unitPrice').value);
            
            if (quantity <= 0) {
                e.preventDefault();
                alert('Quantity must be greater than 0');
                return false;
            }
            
            if (unitPrice <= 0) {
                e.preventDefault();
                alert('Unit price must be greater than 0');
                return false;
            }
            
            return confirm('Confirm stock entry?\n\nQuantity: ' + quantity + '\nUnit Price: $' + unitPrice.toFixed(2) + '\nTotal: $' + (quantity * unitPrice).toFixed(2));
        });
    </script>
</body>
</html>