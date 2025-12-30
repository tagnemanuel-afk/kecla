<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>New Sale</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
    <style>
        .cart-item { border-bottom: 1px solid #dee2e6; padding: 10px 0; }
        .cart-item:last-child { border-bottom: none; }
        .item-search-results { max-height: 300px; overflow-y: auto; }
        .customer-card { cursor: pointer; }
        .customer-card:hover { background-color: #f8f9fa; }
        .item-card { cursor: pointer; }
        .item-card:hover { background-color: #e9ecef; }
        #saleCart { min-height: 200px; }
        .batch-select { max-height: 150px; overflow-y: auto; }
        .sticky-summary { position: sticky; top: 20px; }
        @media print {
            .no-print { display: none !important; }
            .print-only { display: block !important; }
        }
    </style>
</head>
<body>
    <div class="container-fluid">
        <!-- Header -->
        <div class="row mb-4 no-print">
            <div class="col-12">
                <h2 class="text-center"><i class="bi bi-cart-plus"></i> New Sale</h2>
                <hr>
            </div>
        </div>

        <div class="row">
            <!-- Left Column: Customer & Item Selection -->
            <div class="col-md-8">
                <!-- Customer Selection -->
                <div class="card mb-4">
                    <div class="card-header bg-primary text-white">
                        <h5 class="mb-0"><i class="bi bi-person"></i> Select Customer</h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="input-group mb-3">
                                    <input type="text" class="form-control" id="customerSearch" 
                                           placeholder="Search customer by name..." 
                                           onkeyup="searchCustomers(this.value)">
                                    <button class="btn btn-outline-secondary" type="button" 
                                            onclick="searchCustomers(document.getElementById('customerSearch').value)">
                                        <i class="bi bi-search"></i>
                                    </button>
                                </div>
                                <div id="customerSearchResults" class="item-search-results">
                                    <div class="list-group">
                                        <c:forEach var="customer" items="${customers}">
                                            <a href="#" class="list-group-item list-group-item-action customer-card"
                                               onclick="selectCustomer(${customer.customerID}, '${customer.customerName}', '${customer.phone}', ${customer.creditLimit})">
                                                <div class="d-flex w-100 justify-content-between">
                                                    <h6 class="mb-1">${customer.customerName}</h6>
                                                    <small>${customer.customerType}</small>
                                                </div>
                                                <p class="mb-1">${customer.phone}</p>
                                                <small>Credit Limit: $${customer.creditLimit}</small>
                                            </a>
                                        </c:forEach>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div id="selectedCustomer" class="alert alert-info" style="display: none;">
                                    <h5>Selected Customer</h5>
                                    <p><strong>Name:</strong> <span id="selectedCustomerName"></span></p>
                                    <p><strong>Phone:</strong> <span id="selectedCustomerPhone"></span></p>
                                    <p><strong>Available Credit:</strong> $<span id="selectedCustomerCredit"></span></p>
                                    <input type="hidden" name="customerId" id="customerId">
                                    <button type="button" class="btn btn-sm btn-outline-danger" onclick="clearCustomer()">
                                        <i class="bi bi-x-circle"></i> Change Customer
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Item Search -->
                <div class="card mb-4">
                    <div class="card-header bg-success text-white">
                        <h5 class="mb-0"><i class="bi bi-box-seam"></i> Search & Add Items</h5>
                    </div>
                    <div class="card-body">
                        <div class="row mb-3">
                            <div class="col-md-8">
                                <div class="input-group">
                                    <input type="text" class="form-control" id="itemSearch" 
                                           placeholder="Search items by name or code..." 
                                           onkeyup="searchItems(this.value)">
                                    <button class="btn btn-outline-success" type="button" 
                                            onclick="searchItems(document.getElementById('itemSearch').value)">
                                        <i class="bi bi-search"></i>
                                    </button>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <select class="form-select" id="categoryFilter" onchange="searchItems()">
                                    <option value="0">All Categories</option>
                                    <!-- Categories will be loaded dynamically -->
                                </select>
                            </div>
                        </div>
                        
                        <div id="itemSearchResults" class="item-search-results">
                            <div class="row row-cols-1 row-cols-md-2 g-3">
                                <c:forEach var="item" items="${availableItems}">
                                    <div class="col">
                                        <div class="card item-card" onclick="showItemDetails(${item.itemID})">
                                            <div class="card-body">
                                                <h6 class="card-title">${item.itemName}</h6>
                                                <p class="card-text mb-1">
                                                    <small class="text-muted">Code: ${item.itemCode}</small><br>
                                                    <small class="text-muted">Category: ${item.categoryName}</small>
                                                </p>
                                                <div class="d-flex justify-content-between align-items-center">
                                                    <span class="text-success fw-bold">$${item.sellingPrice}</span>
                                                    <span class="badge bg-info">Stock: ${item.availableStock}</span>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Right Column: Sale Cart -->
            <div class="col-md-4">
                <div class="card sticky-summary">
                    <div class="card-header bg-warning">
                        <h5 class="mb-0"><i class="bi bi-cart"></i> Sale Cart</h5>
                    </div>
                    <div class="card-body">
                        <div id="saleCart" class="mb-3">
                            <c:if test="${empty sessionScope.saleCart}">
                                <div class="text-center text-muted py-4">
                                    <i class="bi bi-cart-x display-4"></i>
                                    <p class="mt-2">No items in cart</p>
                                </div>
                            </c:if>
                            <c:forEach var="item" items="${sessionScope.saleCart}" varStatus="status">
                                <div class="cart-item">
                                    <div class="d-flex justify-content-between">
                                        <div>
                                            <h6 class="mb-1">${item.itemName}</h6>
                                            <small class="text-muted">
                                                Batch: ${item.batchNumber} | 
                                                Qty: <span id="qty${status.index}">${item.quantity}</span> x $${item.unitPrice}
                                            </small>
                                        </div>
                                        <div class="text-end">
                                            <div class="fw-bold">$${item.total}</div>
                                            <small class="text-danger">Disc: $${item.discount}</small>
                                        </div>
                                    </div>
                                    <div class="mt-2 d-flex gap-2">
                                        <button class="btn btn-sm btn-outline-primary" 
                                                onclick="editItem(${status.index})">
                                            <i class="bi bi-pencil"></i>
                                        </button>
                                        <button class="btn btn-sm btn-outline-danger" 
                                                onclick="removeItem(${status.index})">
                                            <i class="bi bi-trash"></i>
                                        </button>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>

                        <!-- Cart Summary -->
                        <div class="border-top pt-3">
                            <div class="row mb-2">
                                <div class="col-6">Subtotal:</div>
                                <div class="col-6 text-end">$<span id="cartSubtotal">${sessionScope.cartSubtotal != null ? sessionScope.cartSubtotal : 0}</span></div>
                            </div>
                            <div class="row mb-2">
                                <div class="col-6">Discount:</div>
                                <div class="col-6 text-end">$<span id="cartDiscount">${sessionScope.cartDiscount != null ? sessionScope.cartDiscount : 0}</span></div>
                            </div>
                            <div class="row mb-2">
                                <div class="col-6">Tax (10%):</div>
                                <div class="col-6 text-end">$<span id="cartTax">0</span></div>
                            </div>
                            <div class="row mb-3 fw-bold fs-5">
                                <div class="col-6">Total:</div>
                                <div class="col-6 text-end text-success">$<span id="cartTotal">0</span></div>
                            </div>
                            <div class="row">
                                <div class="col-12">
                                    <button class="btn btn-primary w-100 mb-2" onclick="showOrderForm()" 
                                            ${empty sessionScope.saleCart ? 'disabled' : ''}>
                                        <i class="bi bi-check-circle"></i> Process Sale
                                    </button>
                                    <button class="btn btn-outline-secondary w-100" onclick="clearCart()">
                                        <i class="bi bi-x-circle"></i> Clear Cart
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modals -->
    <div class="modal fade" id="itemDetailsModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Add Item to Sale</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <form id="addItemForm">
                        <input type="hidden" id="modalItemId">
                        <input type="hidden" id="modalItemPrice">
                        
                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label class="form-label">Item Name</label>
                                <input type="text" class="form-control" id="modalItemName" readonly>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Available Stock</label>
                                <input type="text" class="form-control" id="modalItemStock" readonly>
                            </div>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label class="form-label">Location</label>
                                <select class="form-select" id="locationSelect" onchange="loadBatches()">
                                    <!-- Locations will be loaded dynamically -->
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Batch</label>
                                <div id="batchList" class="batch-select">
                                    <!-- Batches will be loaded dynamically -->
                                </div>
                            </div>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-md-4">
                                <label class="form-label">Quantity</label>
                                <input type="number" class="form-control" id="quantity" 
                                       min="1" value="1" onchange="calculateItemTotal()">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Unit Price</label>
                                <input type="number" class="form-control" id="unitPrice" 
                                       step="0.01" onchange="calculateItemTotal()">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Discount</label>
                                <input type="number" class="form-control" id="discount" 
                                       value="0" step="0.01" onchange="calculateItemTotal()">
                            </div>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label class="form-label">Subtotal</label>
                                <input type="text" class="form-control" id="subtotal" readonly>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Total</label>
                                <input type="text" class="form-control" id="itemTotal" readonly>
                            </div>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="addItemToCart()">Add to Cart</button>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="orderFormModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Complete Sale</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form action="${pageContext.request.contextPath}/sales/create" method="post">
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Customer</label>
                            <input type="text" class="form-control" id="finalCustomerName" readonly>
                            <input type="hidden" name="customerId" id="finalCustomerId">
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Delivery Date (Optional)</label>
                            <input type="date" class="form-control" name="deliveryDate">
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label class="form-label">Tax Rate (%)</label>
                                <input type="number" class="form-control" name="taxRate" 
                                       value="10" step="0.01" min="0" max="100">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Order Discount</label>
                                <input type="number" class="form-control" name="discountAmount" 
                                       value="0" step="0.01" min="0">
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Notes (Optional)</label>
                            <textarea class="form-control" name="notes" rows="3"></textarea>
                        </div>
                        
                        <div class="alert alert-info">
                            <h6>Order Summary</h6>
                            <p>Items: <span id="summaryItemCount">0</span></p>
                            <p>Subtotal: $<span id="summarySubtotal">0</span></p>
                            <p>Tax (10%): $<span id="summaryTax">0</span></p>
                            <p>Total: $<span id="summaryTotal">0</span></p>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary" name="action" value="save">
                            <i class="bi bi-save"></i> Save Order
                        </button>
                        <button type="submit" class="btn btn-success" name="action" value="print">
                            <i class="bi bi-printer"></i> Save & Print
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Global variables
        let selectedCustomer = null;
        
        // Customer Functions
        function searchCustomers(term) {
            if (term.length < 2) return;
            
            fetch('${pageContext.request.contextPath}/sales/searchCustomer?term=' + encodeURIComponent(term))
                .then(response => response.text())
                .then(html => {
                    document.getElementById('customerSearchResults').innerHTML = html;
                });
        }
        
        function selectCustomer(id, name, phone, creditLimit) {
            selectedCustomer = { id, name, phone, creditLimit };
            
            document.getElementById('selectedCustomerName').textContent = name;
            document.getElementById('selectedCustomerPhone').textContent = phone;
            document.getElementById('selectedCustomerCredit').textContent = creditLimit;
            document.getElementById('customerId').value = id;
            document.getElementById('selectedCustomer').style.display = 'block';
            
            // Update final form
            if (document.getElementById('finalCustomerId')) {
                document.getElementById('finalCustomerId').value = id;
                document.getElementById('finalCustomerName').value = name;
            }
        }
        
        function clearCustomer() {
            selectedCustomer = null;
            document.getElementById('selectedCustomer').style.display = 'none';
            document.getElementById('customerSearch').value = '';
            document.getElementById('customerId').value = '';
        }
        
        // Item Functions
        function searchItems(term = '') {
            const categoryId = document.getElementById('categoryFilter').value;
            let url = '${pageContext.request.contextPath}/sales/searchItem?term=' + encodeURIComponent(term);
            if (categoryId !== '0') {
                url += '&categoryId=' + categoryId;
            }
            
            fetch(url)
                .then(response => response.text())
                .then(html => {
                    document.getElementById('itemSearchResults').innerHTML = html;
                });
        }
        
        function showItemDetails(itemId) {
            // Load item details via AJAX
            fetch('${pageContext.request.contextPath}/items/getDetails?id=' + itemId)
                .then(response => response.json())
                .then(data => {
                    document.getElementById('modalItemId').value = data.id;
                    document.getElementById('modalItemName').value = data.name;
                    document.getElementById('modalItemPrice').value = data.price;
                    document.getElementById('modalItemStock').value = data.stock;
                    document.getElementById('unitPrice').value = data.price;
                    
                    // Load locations
                    loadLocations();
                    
                    // Calculate initial total
                    calculateItemTotal();
                    
                    // Show modal
                    new bootstrap.Modal(document.getElementById('itemDetailsModal')).show();
                });
        }
        
        function loadLocations() {
            fetch('${pageContext.request.contextPath}/locations/active')
                .then(response => response.text())
                .then(html => {
                    document.getElementById('locationSelect').innerHTML = html;
                    // Load batches for first location
                    if (document.getElementById('locationSelect').options.length > 0) {
                        loadBatches();
                    }
                });
        }
        
        function loadBatches() {
            const itemId = document.getElementById('modalItemId').value;
            const locationId = document.getElementById('locationSelect').value;
            
            if (!itemId || !locationId) return;
            
            fetch('${pageContext.request.contextPath}/sales/getItemBatches?itemId=' + itemId + '&locationId=' + locationId)
                .then(response => response.text())
                .then(html => {
                    document.getElementById('batchList').innerHTML = html;
                });
        }
        
        function calculateItemTotal() {
            const quantity = parseInt(document.getElementById('quantity').value) || 0;
            const unitPrice = parseFloat(document.getElementById('unitPrice').value) || 0;
            const discount = parseFloat(document.getElementById('discount').value) || 0;
            
            const subtotal = quantity * unitPrice;
            const total = subtotal - discount;
            
            document.getElementById('subtotal').value = subtotal.toFixed(2);
            document.getElementById('itemTotal').value = total.toFixed(2);
        }
        
        function addItemToCart() {
            const form = document.getElementById('addItemForm');
            const formData = new FormData(form);
            
            // Get selected batch
            const batchRadio = document.querySelector('input[name="batchId"]:checked');
            if (!batchRadio) {
                alert('Please select a batch');
                return;
            }
            
            formData.append('batchId', batchRadio.value);
            formData.append('itemId', document.getElementById('modalItemId').value);
            
            fetch('${pageContext.request.contextPath}/sales/addItem', {
                method: 'POST',
                body: formData
            })
            .then(response => {
                if (response.ok) {
                    location.reload();
                } else {
                    alert('Error adding item to cart');
                }
            });
        }
        
        function editItem(index) {
            // Load item details and show in modal for editing
            // Similar to showItemDetails but with existing values
        }
        
        function removeItem(index) {
            if (confirm('Remove this item from cart?')) {
                fetch('${pageContext.request.contextPath}/sales/removeItem?index=' + index, {
                    method: 'POST'
                })
                .then(response => {
                    if (response.ok) {
                        location.reload();
                    }
                });
            }
        }
        
        function clearCart() {
            if (confirm('Clear all items from cart?')) {
                fetch('${pageContext.request.contextPath}/sales/clearCart', {
                    method: 'POST'
                })
                .then(response => {
                    if (response.ok) {
                        location.reload();
                    }
                });
            }
        }
        
        function showOrderForm() {
            if (!selectedCustomer) {
                alert('Please select a customer first');
                return;
            }
            
            // Update summary
            const cartSubtotal = parseFloat(document.getElementById('cartSubtotal').textContent) || 0;
            const cartDiscount = parseFloat(document.getElementById('cartDiscount').textContent) || 0;
            const taxRate = 0.1; // 10%
            const tax = cartSubtotal * taxRate;
            const total = cartSubtotal + tax - cartDiscount;
            
            document.getElementById('summaryItemCount').textContent = 
                ${sessionScope.cartTotalItems != null ? sessionScope.cartTotalItems : 0};
            document.getElementById('summarySubtotal').textContent = cartSubtotal.toFixed(2);
            document.getElementById('summaryTax').textContent = tax.toFixed(2);
            document.getElementById('summaryTotal').textContent = total.toFixed(2);
            
            // Show modal
            new bootstrap.Modal(document.getElementById('orderFormModal')).show();
        }
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            // Load categories for filter
            loadCategories();
            
            // Calculate cart totals
            updateCartTotals();
        });
        
        function loadCategories() {
            fetch('${pageContext.request.contextPath}/categories/active')
                .then(response => response.text())
                .then(html => {
                    const categoryFilter = document.getElementById('categoryFilter');
                    const currentValue = categoryFilter.value;
                    categoryFilter.innerHTML = '<option value="0">All Categories</option>' + html;
                    categoryFilter.value = currentValue;
                });
        }
        
        function updateCartTotals() {
            const subtotal = parseFloat(${sessionScope.cartSubtotal != null ? sessionScope.cartSubtotal : 0});
            const discount = parseFloat(${sessionScope.cartDiscount != null ? sessionScope.cartDiscount : 0});
            const tax = subtotal * 0.1; // 10% tax
            const total = subtotal + tax - discount;
            
            document.getElementById('cartTax').textContent = tax.toFixed(2);
            document.getElementById('cartTotal').textContent = total.toFixed(2);
        }
    </script>
</body>
</html>