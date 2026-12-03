<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Supplier, model.Item, java.util.*" %>
<%
    // Handle the Map from servlet
    Object suppliersObj = request.getAttribute("suppliers");
    List<Supplier> supplierList = new ArrayList<>();
    
    if (suppliersObj instanceof Map) {
        Map<?, ?> suppliersMap = (Map<?, ?>) suppliersObj;
        // Extract the list of suppliers from the "suppliers" key
        Object suppliersListObj = suppliersMap.get("suppliers");
        if (suppliersListObj instanceof List) {
            supplierList = (List<Supplier>) suppliersListObj;
        }
    }
    
    List<Item> items = (List<Item>) request.getAttribute("items");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Purchase Order - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .form-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .form-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
        }
        
        .form-header {
            margin-bottom: 32px;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--border);
        }
        
        .form-title {
            font-size: 24px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .form-subtitle {
            color: var(--text-muted);
            font-size: 14px;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 32px;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        
        .form-group.full-width {
            grid-column: span 2;
        }
        
        .form-label {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .form-label.required:after {
            content: " *";
            color: var(--error);
        }
        
        .form-input, .form-select, .form-textarea {
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: white;
            transition: all 0.3s ease;
        }
        
        .form-input:focus, .form-select:focus, .form-textarea:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.08);
        }
        
        .form-textarea {
            min-height: 100px;
            resize: vertical;
        }
        
        .form-hint {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 4px;
        }
        
        /* Items Table Styles */
        .items-section {
            margin-top: 32px;
        }
        
        .items-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 16px;
        }
        
        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
        }
        
        .items-table-container {
            overflow-x: auto;
            border: 1px solid var(--border);
            border-radius: 12px;
        }
        
        .items-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }
        
        .items-table th {
            padding: 16px;
            text-align: left;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .items-table td {
            padding: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        .item-input {
            padding: 10px 12px;
            border: 2px solid var(--border);
            border-radius: 6px;
            font-size: 14px;
            width: 100%;
            box-sizing: border-box;
        }
        
        .item-input:focus {
            border-color: var(--primary);
            outline: none;
        }
        
        .remove-item-btn {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border: none;
            border-radius: 6px;
            padding: 8px 12px;
            cursor: pointer;
            font-size: 13px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .remove-item-btn:hover {
            background: var(--error);
            color: white;
        }
        
        .add-item-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
            border: none;
            border-radius: 8px;
            padding: 10px 16px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            transition: all 0.3s ease;
            margin-top: 16px;
        }
        
        .add-item-btn:hover {
            background: var(--primary);
            color: white;
        }
        
        .order-summary {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
            margin-top: 32px;
        }
        
        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }
        
        .summary-label {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .summary-value {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            font-family: 'DM Sans', monospace;
        }
        
        .summary-total {
            border-top: 2px solid var(--border);
            padding-top: 16px;
            margin-top: 16px;
            font-size: 20px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 16px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
            margin-top: 32px;
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            border: 1px solid rgba(220, 38, 38, 0.2);
            font-size: 14px;
        }
        
        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            color: #059669;
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            border: 1px solid rgba(5, 150, 105, 0.2);
            font-size: 14px;
        }
        
        .empty-items {
            text-align: center;
            padding: 40px;
            color: var(--text-muted);
            font-style: italic;
        }
        
        .hidden-inputs {
            display: none;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="form-container">
                <div class="form-card">
                    <div class="form-header">
                        <h1 class="form-title">Create Purchase Order</h1>
                        <p class="form-subtitle">Add items from supplier to create a new purchase order</p>
                    </div>
                    
                    <% if (request.getAttribute("error") != null) { %>
                        <div class="alert-error">
                            <%= request.getAttribute("error") %>
                        </div>
                    <% } %>
                    
                    <% if (request.getAttribute("success") != null) { %>
                        <div class="alert-success">
                            <%= request.getAttribute("success") %>
                        </div>
                    <% } %>
                    
                    <form method="post" action="${pageContext.request.contextPath}/purchase-orders/create" id="purchaseOrderForm">
                        <div class="form-grid">
                            <div class="form-group">
                                <label class="form-label required">Supplier</label>
                                <select name="supplierID" id="supplierID" class="form-select" required>
                                    <option value="">Select Supplier</option>
                                    <%
                                        if (supplierList != null && !supplierList.isEmpty()) {
                                            for (Supplier supplier : supplierList) {
                                    %>
                                        <option value="<%= supplier.getSupplierID() %>">
                                            <%= supplier.getSupplierName() %>
                                            <% if (supplier.getContactPerson() != null && !supplier.getContactPerson().trim().isEmpty()) { %>
                                                - <%= supplier.getContactPerson() %>
                                            <% } %>
                                        </option>
                                    <%
                                            }
                                        } else {
                                    %>
                                        <option value="">No suppliers available</option>
                                    <%
                                        }
                                    %>
                                </select>
                                <div class="form-hint">Select the supplier for this purchase order</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">Expected Delivery Date</label>
                                <input type="date" name="expectedDeliveryDate" id="expectedDeliveryDate" class="form-input">
                                <div class="form-hint">Optional expected delivery date</div>
                            </div>
                            
                            <div class="form-group full-width">
                                <label class="form-label">Notes</label>
                                <textarea name="notes" id="notes" class="form-textarea" placeholder="Add any special instructions or notes..."></textarea>
                                <div class="form-hint">Additional information about this purchase order</div>
                            </div>
                        </div>
                        
                        <div class="items-section">
                            <div class="items-header">
                                <h2 class="section-title">Order Items</h2>
                            </div>
                            
                            <div class="items-table-container">
                                <table class="items-table" id="itemsTable">
                                    <thead>
                                        <tr>
                                            <th style="width: 40%;">Item</th>
                                            <th style="width: 15%;">Quantity</th>
                                            <th style="width: 20%;">Unit Price</th>
                                            <th style="width: 20%;">Total</th>
                                            <th style="width: 5%;"></th>
                                        </tr>
                                    </thead>
                                    <tbody id="itemsTableBody">
                                        <!-- Items will be added here dynamically -->
                                        <tr class="empty-items-row">
                                            <td colspan="5" class="empty-items">
                                                No items added. Click "Add Item" to start.
                                            </td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                            
                            <button type="button" class="add-item-btn" onclick="addItemRow()">
                                + Add Item
                            </button>
                        </div>
                        
                        <div class="order-summary">
                            <div class="summary-row">
                                <span class="summary-label">Total Items:</span>
                                <span class="summary-value" id="totalItems">0</span>
                            </div>
                            <div class="summary-row">
                                <span class="summary-label">Total Quantity:</span>
                                <span class="summary-value" id="totalQuantity">0</span>
                            </div>
                            <div class="summary-row summary-total">
                                <span class="summary-label">Order Total:</span>
                                <span class="summary-value" id="orderTotal">$0.00</span>
                            </div>
                        </div>
                        
                        <!-- Hidden input to store order items as JSON -->
                        <input type="hidden" name="orderItemsJson" id="orderItemsJson">
                        
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/purchase-orders" class="btn btn-secondary">
                                Cancel
                            </a>
                            <button type="submit" class="btn btn-primary" onclick="prepareFormData(event)">
                                Create Purchase Order
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        <%
            // Build items JSON for JavaScript
            StringBuilder itemsJson = new StringBuilder("[");
            if (items != null && !items.isEmpty()) {
                for (int i = 0; i < items.size(); i++) {
                    Item item = items.get(i);
                    String itemName = item.getItemName() != null ? 
                        item.getItemName().replace("\"", "\\\"").replace("'", "\\'") : "";
                    String unit = item.getUnit() != null ? 
                        item.getUnit().replace("\"", "\\\"").replace("'", "\\'") : "";
                    
                    itemsJson.append("{")
                            .append("\"id\":").append(item.getItemID()).append(",")
                            .append("\"name\":\"").append(itemName).append("\",")
                            .append("\"unit\":\"").append(unit).append("\"")
                            .append("}");
                    if (i < items.size() - 1) itemsJson.append(",");
                }
            }
            itemsJson.append("]");
        %>
        
        let itemsList = <%= itemsJson.toString() %>;
        let itemCounter = 0;
        
        function addItemRow(itemId = '', quantity = 1, unitPrice = 0) {
            // Remove empty message if present
            const emptyRow = document.querySelector('.empty-items-row');
            if (emptyRow) {
                emptyRow.remove();
            }
            
            itemCounter++;
            const rowId = 'item_' + itemCounter;
            
            // Build options HTML
            let optionsHtml = '<option value="">Select Item</option>';
            itemsList.forEach(function(item) {
                const selected = item.id == itemId ? 'selected' : '';
                optionsHtml += '<option value="' + item.id + '" ' + selected + '>' + item.name + '</option>';
            });
            
            const row = document.createElement('tr');
            row.id = rowId;
            row.innerHTML = '\
                <td>\
                    <select name="itemSelect_' + rowId + '" class="item-input item-select" onchange="updateItemUnit(this, \'' + rowId + '\')" required>\
                        ' + optionsHtml + '\
                    </select>\
                    <input type="hidden" name="orderItems[' + (itemCounter-1) + '].itemID" class="item-id-input">\
                    <div class="form-hint" id="unit_' + rowId + '" style="margin-top: 4px; font-size: 11px;"></div>\
                </td>\
                <td>\
                    <input type="number" name="orderItems[' + (itemCounter-1) + '].quantity" class="item-input quantity-input" \
                           value="' + quantity + '" min="1" required onchange="calculateItemTotal(\'' + rowId + '\')">\
                </td>\
                <td>\
                    <input type="number" name="orderItems[' + (itemCounter-1) + '].unitPrice" class="item-input price-input" \
                           value="' + unitPrice + '" min="0" step="0.01" required onchange="calculateItemTotal(\'' + rowId + '\')">\
                </td>\
                <td>\
                    <input type="text" class="item-input total-input" readonly value="$0.00" id="total_' + rowId + '">\
                </td>\
                <td>\
                    <button type="button" class="remove-item-btn" onclick="removeItemRow(\'' + rowId + '\')">×</button>\
                </td>\
            ';
            
            document.getElementById('itemsTableBody').appendChild(row);
            
            // Set initial unit if item is preselected
            if (itemId) {
                const item = itemsList.find(function(i) { return i.id == itemId; });
                if (item) {
                    document.getElementById('unit_' + rowId).textContent = 'Unit: ' + (item.unit || 'N/A');
                    // Set the hidden input value
                    const itemIdInput = row.querySelector('.item-id-input');
                    if (itemIdInput) {
                        itemIdInput.value = itemId;
                    }
                }
            }
            
            // Update the select to set hidden input
            const selectElement = row.querySelector('.item-select');
            selectElement.addEventListener('change', function() {
                const itemIdInput = row.querySelector('.item-id-input');
                if (itemIdInput) {
                    itemIdInput.value = this.value;
                }
            });
            
            calculateItemTotal(rowId);
            updateOrderSummary();
        }
        
        function removeItemRow(rowId) {
            const row = document.getElementById(rowId);
            if (row) {
                row.remove();
            }
            
            // Show empty message if no items left
            const tableBody = document.getElementById('itemsTableBody');
            if (tableBody && tableBody.children.length === 0) {
                const emptyRow = document.createElement('tr');
                emptyRow.className = 'empty-items-row';
                emptyRow.innerHTML = '<td colspan="5" class="empty-items">No items added. Click "Add Item" to start.</td>';
                tableBody.appendChild(emptyRow);
            }
            
            updateOrderSummary();
        }
        
        function updateItemUnit(selectElement, rowId) {
            const itemId = selectElement.value;
            const item = itemsList.find(function(i) { return i.id == itemId; });
            const unitElement = document.getElementById('unit_' + rowId);
            
            if (item && unitElement) {
                unitElement.textContent = 'Unit: ' + (item.unit || 'N/A');
                // Update the hidden input
                const itemIdInput = selectElement.closest('tr').querySelector('.item-id-input');
                if (itemIdInput) {
                    itemIdInput.value = itemId;
                }
            } else if (unitElement) {
                unitElement.textContent = '';
            }
            
            calculateItemTotal(rowId);
        }
        
        function calculateItemTotal(rowId) {
            const row = document.getElementById(rowId);
            if (!row) return;
            
            const quantityInput = row.querySelector('.quantity-input');
            const priceInput = row.querySelector('.price-input');
            const totalInput = document.getElementById('total_' + rowId);
            
            if (!quantityInput || !priceInput || !totalInput) return;
            
            const quantity = parseFloat(quantityInput.value) || 0;
            const unitPrice = parseFloat(priceInput.value) || 0;
            const total = quantity * unitPrice;
            
            totalInput.value = '$' + total.toFixed(2);
            updateOrderSummary();
        }
        
        function updateOrderSummary() {
            let totalItems = 0;
            let totalQuantity = 0;
            let orderTotal = 0;
            
            const rows = document.querySelectorAll('#itemsTableBody tr:not(.empty-items-row)');
            totalItems = rows.length;
            
            rows.forEach(function(row) {
                const quantityInput = row.querySelector('.quantity-input');
                const totalInput = document.getElementById('total_' + row.id);
                
                if (quantityInput && totalInput) {
                    const quantity = parseFloat(quantityInput.value) || 0;
                    const total = parseFloat(totalInput.value.replace('$', '')) || 0;
                    
                    totalQuantity += quantity;
                    orderTotal += total;
                }
            });
            
            document.getElementById('totalItems').textContent = totalItems;
            document.getElementById('totalQuantity').textContent = totalQuantity;
            document.getElementById('orderTotal').textContent = '$' + orderTotal.toFixed(2);
        }
        
        function prepareFormData(event) {
            const supplier = document.getElementById('supplierID');
            const items = document.querySelectorAll('#itemsTableBody tr:not(.empty-items-row)');
            
            // Basic validation
            if (!supplier || !supplier.value) {
                alert('Please select a supplier.');
                if (supplier) supplier.focus();
                event.preventDefault();
                return false;
            }
            
            if (items.length === 0) {
                alert('Please add at least one item to the purchase order.');
                event.preventDefault();
                return false;
            }
            
            // Validate all items have valid data
            let isValid = true;
            const orderItems = [];
            
            items.forEach(function(row, index) {
                const itemSelect = row.querySelector('.item-select');
                const quantityInput = row.querySelector('.quantity-input');
                const priceInput = row.querySelector('.price-input');
                
                const itemID = itemSelect ? itemSelect.value : '';
                const quantity = quantityInput ? parseFloat(quantityInput.value) : 0;
                const unitPrice = priceInput ? parseFloat(priceInput.value) : 0;
                
                if (!itemID || itemID === '') {
                    alert('Item ' + (index + 1) + ': Please select an item.');
                    if (itemSelect) itemSelect.focus();
                    isValid = false;
                    return;
                }
                
                if (!quantity || quantity <= 0) {
                    alert('Item ' + (index + 1) + ': Quantity must be greater than 0.');
                    if (quantityInput) quantityInput.focus();
                    isValid = false;
                    return;
                }
                
                if (!unitPrice || unitPrice <= 0) {
                    alert('Item ' + (index + 1) + ': Unit price must be greater than 0.');
                    if (priceInput) priceInput.focus();
                    isValid = false;
                    return;
                }
                
                // Add to order items array
                orderItems.push({
                    itemID: parseInt(itemID),
                    quantity: parseInt(quantity),
                    unitPrice: parseFloat(unitPrice.toFixed(2)) // Round to 2 decimal places
                });
            });
            
            if (!isValid) {
                event.preventDefault();
                return false;
            }
            
            // Set the JSON data to hidden input
            document.getElementById('orderItemsJson').value = JSON.stringify(orderItems);
            
            // Also set individual form fields for backward compatibility
            // Remove any existing hidden fields first
            const existingHiddenFields = document.querySelectorAll('.dynamic-item-field');
            existingHiddenFields.forEach(field => field.remove());
            
            // Add new hidden fields
            const form = document.getElementById('purchaseOrderForm');
            orderItems.forEach((item, index) => {
                ['itemID', 'quantity', 'unitPrice'].forEach(field => {
                    const input = document.createElement('input');
                    input.type = 'hidden';
                    input.name = field;
                    input.value = item[field];
                    input.className = 'dynamic-item-field';
                    form.appendChild(input);
                });
            });
            
            return true;
        }
        // Form submission handler
        document.getElementById('purchaseOrderForm').addEventListener('submit', function(event) {
            if (!prepareFormData(event)) {
                event.preventDefault();
            }
        });
        
        // Add initial item row
        document.addEventListener('DOMContentLoaded', function() {
            addItemRow();
        });
    </script>
</body>
</html>