<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>New Stock Entry - Pharmacy Management System</title>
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
        
        .content {
            padding: 2rem;
            max-width: 1000px;
        }
        
        .breadcrumb {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 1.5rem;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }
        
        .page-header {
            margin-bottom: 2rem;
        }
        
        .page-header h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }
        
        .page-header p {
            color: var(--text-muted);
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
            color: var(--error);
            border-left: 4px solid var(--error);
        }
        
        .form-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 1.5rem;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        .form-group.full-width {
            grid-column: 1 / -1;
        }
        
        .form-group label {
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--text);
            font-size: 0.9rem;
        }
        
        .form-group label .required {
            color: var(--error);
        }
        
        .form-group input,
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-size: 0.95rem;
            font-family: 'Manrope', sans-serif;
            transition: all 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .form-group textarea {
            resize: vertical;
            min-height: 100px;
        }
        
        .form-group small {
            margin-top: 0.25rem;
            color: var(--text-muted);
            font-size: 0.8rem;
        }
        
        .info-box {
            background: rgba(44, 95, 93, 0.05);
            border-left: 4px solid var(--primary);
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
        }
        
        .info-box strong {
            display: block;
            margin-bottom: 0.5rem;
            color: var(--primary-dark);
        }
        
        .form-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
            padding-top: 1.5rem;
            border-top: 1px solid var(--border);
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            font-size: 0.95rem;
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
            background: var(--border);
            color: var(--text);
        }
        
        .btn-secondary:hover {
            background: var(--text-muted);
            color: white;
        }
        
        @media (max-width: 1024px) {
            .main-content {
                margin-left: 200px;
            }
        }
        
        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }
            
            .content {
                padding: 1rem;
            }
            
            .form-grid {
                grid-template-columns: 1fr;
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
                    <h1>📥 Receive Stock</h1>
                    <p>Record incoming stock from suppliers</p>
                </div>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error">
                        ❌ <%= request.getAttribute("error") %>
                    </div>
                <% } %>
                
                <div class="info-box">
                    <strong>📝 Stock Entry Guidelines:</strong>
                    <ul style="margin-left: 1.5rem; margin-top: 0.5rem;">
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
                                <label for="unitPrice">Unit Price ($) <span class="required">*</span></label>
                                <input type="number" id="unitPrice" name="unitPrice" min="0.01" step="0.01" required 
                                       placeholder="0.00" onchange="calculateTotal()">
                                <small>Purchase price per unit</small>
                            </div>
                            
                            <div class="form-group full-width">
                                <label>Total Amount</label>
                                <input type="text" id="totalAmount" readonly 
                                       style="background: var(--background); font-weight: 600; font-size: 1.1rem;"
                                       placeholder="$0.00">
                                <small>Calculated: Quantity × Unit Price</small>
                            </div>
                            
                            <div class="form-group full-width">
                                <label for="notes">Notes (Optional)</label>
                                <textarea id="notes" name="notes" placeholder="Any additional notes about this stock entry..."></textarea>
                            </div>
                        </div>
                        
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/stock/entries" class="btn btn-secondary">
                                ← Cancel
                            </a>
                            <button type="submit" class="btn btn-primary">
                                ✅ Receive Stock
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
            
            document.getElementById('totalAmount').value = '$' + total.toFixed(2);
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
