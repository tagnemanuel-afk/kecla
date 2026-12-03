<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Caisse & Facturation - KeclaSARL Yaoundé Jouvence</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #245B58;
            --primary-light: #2F7370;
            --primary-dark: #1A4441;
            --secondary: #C99B64;
            --accent: #D97757;
            --background: #F6F5F2;
            --surface: #FFFFFF;
            --text: #1A2725;
            --text-muted: #667371;
            --border: #E3E0D8;
            --success: #1F7A5C;
            --warning: #B7791F;
            --error: #B84A3E;
            --info: #2F6F8F;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'DM Sans', sans-serif;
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
            font-family: 'Crimson Pro', serif;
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
            font-family: 'DM Sans', sans-serif;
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
            font-family: 'DM Sans', sans-serif;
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
            background: var(--primary);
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
            font-family: 'DM Sans', sans-serif;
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
        
        .checkout-btn:hover:not(:disabled) {
            background: var(--primary-light);
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(44, 95, 93, 0.4);
        }
        
        .checkout-btn:active:not(:disabled) {
            transform: translateY(0);
        }
        
        .checkout-btn:disabled {
            background: var(--border);
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
            opacity: 0.6;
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
        
        .loading {
            text-align: center;
            padding: 20px;
            color: var(--text-muted);
        }
        
        /* MODAL */
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 2000;
        }
        
        .modal-content {
            background: var(--surface);
            border-radius: 12px;
            padding: 30px;
            max-width: 500px;
            width: 90%;
            max-height: 80vh;
            overflow-y: auto;
            position: relative;
        }
        
        .modal-close {
            position: absolute;
            top: 20px;
            right: 20px;
            background: none;
            border: none;
            font-size: 24px;
            cursor: pointer;
            color: var(--text-muted);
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
            <!-- Success/Error Messages -->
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
                    <h2 class="card-title">Client (Sélectionner ou saisir le nom)</h2>
                </div>
                <div class="customer-section">
                    <div class="search-wrapper">
                        <input type="text" 
                               id="customerSearch" 
                               class="search-input" 
                               placeholder="Nom du client (ex: Snack Jouvence, M. Kamga...)" 
                               autocomplete="off"
                               oninput="updateCheckoutButton()">
                        <span class="search-icon">🔍</span>
                        <div id="customerSuggestions" class="suggestions-list"></div>
                    </div>
                    <a href="${pageContext.request.contextPath}/customers/add" 
                       class="btn btn-secondary" target="_blank">
                        + Nouveau
                    </a>
                </div>
            </div>
            
            <!-- Item Search and Add -->
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Ajouter des Boissons</h2>
                </div>
                <div class="item-search-section">
                    <div class="search-wrapper item-search-input">
                        <input type="text" 
                               id="itemSearch" 
                               class="search-input" 
                               placeholder="Rechercher une boisson (Kadji, 33 Export, RT...) ou code-barres..." 
                               autocomplete="off">
                        <span class="search-icon">🔍</span>
                        <div id="itemSuggestions" class="suggestions-list"></div>
                    </div>
                </div>
            </div>
            
            <!-- Shopping Cart -->
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Panier / Facture</h2>
                    <span id="cartCount" style="color: var(--text-muted); font-size: 16px;">0 article(s)</span>
                </div>
                <div id="cartItems" class="cart-items">
                    <div class="empty-cart">
                        <div class="empty-cart-icon">🛒</div>
                        <p style="font-size: 18px; font-weight: 600; margin-bottom: 8px;">Le panier est vide</p>
                        <p style="font-size: 14px;">Recherchez et ajoutez des boissons pour créer une facture</p>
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
                        <span style="font-size: 20px;">ℹ</span>
                        <span>Saisissez le nom du client ci-contre pour facturer</span>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="totals-section">
                    <div class="total-row">
                        <span class="total-label">Sous-total :</span>
                        <span class="total-value" id="subtotalDisplay">0 FCFA</span>
                    </div>
                    
                    <div class="input-group">
                        <label class="input-label" for="taxRate">TVA / Taxe (%) :</label>
                        <input type="number" id="taxRate" class="input-field" value="0" min="0" max="100" step="0.1" onchange="updateTotals()">
                    </div>
                    
                    <div class="total-row">
                        <span class="total-label">Taxe :</span>
                        <span class="total-value" id="taxDisplay">0 FCFA</span>
                    </div>
                    
                    <div class="input-group">
                        <label class="input-label" for="discountAmount">Remise (FCFA) :</label>
                        <input type="number" id="discountAmount" class="input-field" value="0" min="0" step="50" onchange="updateTotals()">
                    </div>
                    
                    <div class="total-row grand-total">
                        <span class="total-label">TOTAL :</span>
                        <span class="total-value" id="grandTotalDisplay">0 FCFA</span>
                    </div>
                </div>
                
                <div class="input-group">
                    <label class="input-label" for="deliveryDate">Date de livraison (Optionnel) :</label>
                    <input type="date" id="deliveryDate" class="input-field">
                </div>
                
                <div class="input-group">
                    <label class="input-label" for="notes">Notes (Optionnel) :</label>
                    <textarea id="notes" class="input-field" rows="3" placeholder="Ex: Casiers consignés, livraison Jouvence..."></textarea>
                </div>
                
                <button type="button" id="checkoutBtn" class="checkout-btn" onclick="processCheckout()" disabled>
                    Valider la vente
                </button>
            </div>
        </div>
    </div>
    
    <!-- Success Modal -->
    <div id="successModal" class="modal-overlay">
        <div class="modal-content">
            <button class="modal-close" onclick="closeSuccessModal()">×</button>
            <div style="text-align: center; padding: 40px 20px;">
                <div style="font-size: 64px; color: var(--success); margin-bottom: 20px;">✓</div>
                <h2 style="color: var(--primary); margin-bottom: 16px;">Vente enregistrée avec succès !</h2>
                <p style="color: var(--text-muted); margin-bottom: 24px;" id="successMessage"></p>
                <div style="display: flex; gap: 12px; justify-content: center;">
                    <button class="btn btn-primary" onclick="printReceipt()">
                        📄 Imprimer le reçu
                    </button>
                    <button class="btn btn-outline" onclick="newSale()">
                        🛒 Nouvelle vente
                    </button>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Error Modal -->
    <div id="errorModal" class="modal-overlay">
        <div class="modal-content">
            <button class="modal-close" onclick="closeErrorModal()">×</button>
            <div style="text-align: center; padding: 40px 20px;">
                <div style="font-size: 64px; color: var(--error); margin-bottom: 20px;">✕</div>
                <h2 style="color: var(--error); margin-bottom: 16px;">Erreur lors du traitement</h2>
                <p style="color: var(--text-muted); margin-bottom: 24px;" id="errorMessage"></p>
                <button class="btn btn-primary" onclick="closeErrorModal()">
                    OK
                </button>
            </div>
        </div>
    </div>
    
    <script>
        // Global state
        let selectedCustomer = null;
        let cart = [];
        let currentOrderId = null;
        
        // Customer search with debouncing
        let customerSearchTimeout;
        document.getElementById('customerSearch').addEventListener('input', function(e) {
            clearTimeout(customerSearchTimeout);
            const query = e.target.value.trim();
            
            if (query.length < 2) {
                document.getElementById('customerSuggestions').classList.remove('active');
                return;
            }
            
            customerSearchTimeout = setTimeout(function() {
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
            
            itemSearchTimeout = setTimeout(function() {
                searchItems(query);
            }, 300);
        });
        
        // Search customers via API
        function searchCustomers(query) {
            const url = '${pageContext.request.contextPath}/sales/api/customers?q=' + encodeURIComponent(query);
            
            fetch(url)
                .then(function(res) {
                    if (!res.ok) throw new Error('Network response was not ok');
                    return res.json();
                })
                .then(function(customers) {
                    displayCustomerSuggestions(customers);
                })
                .catch(function(err) {
                    console.error('Error searching customers:', err);
                    const container = document.getElementById('customerSuggestions');
                    container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--error);">Impossible de charger les clients</div>';
                    container.classList.add('active');
                });
        }
        
        // Display customer suggestions
        function displayCustomerSuggestions(customers) {
            const container = document.getElementById('customerSuggestions');
            
            if (!customers || customers.length === 0) {
                container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--text-muted);">Aucun client trouvé</div>';
                container.classList.add('active');
                return;
            }
            
            let html = '';
            for (let customer of customers) {
                const name = escapeHtml(customer.customerName || 'Inconnu');
                const type = escapeHtml(customer.customerType || '—');
                const phone = escapeHtml(customer.phone || '—');
                const credit = customer.creditLimit != null ? customer.creditLimit.toFixed(2) : '0.00';
                const active = customer.active != null ? customer.active : true;
                const availableCredit = customer.availableCredit != null ? customer.availableCredit.toFixed(2) : credit;
                
                html += '<div class="suggestion-item" onclick="selectCustomer(' + 
                        JSON.stringify(customer).replace(/"/g, '&quot;') + ')">' +
                        '<div class="suggestion-name">' + name;
                
                if (active) {
                    html += '<span class="badge badge-success">Actif</span>';
                }
                
                html += '</div>' +
                        '<div class="suggestion-meta">' + type + ' • ' + phone + ' • Crédit disponible : ' + availableCredit + '</div>' +
                        '</div>';
            }
            
            container.innerHTML = html;
            container.classList.add('active');
        }
        
        // Select customer
        function selectCustomer(customer) {
            selectedCustomer = customer;
            document.getElementById('customerSearch').value = customer.customerName || 'Inconnu';
            document.getElementById('customerSuggestions').classList.remove('active');
            
            // Update display
            document.getElementById('customerInfoDisplay').style.display = 'block';
            document.getElementById('noCustomerWarning').style.display = 'none';
            document.getElementById('selectedCustomerName').textContent = customer.customerName || 'Inconnu';
            document.getElementById('selectedCustomerType').textContent = customer.customerType || '—';
            document.getElementById('selectedCustomerPhone').textContent = '📞 ' + (customer.phone || '—');
            
            const credit = customer.creditLimit != null ? customer.creditLimit.toFixed(2) : '0.00';
            const availableCredit = customer.availableCredit != null ? customer.availableCredit.toFixed(2) : credit;
            document.getElementById('selectedCustomerCredit').textContent = '💳 Crédit disponible : ' + availableCredit;
            
            updateCheckoutButton();
        }
        
        // Search items via API
        function searchItems(query) {
            const url = '${pageContext.request.contextPath}/sales/api/items?q=' + encodeURIComponent(query);
            
            fetch(url)
                .then(function(res) {
                    if (!res.ok) throw new Error('Network response was not ok');
                    return res.json();
                })
                .then(function(items) {
                    displayItemSuggestions(items);
                })
                .catch(function(err) {
                    console.error('Error searching items:', err);
                    const container = document.getElementById('itemSuggestions');
                    container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--error);">Impossible de charger les produits</div>';
                    container.classList.add('active');
                });
        }
        
        // Display item suggestions
        function displayItemSuggestions(items) {
            const container = document.getElementById('itemSuggestions');
            
            if (!items || items.length === 0) {
                container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--text-muted);">Aucun produit trouvé</div>';
                container.classList.add('active');
                return;
            }
            
            let html = '';
            for (let item of items) {
                const name = escapeHtml(item.itemName || 'Produit inconnu');
                const price = item.unitPrice != null ? item.unitPrice.toFixed(2) : '0.00';
                const unit = escapeHtml(item.unit || 'unité');
                const barcode = escapeHtml(item.barcode || 'N/A');
                const stock = item.totalStock || 0;
                
                html += '<div class="suggestion-item" onclick="loadItemBatches(' + 
                        JSON.stringify(item).replace(/"/g, '&quot;') + ')">' +
                        '<div class="suggestion-name">' + name + '</div>' +
                        '<div class="suggestion-meta">' + price + ' FCFA / ' + unit + 
                        ' • Code-barres : ' + barcode + 
                        ' • Stock : ' + stock + '</div>' +
                        '</div>';
            }
            
            container.innerHTML = html;
            container.classList.add('active');
        }
        
        // Load batches for selected item
        function loadItemBatches(item) {
            const container = document.getElementById('itemSuggestions');
            container.innerHTML = '<div class="loading">Chargement des lots…</div>';
            container.classList.add('active');
            
            const url = '${pageContext.request.contextPath}/sales/api/batches?itemID=' + item.itemID;
            
            fetch(url)
                .then(function(res) {
                    if (!res.ok) throw new Error('Failed to load batches');
                    return res.json();
                })
                .then(function(batches) {
                    if (!batches || batches.length === 0) {
                        container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--error);">Aucun lot disponible</div>';
                        container.classList.add('active');
                        return;
                    }
                    
                    // Show batch selection
                    showBatchSelection(item, batches);
                })
                .catch(function(err) {
                    console.error('Impossible de charger les lots:', err);
                    container.innerHTML = '<div class="suggestion-item" style="text-align:center; color: var(--error);">Impossible de charger les lots</div>';
                    container.classList.add('active');
                });
        }
        
        // Show batch selection dialog
        function showBatchSelection(item, batches) {
            const container = document.getElementById('itemSuggestions');
            
            let html = '<div style="padding: 12px 16px; background: var(--primary); color: white; font-weight: 600;">Choisir un lot pour ' + escapeHtml(item.itemName) + '</div>';
            
            for (let batch of batches) {
                const batchNum = escapeHtml(batch.batchNumber || 'Lot ' + batch.batchID);
                const expiry = batch.expirationDate || '—';
                const qty = batch.quantity || 0;
                
                html += '<div class="suggestion-item" onclick="addItemToCart(' + 
                        JSON.stringify(item).replace(/"/g, '&quot;') + ', ' + 
                        JSON.stringify(batch).replace(/"/g, '&quot;') + ')">' +
                        '<div class="suggestion-name">' + batchNum +
                        '<span style="color: var(--success); font-weight: 600; margin-left: 8px;">Qté : ' + qty + '</span>' +
                        '</div>' +
                        '<div class="suggestion-meta">Expire le : ' + expiry + '</div>' +
                        '</div>';
            }
            
            container.innerHTML = html;
            container.classList.add('active');
        }
        
        // Add item to cart with selected batch
        function addItemToCart(item, batch) {
            const maxQty = batch.quantity || 0;
            
            if (maxQty <= 0) {
                alert('Ce lot est en rupture de stock.');
                return;
            }
            
            // Check if item+batch combo already in cart
            let existingIndex = -1;
            for (let i = 0; i < cart.length; i++) {
                if (cart[i].itemID === item.itemID && cart[i].batchID === batch.batchID) {
                    existingIndex = i;
                    break;
                }
            }
            
            if (existingIndex >= 0) {
                // Increase quantity if not exceeding stock
                if (cart[existingIndex].quantity < maxQty) {
                    cart[existingIndex].quantity++;
                } else {
                    alert('Stock maximum atteint pour ce lot.');
                    return;
                }
            } else {
                // Add new item
                cart.push({
                    itemID: item.itemID,
                    batchID: batch.batchID,
                    itemName: item.itemName || 'Produit inconnu',
                    batchNumber: batch.batchNumber || 'Lot-' + batch.batchID,
                    unitPrice: item.unitPrice || 0,
                    quantity: 1,
                    maxStock: maxQty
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
                container.innerHTML = '<div class="empty-cart">' +
                    '<div class="empty-cart-icon">🛒</div>' +
                    '<p style="font-size: 18px; font-weight: 600; margin-bottom: 8px;">Le panier est vide</p>' +
                    '<p style="font-size: 14px;">Recherchez et ajoutez des articles pour commencer.</p>' +
                    '</div>';
                countEl.textContent = '0 article';
                return;
            }
            
            let html = '';
            let totalItems = 0;
            
            for (let i = 0; i < cart.length; i++) {
                const item = cart[i];
                totalItems += item.quantity;
                
                html += '<div class="cart-item">' +
                    '<div class="cart-item-info">' +
                    '<div class="cart-item-name">' + escapeHtml(item.itemName) + '</div>' +
                    '<div class="cart-item-batch">Lot : ' + escapeHtml(item.batchNumber) + '</div>' +
                    '<div class="cart-item-stock">Disponible : ' + item.maxStock + ' unités</div>' +
                    '</div>' +
                    '<input type="number" class="qty-input" value="' + item.quantity + '" min="1" max="' + item.maxStock + '" onchange="updateQuantity(' + i + ', this.value)">' +
                    '<div class="price-display">' + item.unitPrice.toLocaleString('fr-FR') + ' FCFA</div>' +
                    '<div class="price-display">' + (item.quantity * item.unitPrice).toLocaleString('fr-FR') + ' FCFA</div>' +
                    '<button class="remove-btn" onclick="removeFromCart(' + i + ')">×</button>' +
                    '</div>';
            }
            
            container.innerHTML = html;
            countEl.textContent = totalItems + ' article' + (totalItems !== 1 ? 's' : '');
            
            updateCheckoutButton();
        }
        
        // Update quantity
        function updateQuantity(index, newQty) {
            const qty = parseInt(newQty);
            if (isNaN(qty) || qty < 1) {
                cart[index].quantity = 1;
            } else if (qty > cart[index].maxStock) {
                alert('La quantité dépasse le stock disponible.');
                cart[index].quantity = cart[index].maxStock;
            } else {
                cart[index].quantity = qty;
            }
            renderCart();
            updateTotals();
        }
        
        // Remove from cart
        function removeFromCart(index) {
            if (confirm('Retirer cet article du panier ?')) {
                cart.splice(index, 1);
                renderCart();
                updateTotals();
            }
        }
        
        // Update totals
        function updateTotals() {
            let subtotal = 0;
            for (let item of cart) {
                subtotal += item.quantity * item.unitPrice;
            }
            
            const taxRate = parseFloat(document.getElementById('taxRate').value) || 0;
            const tax = subtotal * (taxRate / 100);
            const discount = parseFloat(document.getElementById('discountAmount').value) || 0;
            const grandTotal = subtotal + tax - discount;
            
            document.getElementById('subtotalDisplay').textContent = Math.round(subtotal).toLocaleString('fr-FR') + ' FCFA';
            document.getElementById('taxDisplay').textContent = Math.round(tax).toLocaleString('fr-FR') + ' FCFA';
            document.getElementById('grandTotalDisplay').textContent = Math.round(Math.max(0, grandTotal)).toLocaleString('fr-FR') + ' FCFA';
        }
        
        // Update checkout button state
        function updateCheckoutButton() {
            const btn = document.getElementById('checkoutBtn');
            const typedName = (document.getElementById('customerSearch').value || '').trim();
            btn.disabled = (!selectedCustomer && !typedName) || cart.length === 0;
        }
        
        // Process checkout
        function processCheckout() {
            const typedName = (document.getElementById('customerSearch').value || '').trim();
            if (!selectedCustomer && !typedName) {
                alert('Veuillez sélectionner ou saisir le nom du client !');
                return;
            }
            
            if (cart.length === 0) {
                alert('Le panier est vide !');
                return;
            }
            
            // Prepare order items in the exact format SalesDAO expects
            const orderItems = cart.map(item => ({
                itemID: item.itemID,
                batchID: item.batchID,
                quantity: item.quantity,
                unitPrice: item.unitPrice,
                discount: 0.0
            }));
            
            // Prepare order data
            const orderData = {
                customerID: selectedCustomer ? selectedCustomer.customerID : '',
                customerName: selectedCustomer ? selectedCustomer.customerName : typedName,
                deliveryDate: document.getElementById('deliveryDate').value,
                taxRate: parseFloat(document.getElementById('taxRate').value),
                discountAmount: parseFloat(document.getElementById('discountAmount').value) || 0,
                notes: document.getElementById('notes').value,
                orderItems: JSON.stringify(orderItems),
                autoApprove: 'true'
            };
            
            // Validate data
            if (!orderData.customerID && !orderData.customerName) {
                alert('Nom du client requis !');
                return;
            }
            
            // Disable checkout button and show loading
            const checkoutBtn = document.getElementById('checkoutBtn');
            checkoutBtn.disabled = true;
            const originalText = checkoutBtn.textContent;
            checkoutBtn.textContent = 'Traitement...';
            
            // Send order to server
            const formData = new FormData();
            Object.keys(orderData).forEach(key => {
                if (orderData[key] !== null && orderData[key] !== undefined) {
                    formData.append(key, orderData[key]);
                }
            });
            
            fetch('${pageContext.request.contextPath}/sales/order', {
                method: 'POST',
                body: formData
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                return response.json();
            })
            .then(result => {
                if (result.success) {
                    currentOrderId = result.orderID;
                    const totalAmount = result.totalAmount || 0;
                    document.getElementById('successMessage').textContent = 
                        'Commande n° ' + result.orderID + ' enregistrée. Total : ' + totalAmount.toLocaleString('fr-FR') + ' FCFA';
                    document.getElementById('successModal').style.display = 'flex';
                    
                    // Clear cart
                    cart = [];
                    selectedCustomer = null;
                    renderCart();
                    updateTotals();
                    
                    // Reset form
                    document.getElementById('customerSearch').value = '';
                    document.getElementById('customerInfoDisplay').style.display = 'none';
                    document.getElementById('noCustomerWarning').style.display = 'block';
                    document.getElementById('taxRate').value = '0';
                    document.getElementById('discountAmount').value = '0';
                    document.getElementById('deliveryDate').value = '';
                    document.getElementById('notes').value = '';
                    
                } else {
                    document.getElementById('errorMessage').textContent = result.message || 'Une erreur est survenue.';
                    document.getElementById('errorModal').style.display = 'flex';
                }
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById('errorMessage').textContent = 'Erreur lors du traitement de la vente. Veuillez réessayer.';
                document.getElementById('errorModal').style.display = 'flex';
            })
            .finally(() => {
                checkoutBtn.disabled = false;
                checkoutBtn.textContent = originalText;
            });
        }
        
        // Close success modal
        function closeSuccessModal() {
            document.getElementById('successModal').style.display = 'none';
        }
        
        // Close error modal
        function closeErrorModal() {
            document.getElementById('errorModal').style.display = 'none';
        }
        
        // Print receipt
        function printReceipt() {
            if (currentOrderId) {
                window.open('${pageContext.request.contextPath}/sales/receipt?orderId=' + currentOrderId, '_blank');
            }
            closeSuccessModal();
        }
        
        // Start new sale
        function newSale() {
            closeSuccessModal();
            // Cart already cleared, just need to reset customer
            document.getElementById('customerSearch').value = '';
            document.getElementById('customerInfoDisplay').style.display = 'none';
            document.getElementById('noCustomerWarning').style.display = 'block';
        }
        
        // Close dropdowns when clicking outside
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.search-wrapper')) {
                document.querySelectorAll('.suggestions-list').forEach(function(list) {
                    list.classList.remove('active');
                });
            }
        });
        
        // Initialize with current date for delivery date
        document.addEventListener('DOMContentLoaded', function() {
            const today = new Date().toISOString().split('T')[0];
            const deliveryDateInput = document.getElementById('deliveryDate');
            if (deliveryDateInput) {
                deliveryDateInput.value = today;
                deliveryDateInput.min = today;
            }
            
            // Check for success/error messages in URL
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.has('success')) {
                alert('Succès : ' + urlParams.get('success'));
            }
            if (urlParams.has('error')) {
                alert('Erreur : ' + urlParams.get('error'));
            }
        });
        
        // Helper for safe HTML
        function escapeHtml(text) {
            if (text === null || text === undefined) return '';
            const map = {
                '&': '&amp;',
                '<': '&lt;',
                '>': '&gt;',
                '"': '&quot;',
                "'": '&#039;'
            };
            return String(text).replace(/[&<>"']/g, m => map[m]);
        }
    </script>
</body>
</html>