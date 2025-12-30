<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Point of Sale - Stock Management System</title>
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
            --info: #3B82F6;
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
        
        .pos-container {
            display: grid;
            grid-template-columns: 1fr 400px;
            gap: 20px;
            padding: 20px;
            min-height: 100vh;
            max-width: 1800px;
            margin: 0 auto;
        }
        
        .left-panel {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        .card {
            background: var(--surface);
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
        }
        
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 16px;
            border-bottom: 2px solid var(--border);
        }
        
        .card-title {
            font-family: 'Literata', serif;
            font-size: 24px;
            font-weight: 700;
            color: var(--primary);
        }
        
        /* CUSTOMER SELECTION */
        .customer-section {
            display: grid;
            grid-template-columns: 1fr 150px;
            gap: 12px;
        }
        
        .search-wrapper {
            position: relative;
        }
        
        .search-input {
            width: 100%;
            padding: 14px 44px 14px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 15px;
            font-family: 'Manrope', sans-serif;
            transition: all 0.2s;
        }
        
        .search-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.1);
        }
        
        .search-icon {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
            pointer-events: none;
        }
        
        .suggestions-list {
            position: absolute;
            top: calc(100% + 4px);
            left: 0;
            right: 0;
            background: var(--surface);
            border: 2px solid var(--primary);
            border-radius: 8px;
            max-height: 300px;
            overflow-y: auto;
            z-index: 1000;
            box-shadow: 0 8px 24px rgba(0,0,0,0.15);
            display: none;
        }
        
        .suggestions-list.active {
            display: block;
        }
        
        .suggestion-item {
            padding: 12px 16px;
            cursor: pointer;
            border-bottom: 1px solid var(--border);
            transition: background 0.15s;
        }
        
        .suggestion-item:last-child {
            border-bottom: none;
        }
        
        .suggestion-item:hover {
            background: rgba(44, 95, 93, 0.05);
        }
        
        .suggestion-name {
            font-weight: 600;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .suggestion-meta {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .badge {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
            margin-left: 8px;
        }
        
        .badge-success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .badge-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .btn {
            padding: 14px 24px;
            border: none;
            border-radius: 8px;
            font-size: 15px;
            font-weight: 600;
            font-family: 'Manrope', sans-serif;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
            box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2);
        }
        
        .btn-primary:hover {
            background: var(--primary-light);
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(44, 95, 93, 0.3);
        }
        
        .btn-secondary {
            background: var(--secondary);
            color: white;
        }
        
        .btn-secondary:hover {
            background: #C49563;
        }
        
        .btn-outline {
            background: transparent;
            border: 2px solid var(--primary);
            color: var(--primary);
        }
        
        .btn-outline:hover {
            background: var(--primary);
            color: white;
        }
        
        /* ITEM SEARCH AND ADD */
        .item-search-section {
            display: flex;
            gap: 12px;
        }
        
        .item-search-input {
            flex: 1;
        }
        
        /* CART DISPLAY */
        .cart-items {
            min-height: 300px;
            max-height: 500px;
            overflow-y: auto;
        }
        
        .cart-item {
            display: grid;
            grid-template-columns: 1fr 100px 100px 80px 40px;
            gap: 12px;
            align-items: center;
            padding: 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            margin-bottom: 12px;
            background: var(--surface);
            transition: all 0.2s;
        }
        
        .cart-item:hover {
            border-color: var(--primary);
            box-shadow: 0 4px 12px rgba(0,0,0,0.08);
        }
        
        .cart-item-info {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        
        .cart-item-name {
            font-weight: 600;
            color: var(--text);
            font-size: 15px;
        }
        
        .cart-item-batch {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .cart-item-stock {
            font-size: 12px;
            color: var(--info);
            font-weight: 500;
        }
        
        .qty-input {
            width: 100%;
            padding: 10px;
            border: 2px solid var(--border);
            border-radius: 6px;
            font-size: 14px;
            text-align: center;
            font-weight: 600;
        }
        
        .qty-input:focus {
            outline: none;
            border-color: var(--primary);
        }
        
        .price-display {
            font-weight: 700;
            color: var(--primary);
            text-align: right;
            font-size: 15px;
        }
        
        .remove-btn {
            width: 36px;
            height: 36px;
            border: none;
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border-radius: 6px;
            cursor: pointer;
            font-size: 18px;
            font-weight: bold;
            transition: all 0.2s;
        }
        
        .remove-btn:hover {
            background: var(--error);
            color: white;
        }
        
        .empty-cart {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-cart-icon {
            font-size: 64px;
            margin-bottom: 16px;
            opacity: 0.3;
        }
        
        /* RIGHT PANEL - CART SUMMARY */
        .cart-summary {
            position: sticky;
            top: 20px;
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        .customer-info {
            padding: 20px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 12px;
            color: white;
        }
        
        .customer-name {
            font-size: 20px;
            font-weight: 700;
            margin-bottom: 8px;
        }
        
        .customer-detail {
            font-size: 14px;
            opacity: 0.9;
            margin-bottom: 4px;
        }
        
        .totals-section {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        
        .total-row {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
            font-size: 15px;
        }
        
        .total-row.border-top {
            border-top: 2px solid var(--border);
            padding-top: 16px;
        }
        
        .total-row.grand-total {
            border-top: 3px solid var(--primary);
            padding-top: 16px;
            font-size: 24px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .total-label {
            color: var(--text-muted);
            font-weight: 500;
        }
        
        .total-value {
            font-weight: 700;
            color: var(--text);
        }
        
        .grand-total .total-label,
        .grand-total .total-value {
            color: var(--primary);
        }
        
        .input-group {
            margin-bottom: 16px;
        }
        
        .input-label {
            display: block;
            font-weight: 600;
            margin-bottom: 8px;
            color: var(--text);
            font-size: 14px;
        }
        
        .input-field {
            width: 100%;
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'Manrope', sans-serif;
            transition: all 0.2s;
        }
        
        .input-field:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.1);
        }
        
        .checkout-btn {
            width: 100%;
            padding: 18px;
            font-size: 18px;
            font-weight: 700;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 12px;
            cursor: pointer;
            transition: all 0.2s;
            box-shadow: 0 6px 20px rgba(44, 95, 93, 0.3);
        }
        
        .checkout-btn:hover {
            background: var(--primary-light);
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(44, 95, 93, 0.4);
        }
        
        .checkout-btn:active {
            transform: translateY(0);
        }
        
        .checkout-btn:disabled {
            background: var(--border);
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }
        
        /* ALERTS */
        .alert {
            padding: 16px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            animation: slideDown 0.3s ease;
        }
        
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            border: 2px solid var(--success);
            color: var(--success);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            border: 2px solid var(--error);
            color: var(--error);
        }
        
        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            border: 2px solid var(--warning);
            color: var(--warning);
        }
        
        /* RESPONSIVE */
        @media (max-width: 1200px) {
            .pos-container {
                grid-template-columns: 1fr;
            }
            
            .cart-summary {
                position: relative;
                top: 0;
            }
        }
        
        @media (max-width: 768px) {
            .cart-item {
                grid-template-columns: 1fr;
                gap: 8px;
            }
            
            .customer-section {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="pos-container">
        <!-- LEFT PANEL -->
        <div class="left-panel">
            <!-- Alerts -->
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    <span style="font-size: 20px;">✓</span>
                    <span><%= request.getParameter("success") %></span>
                </div>
            <% } %>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error">
                    <span style="font-size: 20px;">✕</span>
                    <span><%= request.getAttribute("error") %></span>
                </div>
            <% } %>
            
            <!-- Customer Selection -->
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Select Customer</h2>
                </div>
                <div class="customer-section">
                    <div class="search-wrapper">
                        <input type="text" 
                               id="customerSearch" 
                               class="search-input" 
                               placeholder="Search customer by name, phone, or type..." 
                               autocomplete="off">
                        <span class="search-icon">🔍</span>
                        <div id="customerSuggestions" class="suggestions-list"></div>
                    </div>
                    <button type="button" class="btn btn-secondary" onclick="showAddCustomerModal()">
                        + New
                    </button>
                </div>
            </div>
            
            <!-- Item Search and Add -->
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Add Items</h2>
                </div>
                <div class="item-search-section">
                    <div class="search-wrapper item-search-input">
                        <input type="text" 
                               id="itemSearch" 
                               class="search-input" 
                               placeholder="Search items by name, barcode, or category..." 
                               autocomplete="off">
                        <span class="search-icon">🔍</span>
                        <div id="itemSuggestions" class="suggestions-list"></div>
                    </div>
                </div>
            </div>
            
            <!-- Shopping Cart -->
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Shopping Cart</h2>
                    <span id="cartCount" style="color: var(--text-muted); font-size: 16px;">0 items</span>
                </div>
                <div id="cartItems" class="cart-items">
                    <div class="empty-cart">
                        <div class="empty-cart-icon">🛒</div>
                        <p style="font-size: 18px; font-weight: 600; margin-bottom: 8px;">Cart is empty</p>
                        <p style="font-size: 14px;">Search and add items to begin transaction</p>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- RIGHT PANEL - CART SUMMARY -->
        <div class="cart-summary">
            <div class="card">
                <div id="customerInfoDisplay" style="display: none;">
                    <div class="customer-info">
                        <div class="customer-name" id="selectedCustomerName">-</div>
                        <div class="customer-detail" id="selectedCustomerType">-</div>
                        <div class="customer-detail" id="selectedCustomerPhone">-</div>
                        <div class="customer-detail" id="selectedCustomerCredit">-</div>
                    </div>
                </div>
                
                <div id="noCustomerWarning">
                    <div class="alert alert-warning">
                        <span style="font-size: 20px;">⚠</span>
                        <span>Please select a customer first</span>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="totals-section">
                    <div class="total-row">
                        <span class="total-label">Subtotal:</span>
                        <span class="total-value" id="subtotalDisplay">$0.00</span>
                    </div>
                    
                    <div class="input-group">
                        <label class="input-label" for="taxRate">Tax Rate (%):</label>
                        <input type="number" id="taxRate" class="input-field" value="0" min="0" max="100" step="0.1" onchange="updateTotals()">
                    </div>
                    
                    <div class="total-row">
                        <span class="total-label">Tax:</span>
                        <span class="total-value" id="taxDisplay">$0.00</span>
                    </div>
                    
                    <div class="input-group">
                        <label class="input-label" for="discountAmount">Discount ($):</label>
                        <input type="number" id="discountAmount" class="input-field" value="0" min="0" step="0.01" onchange="updateTotals()">
                    </div>
                    
                    <div class="total-row grand-total">
                        <span class="total-label">TOTAL:</span>
                        <span class="total-value" id="grandTotalDisplay">$0.00</span>
                    </div>
                </div>
                
                <div class="input-group">
                    <label class="input-label" for="deliveryDate">Delivery Date (Optional):</label>
                    <input type="date" id="deliveryDate" class="input-field">
                </div>
                
                <div class="input-group">
                    <label class="input-label" for="notes">Notes (Optional):</label>
                    <textarea id="notes" class="input-field" rows="3" placeholder="Add any notes about this order..."></textarea>
                </div>
                
                <button type="button" id="checkoutBtn" class="checkout-btn" onclick="processCheckout()" disabled>
                    Complete Sale
                </button>
            </div>
        </div>
    </div>
    
    <script>
        // Global state
        let selectedCustomer = null;
        let cart = [];
        
        // Customer search with debouncing
        let customerSearchTimeout;
        document.getElementById('customerSearch').addEventListener('input', function(e) {
            clearTimeout(customerSearchTimeout);
            const query = e.target.value.trim();
            
            if (query.length < 2) {
                document.getElementById('customerSuggestions').classList.remove('active');
                return;
            }
            
            customerSearchTimeout = setTimeout(() => {
                searchCustomers(query);
            }, 300);
        });
        
        // Item search with debouncing
        let itemSearchTimeout;
        document.getElementById('itemSearch').addEventListener('input', function(e) {
            clearTimeout(itemSearchTimeout);
            const query = e.target.value.trim();
            
            if (query.length < 2) {
                document.getElementById('itemSuggestions').classList.remove('active');
                return;
            }
            
            itemSearchTimeout = setTimeout(() => {
                searchItems(query);
            }, 300);
        });
        
        // Search customers via API
        function searchCustomers(query) {
            fetch('${pageContext.request.contextPath}/sales/api/customers?q=' + encodeURIComponent(query))
                .then(res => res.json())
                .then(customers => {
                    displayCustomerSuggestions(customers);
                })
                .catch(err => console.error('Error searching customers:', err));
        }
        
        // Display customer suggestions
        function displayCustomerSuggestions(customers) {
            const container = document.getElementById('customerSuggestions');
            
            if (customers.length === 0) {
                container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--text-muted);">No customers found</div>';
                container.classList.add('active');
                return;
            }
            
            container.innerHTML = customers.map(customer => `
                <div class="suggestion-item" onclick='selectCustomer(${JSON.stringify(customer)})'>
                    <div class="suggestion-name">
                        ${customer.customerName}
                        ${customer.isActive ? '<span class="badge badge-success">Active</span>' : ''}
                    </div>
                    <div class="suggestion-meta">
                        ${customer.customerType} • ${customer.phone} • Credit: $${customer.creditLimit}
                    </div>
                </div>
            `).join('');
            
            container.classList.add('active');
        }
        
        // Select customer
        function selectCustomer(customer) {
            selectedCustomer = customer;
            document.getElementById('customerSearch').value = customer.customerName;
            document.getElementById('customerSuggestions').classList.remove('active');
            
            // Update display
            document.getElementById('customerInfoDisplay').style.display = 'block';
            document.getElementById('noCustomerWarning').style.display = 'none';
            document.getElementById('selectedCustomerName').textContent = customer.customerName;
            //document.getElementById('selectedCustomerType').textContent = customer.customerType;
          //  document.getElementById('selectedCustomerPhone').textContent = '📞 ' + customer.phone;
            //document.getElementById('selectedCustomerCredit').textContent = '💳 Credit Limit: $' + customer.creditLimit;
            
            updateCheckoutButton();
        }
        
        // Search items via API
        function searchItems(query) {
            fetch('${pageContext.request.contextPath}/sales/api/items?q=' + encodeURIComponent(query))
                .then(res => res.json())
                .then(items => {
                    displayItemSuggestions(items);
                })
                .catch(err => console.error('Error searching items:', err));
        }
        
        // Display item suggestions
        function displayItemSuggestions(items) {
            const container = document.getElementById('itemSuggestions');
            
            if (items.length === 0) {
                container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--text-muted);">No items found</div>';
                container.classList.add('active');
                return;
            }
            
            container.innerHTML = items.map(item => {
                const stockStatus = item.currentStock <= 0 ? 'OUT' : 
                                   item.currentStock <= item.reorderLevel ? 'LOW' : 'OK';
                const stockColor = stockStatus === 'OUT' ? 'var(--error)' : 
                                  stockStatus === 'LOW' ? 'var(--warning)' : 'var(--success)';
                
                return `
                    <div class="suggestion-item" onclick='addItemToCart(${JSON.stringify(item)})'>
                        <div class="suggestion-name">
                            ${item.itemName}
                            <span style="color: ${stockColor}; font-weight: 600; margin-left: 8px;">
                                Stock: ${item.currentStock}
                            </span>
                        </div>
                        <div class="suggestion-meta">
                            ${item.categoryName} • $${item.unitPrice} • ${item.unit}
                        </div>
                    </div>
                `;
            }).join('');
            
            container.classList.add('active');
        }
        
        // Add item to cart
        function addItemToCart(item) {
            if (item.currentStock <= 0) {
                alert('This item is out of stock!');
                return;
            }
            
            // Check if item already in cart
            const existingIndex = cart.findIndex(ci => ci.itemID === item.itemID && ci.batchID === item.batchID);
            
            if (existingIndex >= 0) {
                // Increase quantity
                cart[existingIndex].quantity++;
            } else {
                // Add new item
                cart.push({
                    itemID: item.itemID,
                    batchID: item.batchID,
                    itemName: item.itemName,
                    batchNumber: item.batchNumber || 'BATCH-' + item.batchID,
                    unitPrice: item.unitPrice,
                    quantity: 1,
                    maxStock: item.currentStock
                });
            }
            
            document.getElementById('itemSearch').value = '';
            document.getElementById('itemSuggestions').classList.remove('active');
            
            renderCart();
            updateTotals();
        }
        
        // Render shopping cart
        function renderCart() {
            const container = document.getElementById('cartItems');
            const countEl = document.getElementById('cartCount');
            
            if (cart.length === 0) {
                container.innerHTML = `
                    <div class="empty-cart">
                        <div class="empty-cart-icon">🛒</div>
                        <p style="font-size: 18px; font-weight: 600; margin-bottom: 8px;">Cart is empty</p>
                        <p style="font-size: 14px;">Search and add items to begin transaction</p>
                    </div>
                `;
                countEl.textContent = '0 items';
                return;
            }
            
            container.innerHTML = cart.map((item, index) => `
                <div class="cart-item">
                    <div class="cart-item-info">
                        <div class="cart-item-name">${item.itemName}</div>
                        <div class="cart-item-batch">Batch: ${item.batchNumber}</div>
                        <div class="cart-item-stock">Available: ${item.maxStock} units</div>
                    </div>
                    <input type="number" 
                           class="qty-input" 
                           value="${item.quantity}" 
                           min="1" 
                           max="${item.maxStock}"
                           onchange="updateQuantity(${index}, this.value)">
                    <div class="price-display">$${item.unitPrice}</div>
                    <div class="price-display">$${(item.quantity * item.unitPrice)}</div>
                    <button class="remove-btn" onclick="removeFromCart(${index})">×</button>
                </div>
            `).join('');
            
            const totalItems = cart.reduce((sum, item) => sum + item.quantity, 0);
            countEl.textContent = totalItems + ' item' + (totalItems !== 1 ? 's' : '');
            
            updateCheckoutButton();
        }
        
        // Update quantity
        function updateQuantity(index, newQty) {
            const qty = parseInt(newQty);
            if (qty < 1) {
                cart[index].quantity = 1;
            } else if (qty > cart[index].maxStock) {
                alert('Quantity exceeds available stock!');
                cart[index].quantity = cart[index].maxStock;
            } else {
                cart[index].quantity = qty;
            }
            renderCart();
            updateTotals();
        }
        
        // Remove from cart
        function removeFromCart(index) {
            cart.splice(index, 1);
            renderCart();
            updateTotals();
        }
        
        // Update totals
        function updateTotals() {
            const subtotal = cart.reduce((sum, item) => sum + (item.quantity * item.unitPrice), 0);
            const taxRate = parseFloat(document.getElementById('taxRate').value) || 0;
            const tax = subtotal * (taxRate / 100);
            const discount = parseFloat(document.getElementById('discountAmount').value) || 0;
            const grandTotal = subtotal + tax - discount;
            
            document.getElementById('subtotalDisplay').textContent = '$' + subtotal;
            document.getElementById('taxDisplay').textContent = '$' + tax;
            document.getElementById('grandTotalDisplay').textContent = '$' + grandTotal;
        }
        
        // Update checkout button state
        function updateCheckoutButton() {
            const btn = document.getElementById('checkoutBtn');
            btn.disabled = !selectedCustomer || cart.length === 0;
        }
        
        // Process checkout
        function processCheckout() {
            if (!selectedCustomer) {
                alert('Please select a customer!');
                return;
            }
            
            if (cart.length === 0) {
                alert('Cart is empty!');
                return;
            }
            
            // Prepare order data
            const orderData = {
                customerID: selectedCustomer.customerID,
                deliveryDate: document.getElementById('deliveryDate').value,
                taxRate: parseFloat(document.getElementById('taxRate').value) / 100,
                discountAmount: parseFloat(document.getElementById('discountAmount').value) || 0,
                notes: document.getElementById('notes').value,
                orderItems: JSON.stringify(cart),
                autoApprove: 'true',
                generateInvoice: 'false',
                dueDays: '30'
            };
            
            // Create form and submit
            const form = document.createElement('form');
            form.method = 'POST';
            form.action = '${pageContext.request.contextPath}/sales/order';
            
            Object.keys(orderData).forEach(key => {
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = key;
                input.value = orderData[key];
                form.appendChild(input);
            });
            
            document.body.appendChild(form);
            form.submit();
        }
        
        // Close dropdowns when clicking outside
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.search-wrapper')) {
                document.querySelectorAll('.suggestions-list').forEach(list => {
                    list.classList.remove('active');
                });
            }
        });
    </script>
</body>
</html>
