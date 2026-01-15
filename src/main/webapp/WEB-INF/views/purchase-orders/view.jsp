<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Purchase Order Details - StockFlow</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .order-details-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--primary);
            text-decoration: none;
            font-weight: 600;
        }
        
        .order-header {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
        }
        
        .order-info-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 32px;
        }
        
        .order-basic h1 {
            font-size: 28px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .order-meta {
            display: flex;
            gap: 24px;
            margin-top: 16px;
            flex-wrap: wrap;
        }
        
        .meta-item {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        
        .meta-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .meta-value {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
        }
        
        .order-status-card {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
        }
        
        .status-badge {
            display: inline-block;
            padding: 10px 20px;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 16px;
        }
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-approved {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .status-received {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .status-actions {
            margin-top: 16px;
        }
        
        .items-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 24px;
        }
        
        .section-header {
            padding: 24px 28px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
        }
        
        .items-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .items-table th {
            padding: 16px 28px;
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
            padding: 20px 28px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            color: var(--text);
        }
        
        .items-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .items-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .item-name {
            font-weight: 600;
        }
        
        .item-meta {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        .quantity-cell, .price-cell, .total-cell {
            font-family: 'DM Sans', monospace;
            font-weight: 600;
        }
        
        .total-cell {
            color: var(--primary);
        }
        
        .order-summary-section {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
        }
        
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 24px;
        }
        
        .summary-item {
            text-align: center;
        }
        
        .summary-value {
            font-size: 24px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 8px;
            font-family: 'Crimson Pro', serif;
        }
        
        .summary-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .notes-section {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            margin-top: 24px;
        }
        
        .notes-content {
            font-size: 14px;
            line-height: 1.6;
            color: var(--text);
            white-space: pre-wrap;
        }
        
        .notes-empty {
            color: var(--text-muted);
            font-style: italic;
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
        
        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
            border: 1px solid rgba(5, 150, 105, 0.2);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }
        
        .action-buttons {
            display: flex;
            gap: 12px;
        }
        
        .btn-approve {
            background: linear-gradient(135deg, var(--success) 0%, #10B981 100%);
            color: white;
        }
        
        .btn-approve:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(5, 150, 105, 0.2);
        }
        
        .btn-receive {
            background: linear-gradient(135deg, var(--secondary) 0%, #E8956F 100%);
            color: white;
        }
        
        .btn-receive:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(212, 165, 116, 0.2);
        }
        
        .btn-cancel {
            background: linear-gradient(135deg, var(--error) 0%, #EF4444 100%);
            color: white;
        }
        
        .btn-cancel:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(220, 38, 38, 0.2);
        }
        
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            display: none;
            align-items: center;
            justify-content: center;
            z-index: 1000;
            padding: 20px;
        }
        
        .modal-content {
            background: var(--surface);
            border-radius: 16px;
            padding: 32px;
            max-width: 500px;
            width: 100%;
        }
        
        .modal-title {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 16px;
            color: var(--text);
        }
        
        .modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 12px;
            margin-top: 24px;
        }
        
        .remove-item-btn {
            background: none;
            border: none;
            color: var(--error);
            font-size: 18px;
            cursor: pointer;
            padding: 0 4px;
            border-radius: 4px;
        }
        
        .remove-item-btn:hover {
            background: rgba(220, 38, 38, 0.1);
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <c:set var="orderData" value="${requestScope.orderData}" />
            <c:if test="${empty orderData or not orderData.success}">
                <c:redirect url="${pageContext.request.contextPath}/purchase-orders?error=Order not found" />
            </c:if>
            
            <c:set var="order" value="${orderData.order}" />
            <c:set var="supplier" value="${orderData.supplier}" />
            <c:set var="orderItems" value="${orderData.items}" />
            <c:set var="itemDetails" value="${orderData.itemDetails}" />
            
            <c:set var="statusClass">
                <c:choose>
                    <c:when test="${order.status == 'Pending'}">status-pending</c:when>
                    <c:when test="${order.status == 'Approved'}">status-approved</c:when>
                    <c:when test="${order.status == 'Received'}">status-received</c:when>
                    <c:when test="${order.status == 'Cancelled'}">status-cancelled</c:when>
                    <c:otherwise></c:otherwise>
                </c:choose>
            </c:set>
            
            <div class="order-details-container">
                <div class="page-actions">
                    <a href="${pageContext.request.contextPath}/purchase-orders" class="back-link">
                        ← Back to Purchase Orders
                    </a>
                    <div class="action-buttons">
                        <c:if test="${order.status == 'Pending'}">
                            <a href="${pageContext.request.contextPath}/purchase-orders/approve?id=${order.orderID}" 
                               class="btn btn-approve"
                               onclick="return confirm('Approve this purchase order?')">Approve Order</a>
                        </c:if>
                        <c:if test="${order.status == 'Approved'}">
                            <a href="${pageContext.request.contextPath}/purchase-orders/receive?id=${order.orderID}" 
                               class="btn btn-receive">Receive Order</a>
                        </c:if>
                        
                        <c:if test="${order.status != 'Received' and order.status != 'Cancelled'}">
                            <button onclick="showCancelModal()" class="btn btn-cancel">Cancel Order</button>
                        </c:if>
                    </div>
                </div>
                
                <c:if test="${not empty param.success}">
                    <div class="alert alert-success">
                        Purchase order ${param.success} successfully
                    </div>
                </c:if>
                
                <c:if test="${not empty param.error}">
                    <div class="alert alert-error">
                        ${param.error}
                    </div>
                </c:if>
                
                <div class="order-header">
                    <div class="order-info-grid">
                        <div class="order-basic">
                            <h1>Purchase Order #${order.orderID}</h1>
                            <div style="display: flex; align-items: center; gap: 16px; margin-top: 8px;">
                                <span class="status-badge ${statusClass}">${order.status}</span>
                                <div style="font-size: 14px; color: var(--text-muted);">
                                    Created: <fmt:formatDate value="${order.orderDate}" pattern="MMM dd, yyyy HH:mm" />
                                </div>
                            </div>
                            
                            <div class="order-meta">
                                <div class="meta-item">
                                    <span class="meta-label">Supplier</span>
                                    <span class="meta-value">
                                        <c:choose>
                                            <c:when test="${not empty supplier}">${supplier.supplierName}</c:when>
                                            <c:otherwise>Supplier #${order.supplierID}</c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                                
                                <c:if test="${not empty supplier and not empty supplier.contactPerson}">
                                    <div class="meta-item">
                                        <span class="meta-label">Contact</span>
                                        <span class="meta-value">${supplier.contactPerson}</span>
                                    </div>
                                </c:if>
                                
                                <div class="meta-item">
                                    <span class="meta-label">Created By</span>
                                    <span class="meta-value">${order.createdBy}</span>
                                </div>
                                
                                <c:if test="${not empty order.expectedDeliveryDate}">
                                    <div class="meta-item">
                                        <span class="meta-label">Expected Delivery</span>
                                        <span class="meta-value">
                                            <fmt:formatDate value="${order.expectedDeliveryDate}" pattern="MMM dd, yyyy" />
                                        </span>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                        
                        <div class="order-status-card">
                            <div class="status-badge ${statusClass}" style="margin-bottom: 0;">
                                ${order.status}
                            </div>
                            
                            <div style="margin-top: 16px;">
                                <div style="font-size: 13px; color: var(--text-muted); margin-bottom: 4px;">
                                    Order Value
                                </div>
                                <div style="font-size: 28px; font-weight: 700; color: var(--text);">
                                    <fmt:formatNumber value="${order.totalAmount}" type="currency" />
                                </div>
                            </div>
                            
                            <div class="status-actions">
                                <c:choose>
                                    <c:when test="${order.status == 'Pending'}">
                                        <div style="font-size: 12px; color: var(--warning); font-weight: 600;">
                                            Awaiting approval
                                        </div>
                                    </c:when>
                                    <c:when test="${order.status == 'Approved'}">
                                        <div style="font-size: 12px; color: var(--primary); font-weight: 600;">
                                            Ready for receiving
                                        </div>
                                    </c:when>
                                    <c:when test="${order.status == 'Received'}">
                                        <div style="font-size: 12px; color: var(--success); font-weight: 600;">
                                            Completed and received
                                        </div>
                                    </c:when>
                                    <c:when test="${order.status == 'Cancelled'}">
                                        <div style="font-size: 12px; color: var(--error); font-weight: 600;">
                                            Order cancelled
                                        </div>
                                    </c:when>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="items-container">
                    <div class="section-header">
                        <h2 class="section-title">Order Items</h2>
                        <span style="font-size: 14px; color: var(--text-muted);">
                            <c:choose>
                                <c:when test="${not empty orderItems}">${orderItems.size()}</c:when>
                                <c:otherwise>0</c:otherwise>
                            </c:choose> items
                        </span>
                    </div>
                    
                    <c:choose>
                        <c:when test="${not empty orderItems}">
                            <c:set var="totalQuantity" value="0" />
                            <table class="items-table">
                                <thead>
                                    <tr>
                                        <th style="width: 40%;">Item</th>
                                        <th style="width: 15%;">Quantity</th>
                                        <th style="width: 20%;">Unit Price</th>
                                        <th style="width: 20%;">Total</th>
                                        <c:if test="${order.status == 'Pending'}">
                                            <th style="width: 5%;"></th>
                                        </c:if>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="item" items="${orderItems}" varStatus="loop">
                                        <c:set var="detail" value="${itemDetails[loop.index]}" />
                                        <c:set var="totalQuantity" value="${totalQuantity + item.quantity}" />
                                        <tr>
                                            <td>
                                                <div class="item-name">
                                                    <c:choose>
                                                        <c:when test="${not empty detail and not empty detail.itemName}">
                                                            ${detail.itemName}
                                                        </c:when>
                                                        <c:otherwise>
                                                            Item #${item.itemID}
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div class="item-meta">
                                                    Item ID: ${item.itemID}
                                                    <c:if test="${not empty detail and not empty detail.itemName}">
                                                        · ${detail.itemName}
                                                    </c:if>
                                                </div>
                                            </td>
                                            <td class="quantity-cell">${item.quantity}</td>
                                            <td class="price-cell">
                                                <fmt:formatNumber value="${item.unitPrice}" type="currency" />
                                            </td>
                                            <td class="total-cell">
                                                <fmt:formatNumber value="${item.totalPrice}" type="currency" />
                                            </td>
                                            
                                            <c:if test="${order.status == 'Pending'}">
                                                <td>
                                                    <form method="post" action="${pageContext.request.contextPath}/purchase-orders/remove-item" 
                                                          style="display: inline;">
                                                        <input type="hidden" name="orderItemID" value="${item.orderItemID}">
                                                        <input type="hidden" name="orderID" value="${order.orderID}">
                                                        <button type="submit" class="remove-item-btn"
                                                                onclick="return confirm('Remove this item from the order?')">
                                                            ×
                                                        </button>
                                                    </form>
                                                </td>
                                            </c:if>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </c:when>
                        <c:otherwise>
                            <div style="text-align: center; padding: 40px; color: var(--text-muted);">
                                No items in this purchase order
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
                
                <div class="order-summary-section">
                    <div class="summary-grid">
                        <div class="summary-item">
                            <div class="summary-value">
                                <c:choose>
                                    <c:when test="${not empty orderItems}">${orderItems.size()}</c:when>
                                    <c:otherwise>0</c:otherwise>
                                </c:choose>
                            </div>
                            <div class="summary-label">Total Items</div>
                        </div>
                        
                        <div class="summary-item">
                            <div class="summary-value">${totalQuantity}</div>
                            <div class="summary-label">Total Quantity</div>
                        </div>
                  
                        <div class="summary-item">
                            <div class="summary-value">
                                <fmt:formatNumber value="${order.totalAmount}" type="currency" />
                            </div>
                            <div class="summary-label">Order Total</div>
                        </div>
                    </div>
                </div>
                
                <c:if test="${not empty order.notes}">
                    <div class="notes-section">
                        <h3 style="font-size: 16px; font-weight: 600; margin-bottom: 12px; color: var(--text);">
                            Notes
                        </h3>
                        <div class="notes-content">${order.notes}</div>
                    </div>
                </c:if>
            </div>
        </main>
    </div>
    
    <!-- Cancel Order Modal -->
    <div class="modal-overlay" id="cancelModal">
        <div class="modal-content">
            <h2 class="modal-title">Cancel Purchase Order</h2>
            <p style="color: var(--text-muted); margin-bottom: 20px;">
                Are you sure you want to cancel purchase order #${order.orderID}? 
                This action cannot be undone.
            </p>
            
            <form method="post" action="${pageContext.request.contextPath}/purchase-orders/cancel">
                <input type="hidden" name="id" value="${order.orderID}">
                
                <div style="margin-bottom: 20px;">
                    <label style="display: block; font-size: 14px; font-weight: 600; margin-bottom: 8px;">
                        Reason for cancellation
                    </label>
                    <textarea name="reason" style="width: 100%; padding: 12px; border: 2px solid var(--border); 
                              border-radius: 8px; font-size: 14px; min-height: 80px;" 
                              placeholder="Optional reason for cancellation..." required></textarea>
                </div>
                
                <div class="modal-actions">
                    <button type="button" class="btn btn-secondary" onclick="hideCancelModal()">
                        Keep Order
                    </button>
                    <button type="submit" class="btn btn-cancel">
                        Cancel Order
                    </button>
                </div>
            </form>
        </div>
    </div>
    
    <script>
        function showCancelModal() {
            document.getElementById('cancelModal').style.display = 'flex';
        }
        
        function hideCancelModal() {
            document.getElementById('cancelModal').style.display = 'none';
        }
        
        // Close modal when clicking outside
        document.getElementById('cancelModal').addEventListener('click', function(event) {
            if (event.target === this) {
                hideCancelModal();
            }
        });
    </script>
</body>
</html>