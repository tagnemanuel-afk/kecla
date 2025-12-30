<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Details - Stock Management System</title>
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
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid var(--border);
        }
        
        .page-title {
            font-family: 'Literata', serif;
            font-size: 28px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .page-subtitle {
            font-size: 16px;
            color: var(--text-muted);
            margin-top: 4px;
        }
        
        .actions {
            display: flex;
            gap: 12px;
        }
        
        .btn {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            font-family: 'Manrope', sans-serif;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            text-decoration: none;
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
        
        .btn-success {
            background: var(--success);
            color: white;
        }
        
        .btn-success:hover {
            background: #047857;
        }
        
        .btn-warning {
            background: var(--warning);
            color: white;
        }
        
        .btn-warning:hover {
            background: #D97706;
        }
        
        .btn-danger {
            background: var(--error);
            color: white;
        }
        
        .btn-danger:hover {
            background: #B91C1C;
        }
        
        /* Alerts */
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
        
        .alert-info {
            background: rgba(59, 130, 246, 0.1);
            border: 2px solid var(--info);
            color: var(--info);
        }
        
        /* Order Overview */
        .overview-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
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
            font-size: 18px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .info-grid {
            display: grid;
            gap: 12px;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            padding: 8px 0;
            border-bottom: 1px solid rgba(0,0,0,0.05);
        }
        
        .info-row:last-child {
            border-bottom: none;
        }
        
        .info-label {
            font-weight: 600;
            color: var(--text-muted);
        }
        
        .info-value {
            font-weight: 600;
            color: var(--text);
        }
        
        .status-badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-approved {
            background: rgba(59, 130, 246, 0.1);
            color: var(--info);
        }
        
        .status-completed {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        /* Items Table */
        .items-card {
            margin-bottom: 30px;
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        .items-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .items-table th {
            background: rgba(44, 95, 93, 0.05);
            padding: 16px;
            text-align: left;
            font-weight: 600;
            color: var(--primary);
            border-bottom: 2px solid var(--border);
            font-size: 14px;
        }
        
        .items-table td {
            padding: 16px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
        }
        
        .items-table tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .item-name {
            font-weight: 600;
        }
        
        .item-batch {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        .text-right {
            text-align: right;
        }
        
        .text-center {
            text-align: center;
        }
        
        /* Totals Section */
        .totals-section {
            background: rgba(44, 95, 93, 0.05);
            border-radius: 8px;
            padding: 20px;
            margin-top: 20px;
        }
        
        .total-row {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
            font-size: 15px;
        }
        
        .total-row.grand-total {
            border-top: 3px solid var(--primary);
            padding-top: 16px;
            font-size: 20px;
            font-weight: 700;
            color: var(--primary);
            margin-top: 8px;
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
        
        /* Invoice Section */
        .invoice-section {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 2px solid var(--border);
        }
        
        .invoice-actions {
            display: flex;
            gap: 12px;
            margin-top: 16px;
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-icon {
            font-size: 64px;
            margin-bottom: 16px;
            opacity: 0.3;
        }
        
        /* Responsive */
        @media (max-width: 768px) {
            .header {
                flex-direction: column;
                gap: 16px;
                align-items: stretch;
            }
            
            .actions {
                flex-wrap: wrap;
                justify-content: center;
            }
            
            .overview-grid {
                grid-template-columns: 1fr;
            }
            
            .items-table th, 
            .items-table td {
                padding: 12px 8px;
                font-size: 12px;
            }
            
            .btn {
                padding: 10px 16px;
                font-size: 13px;
            }
        }
        
        /* Loading */
        .loading {
            text-align: center;
            padding: 40px;
            color: var(--text-muted);
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <div>
                <h1 class="page-title">Order #${orderDetails.order.salesOrderID}</h1>
                <div class="page-subtitle">
                    Created on ${orderDetails.order.orderDate} by ${orderDetails.order.createdBy}
                </div>
            </div>
            <div class="actions">
                <a href="${pageContext.request.contextPath}/sales/list" class="btn btn-outline">
                    ← Back to Orders
                </a>
                <a href="${pageContext.request.contextPath}/sales/receipt?orderId=${orderDetails.order.salesOrderID}" 
                   target="_blank" 
                   class="btn btn-secondary">
                    🖨 Print Receipt
                </a>
                <a href="${pageContext.request.contextPath}/sales" class="btn btn-primary">
                    🛒 New Sale
                </a>
            </div>
        </div>
        
        <!-- Success/Error Messages -->
        <c:if test="${not empty sessionScope.success}">
            <div class="alert alert-success">
                <span style="font-size: 20px;">✓</span>
                <span>${sessionScope.success}</span>
            </div>
            <c:remove var="success" scope="session"/>
        </c:if>
        
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-error">
                <span style="font-size: 20px;">✕</span>
                <span>${sessionScope.error}</span>
            </div>
            <c:remove var="error" scope="session"/>
        </c:if>
        
        <!-- Order Status Alert -->
        <c:choose>
            <c:when test="${orderDetails.order.status == 'Pending'}">
                <div class="alert alert-info">
                    <span style="font-size: 20px;">⏳</span>
                    <span>This order is <strong>Pending</strong> approval. Approve it to proceed with fulfillment.</span>
                </div>
            </c:when>
            <c:when test="${orderDetails.order.status == 'Approved'}">
                <div class="alert alert-success">
                    <span style="font-size: 20px;">✅</span>
                    <span>This order is <strong>Approved</strong> and ready for fulfillment.</span>
                </div>
            </c:when>
            <c:when test="${orderDetails.order.status == 'Completed'}">
                <div class="alert alert-success">
                    <span style="font-size: 20px;">🎉</span>
                    <span>This order has been <strong>Completed</strong> successfully.</span>
                </div>
            </c:when>
            <c:when test="${orderDetails.order.status == 'Cancelled'}">
                <div class="alert alert-error">
                    <span style="font-size: 20px;">❌</span>
                    <span>This order has been <strong>Cancelled</strong>.</span>
                </div>
            </c:when>
        </c:choose>
        
        <!-- Order Overview -->
        <div class="overview-grid">
            <!-- Order Details -->
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Order Details</h2>
                    <span class="status-badge status-${orderDetails.order.status.toLowerCase()}">
                        ${orderDetails.order.status}
                    </span>
                </div>
                <div class="info-grid">
                    <div class="info-row">
                        <span class="info-label">Order ID:</span>
                        <span class="info-value">#${orderDetails.order.salesOrderID}</span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Order Date:</span>
                        <span class="info-value">${orderDetails.order.orderDate}</span>
                    </div>
                    <c:if test="${not empty orderDetails.order.deliveryDate}">
                        <div class="info-row">
                            <span class="info-label">Delivery Date:</span>
                            <span class="info-value">${orderDetails.order.deliveryDate}</span>
                        </div>
                    </c:if>
                    <div class="info-row">
                        <span class="info-label">Created By:</span>
                        <span class="info-value">${orderDetails.order.createdBy}</span>
                    </div>
                    <c:if test="${not empty orderDetails.order.notes}">
                        <div class="info-row">
                            <span class="info-label">Notes:</span>
                            <span class="info-value">${orderDetails.order.notes}</span>
                        </div>
                    </c:if>
                </div>
            </div>
            
            <!-- Customer Details -->
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Customer Details</h2>
                </div>
                <div class="info-grid">
                    <div class="info-row">
                        <span class="info-label">Name:</span>
                        <span class="info-value">${orderDetails.customer.customerName}</span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Type:</span>
                        <span class="info-value">${orderDetails.customer.customerType}</span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Phone:</span>
                        <span class="info-value">${orderDetails.customer.phone}</span>
                    </div>
                    <c:if test="${not empty orderDetails.customer.email}">
                        <div class="info-row">
                            <span class="info-label">Email:</span>
                            <span class="info-value">${orderDetails.customer.email}</span>
                        </div>
                    </c:if>
                    <div class="info-row">
                        <span class="info-label">Credit Limit:</span>
                        <span class="info-value">$${orderDetails.customer.creditLimit}</span>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Order Items -->
        <div class="card items-card">
            <div class="card-header">
                <h2 class="card-title">Order Items (${orderDetails.itemCount})</h2>
            </div>
            <div class="table-container">
                <c:choose>
                    <c:when test="${not empty orderDetails.items}">
                        <table class="items-table">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Item</th>
                                    <th>Batch</th>
                                    <th class="text-center">Quantity</th>
                                    <th class="text-right">Unit Price</th>
                                    <th class="text-right">Discount</th>
                                    <th class="text-right">Total</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${orderDetails.items}" varStatus="status">
                                    <tr>
                                        <td class="text-center">${status.index + 1}</td>
                                        <td>
                                            <div class="item-name">
                                                <c:set var="itemDetails" value="${stockDAO.getItemDetails(item.itemID)}" />
                                                ${itemDetails.itemName}
                                            </div>
                                            <div class="item-batch">
                                                Barcode: ${itemDetails.barcode}
                                            </div>
                                        </td>
                                        <td>
                                            <c:set var="batchDetails" value="${stockDAO.getBatchDetails(item.batchID)}" />
                                            ${batchDetails.batchNumber}
                                            <div class="item-batch">
                                                Expires: ${batchDetails.expirationDate}
                                            </div>
                                        </td>
                                        <td class="text-center">${item.quantity}</td>
                                        <td class="text-right">$${item.unitPrice}</td>
                                        <td class="text-right">$${item.discount}</td>
                                        <td class="text-right">
                                            <strong>$${item.totalPrice}</strong>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                        
                        <!-- Totals -->
                        <div class="totals-section">
                            <div class="total-row">
                                <span class="total-label">Subtotal:</span>
                                <span class="total-value">$${orderDetails.order.subtotal}</span>
                            </div>
                            <div class="total-row">
                                <span class="total-label">Tax:</span>
                                <span class="total-value">$${orderDetails.order.tax}</span>
                            </div>
                            <c:if test="${orderDetails.order.discount > 0}">
                                <div class="total-row">
                                    <span class="total-label">Order Discount:</span>
                                    <span class="total-value">-$${orderDetails.order.discount}</span>
                                </div>
                            </c:if>
                            <div class="total-row grand-total">
                                <span class="total-label">TOTAL AMOUNT:</span>
                                <span class="total-value">$${orderDetails.order.totalAmount}</span>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="empty-state">
                            <div class="empty-icon">📦</div>
                            <h3>No Items Found</h3>
                            <p>This order doesn't contain any items.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
        
        <!-- Actions -->
        <div class="card">
            <div class="card-header">
                <h2 class="card-title">Order Actions</h2>
            </div>
            <div class="actions" style="display: flex; flex-wrap: wrap; gap: 12px;">
                <c:choose>
                    <c:when test="${orderDetails.order.status == 'Pending'}">
                        <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display: inline;">
                            <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                            <input type="hidden" name="action" value="APPROVE">
                            <button type="submit" class="btn btn-success" 
                                    onclick="return confirm('Approve this order?')">
                                ✓ Approve Order
                            </button>
                        </form>
                        <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display: inline;">
                            <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                            <input type="hidden" name="action" value="CANCEL">
                            <button type="submit" class="btn btn-danger" 
                                    onclick="return confirm('Cancel this order? This action cannot be undone.')">
                                ✕ Cancel Order
                            </button>
                        </form>
                    </c:when>
                    
                    <c:when test="${orderDetails.order.status == 'Approved'}">
                        <a href="#" class="btn btn-primary" onclick="showFulfillModal()">
                            🚚 Fulfill Order
                        </a>
                        <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display: inline;">
                            <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                            <input type="hidden" name="action" value="COMPLETE">
                            <button type="submit" class="btn btn-success" 
                                    onclick="return confirm('Mark this order as complete?')">
                                ✓ Mark Complete
                            </button>
                        </form>
                        <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display: inline;">
                            <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                            <input type="hidden" name="action" value="CANCEL">
                            <button type="submit" class="btn btn-danger" 
                                    onclick="return confirm('Cancel this order? This action cannot be undone.')">
                                ✕ Cancel Order
                            </button>
                        </form>
                    </c:when>
                    
                    <c:when test="${orderDetails.order.status == 'Completed'}">
                        <c:if test="${empty invoice}">
                            <a href="${pageContext.request.contextPath}/sales/invoice?orderId=${orderDetails.order.salesOrderID}" 
                               class="btn btn-warning">
                                📄 Generate Invoice
                            </a>
                        </c:if>
                        <c:if test="${not empty invoice}">
                            <a href="${pageContext.request.contextPath}/invoices/view?id=${invoice.invoiceID}" 
                               class="btn btn-info">
                                💰 View Invoice
                            </a>
                            <button class="btn btn-success" onclick="showPaymentModal()">
                                💳 Process Payment
                            </button>
                        </c:if>
                    </c:when>
                </c:choose>
            </div>
        </div>
        
        <!-- Invoice Section -->
        <c:if test="${not empty invoice}">
            <div class="invoice-section">
                <h2 style="color: var(--primary); margin-bottom: 16px;">Invoice Information</h2>
                <div class="card">
                    <div class="info-grid">
                        <div class="info-row">
                            <span class="info-label">Invoice #:</span>
                            <span class="info-value">#${invoice.invoiceID}</span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Invoice Date:</span>
                            <span class="info-value">${invoice.invoiceDate}</span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Due Date:</span>
                            <span class="info-value">${invoice.dueDate}</span>
                            <c:if test="${invoice.isOverdue}">
                                <span style="color: var(--error); font-weight: bold;">(OVERDUE)</span>
                            </c:if>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Total Amount:</span>
                            <span class="info-value">$${invoice.totalAmount}</span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Amount Paid:</span>
                            <span class="info-value">$${invoice.amountPaid}</span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Balance:</span>
                            <span class="info-value">
                                <strong>$${invoice.balance}</strong>
                            </span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Status:</span>
                            <span class="info-value">
                                <c:choose>
                                    <c:when test="${invoice.status == 'Paid'}">
                                        <span style="color: var(--success); font-weight: bold;">PAID</span>
                                    </c:when>
                                    <c:when test="${invoice.status == 'PartiallyPaid'}">
                                        <span style="color: var(--warning); font-weight: bold;">PARTIALLY PAID</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="color: var(--error); font-weight: bold;">UNPAID</span>
                                    </c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </div>
                </div>
            </div>
        </c:if>
    </div>
    
    <!-- Modals -->
    <div id="fulfillModal" class="modal" style="display: none; position: fixed; top: 0; left: 0; right: 0; bottom: 0; background: rgba(0,0,0,0.5); z-index: 1000; justify-content: center; align-items: center;">
        <div style="background: white; padding: 30px; border-radius: 12px; max-width: 500px; width: 90%;">
            <h2 style="color: var(--primary); margin-bottom: 20px;">Fulfill Order</h2>
            <form id="fulfillForm" action="${pageContext.request.contextPath}/sales/order/fulfill" method="post">
                <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                
                <div style="margin-bottom: 16px;">
                    <label style="display: block; font-weight: 600; margin-bottom: 8px;">Location</label>
                    <select name="locationId" required style="width: 100%; padding: 12px; border: 2px solid var(--border); border-radius: 8px;">
                        <option value="">Select Location</option>
                        <!-- Locations would be loaded via AJAX -->
                    </select>
                </div>
                
                <div style="margin-bottom: 16px;">
                    <label style="display: block; font-weight: 600; margin-bottom: 8px;">Dispatched By</label>
                    <input type="text" name="dispatchedBy" value="${sessionScope.username}" required 
                           style="width: 100%; padding: 12px; border: 2px solid var(--border); border-radius: 8px;">
                </div>
                
                <div style="margin-bottom: 24px;">
                    <label style="display: block; font-weight: 600; margin-bottom: 8px;">Destination</label>
                    <input type="text" name="destination" value="${orderDetails.customer.address}" required 
                           style="width: 100%; padding: 12px; border: 2px solid var(--border); border-radius: 8px;">
                </div>
                
                <div style="display: flex; gap: 12px; justify-content: flex-end;">
                    <button type="button" class="btn btn-outline" onclick="closeModal('fulfillModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary">Dispatch Items</button>
                </div>
            </form>
        </div>
    </div>
    
    <script>
        // Modal functions
        function showFulfillModal() {
            document.getElementById('fulfillModal').style.display = 'flex';
        }
        
        function closeModal(modalId) {
            document.getElementById(modalId).style.display = 'none';
        }
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const modals = document.getElementsByClassName('modal');
            for (let modal of modals) {
                if (event.target === modal) {
                    modal.style.display = 'none';
                }
            }
        };
        
        // Load locations for fulfill modal
        function loadLocations() {
            fetch('${pageContext.request.contextPath}/locations/active')
                .then(response => response.text())
                .then(html => {
                    const select = document.querySelector('#fulfillModal select[name="locationId"]');
                    select.innerHTML = '<option value="">Select Location</option>' + html;
                });
        }
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            // Load locations if needed
            if (document.getElementById('fulfillModal')) {
                loadLocations();
            }
        });
        
        // Payment modal function
        function showPaymentModal() {
            const invoiceBalance = ${invoice != null ? invoice.balance : 0};
            const amount = prompt('Enter payment amount:', invoiceBalance);
            if (amount && !isNaN(amount) && amount > 0) {
                const paymentMethod = prompt('Enter payment method (Cash, Card, etc.):', 'Cash');
                if (paymentMethod) {
                    // Submit payment form
                    const form = document.createElement('form');
                    form.method = 'post';
                    form.action = '${pageContext.request.contextPath}/sales/payment';
                    
                    const invoiceId = document.createElement('input');
                    invoiceId.type = 'hidden';
                    invoiceId.name = 'invoiceId';
                    invoiceId.value = '${invoice.invoiceID}';
                    form.appendChild(invoiceId);
                    
                    const amountInput = document.createElement('input');
                    amountInput.type = 'hidden';
                    amountInput.name = 'amount';
                    amountInput.value = amount;
                    form.appendChild(amountInput);
                    
                    const methodInput = document.createElement('input');
                    methodInput.type = 'hidden';
                    methodInput.name = 'paymentMethod';
                    methodInput.value = paymentMethod;
                    form.appendChild(methodInput);
                    
                    document.body.appendChild(form);
                    form.submit();
                }
            }
        }
    </script>
</body>
</html>