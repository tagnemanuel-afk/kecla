<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Order Details</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2>Order #${orderDetails.order.salesOrderID}</h2>
            <div>
                <a href="${pageContext.request.contextPath}/sales/list" class="btn btn-secondary">
                    <i class="bi bi-arrow-left"></i> Back to List
                </a>
                <button onclick="window.print()" class="btn btn-outline-primary">
                    <i class="bi bi-printer"></i> Print
                </button>
            </div>
        </div>
        
        <c:if test="${not empty success}">
            <div class="alert alert-success">${success}</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-danger">${error}</div>
        </c:if>
        
        <div class="row">
            <!-- Order Information -->
            <div class="col-md-6">
                <div class="card mb-4">
                    <div class="card-header">
                        <h5 class="mb-0">Order Information</h5>
                    </div>
                    <div class="card-body">
                        <table class="table table-sm">
                            <tr>
                                <th>Order ID:</th>
                                <td>#${orderDetails.order.salesOrderID}</td>
                            </tr>
                            <tr>
                                <th>Date:</th>
                                <td>${orderDetails.order.orderDate}</td>
                            </tr>
                            <tr>
                                <th>Status:</th>
                                <td>
                                    <span class="badge 
                                        ${orderDetails.order.status == 'Completed' ? 'bg-success' : 
                                          orderDetails.order.status == 'Pending' ? 'bg-warning' : 
                                          orderDetails.order.status == 'Cancelled' ? 'bg-danger' : 'bg-info'}">
                                        ${orderDetails.order.status}
                                    </span>
                                </td>
                            </tr>
                            <tr>
                                <th>Created By:</th>
                                <td>${orderDetails.order.createdBy}</td>
                            </tr>
                        </table>
                    </div>
                </div>
                
                <!-- Customer Information -->
                <div class="card mb-4">
                    <div class="card-header">
                        <h5 class="mb-0">Customer Information</h5>
                    </div>
                    <div class="card-body">
                        <table class="table table-sm">
                            <tr>
                                <th>Name:</th>
                                <td>${orderDetails.customer.customerName}</td>
                            </tr>
                            <tr>
                                <th>Phone:</th>
                                <td>${orderDetails.customer.phone}</td>
                            </tr>
                            <tr>
                                <th>Email:</th>
                                <td>${orderDetails.customer.email}</td>
                            </tr>
                            <tr>
                                <th>Address:</th>
                                <td>${orderDetails.customer.address}</td>
                            </tr>
                        </table>
                    </div>
                </div>
            </div>
            
            <!-- Financial Summary -->
            <div class="col-md-6">
                <div class="card mb-4">
                    <div class="card-header">
                        <h5 class="mb-0">Financial Summary</h5>
                    </div>
                    <div class="card-body">
                        <table class="table table-sm">
                            <tr>
                                <th>Subtotal:</th>
                                <td class="text-end">$${orderDetails.order.subtotal}</td>
                            </tr>
                            <tr>
                                <th>Tax (${orderDetails.order.tax / orderDetails.order.subtotal * 100}%):</th>
                                <td class="text-end">$${orderDetails.order.tax}</td>
                            </tr>
                            <tr>
                                <th>Discount:</th>
                                <td class="text-end">-$${orderDetails.order.discount}</td>
                            </tr>
                            <tr class="table-active">
                                <th><strong>Total Amount:</strong></th>
                                <td class="text-end"><strong>$${orderDetails.order.totalAmount}</strong></td>
                            </tr>
                        </table>
                    </div>
                </div>
                
                <!-- Actions -->
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0">Actions</h5>
                    </div>
                    <div class="card-body">
                        <div class="d-grid gap-2">
                            <c:if test="${orderDetails.order.status == 'Pending'}">
                                <form action="${pageContext.request.contextPath}/sales/updateStatus" method="post" class="d-grid">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <input type="hidden" name="action" value="APPROVE">
                                    <button type="submit" class="btn btn-success">
                                        <i class="bi bi-check-circle"></i> Approve Order
                                    </button>
                                </form>
                            </c:if>
                            
                            <c:if test="${orderDetails.order.status == 'Approved'}">
                                <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#fulfillModal">
                                    <i class="bi bi-truck"></i> Fulfill Order
                                </button>
                                
                                <form action="${pageContext.request.contextPath}/sales/updateStatus" method="post" class="d-grid">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <input type="hidden" name="action" value="COMPLETE">
                                    <button type="submit" class="btn btn-success">
                                        <i class="bi bi-check-all"></i> Mark as Complete
                                    </button>
                                </form>
                            </c:if>
                            
                            <c:if test="${orderDetails.order.status != 'Completed' && orderDetails.order.status != 'Cancelled'}">
                                <form action="${pageContext.request.contextPath}/sales/updateStatus" method="post" class="d-grid">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <input type="hidden" name="action" value="CANCEL">
                                    <button type="submit" class="btn btn-danger" 
                                            onclick="return confirm('Are you sure you want to cancel this order?')">
                                        <i class="bi bi-x-circle"></i> Cancel Order
                                    </button>
                                </form>
                            </c:if>
                            
                            <c:if test="${orderDetails.order.status == 'Completed' && invoice == null}">
                                <form action="${pageContext.request.contextPath}/sales/invoice" method="get" class="d-grid">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <button type="submit" class="btn btn-warning">
                                        <i class="bi bi-receipt"></i> Generate Invoice
                                    </button>
                                </form>
                            </c:if>
                            
                            <c:if test="${invoice != null}">
                                <a href="${pageContext.request.contextPath}/invoices/view?id=${invoice.invoiceID}" 
                                   class="btn btn-info">
                                    <i class="bi bi-file-text"></i> View Invoice
                                </a>
                                <button class="btn btn-success" data-bs-toggle="modal" data-bs-target="#paymentModal">
                                    <i class="bi bi-credit-card"></i> Process Payment
                                </button>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Order Items -->
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">Order Items (${orderDetails.itemCount})</h5>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Item</th>
                                <th>Batch</th>
                                <th class="text-end">Quantity</th>
                                <th class="text-end">Unit Price</th>
                                <th class="text-end">Discount</th>
                                <th class="text-end">Total</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${orderDetails.items}" varStatus="status">
                                <tr>
                                    <td>${status.index + 1}</td>
                                    <td>
                                        <c:set var="itemDetails" value="${stockDAO.getItemDetails(item.itemID)}" />
                                        ${itemDetails.itemName} (${itemDetails.itemCode})
                                    </td>
                                    <td>
                                        <c:set var="batchDetails" value="${stockDAO.getBatchDetails(item.batchID)}" />
                                        ${batchDetails.batchNumber}
                                    </td>
                                    <td class="text-end">${item.quantity}</td>
                                    <td class="text-end">$${item.unitPrice}</td>
                                    <td class="text-end">$${item.discount}</td>
                                    <td class="text-end">$${item.totalPrice}</td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Fulfill Modal -->
    <div class="modal fade" id="fulfillModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/sales/fulfill" method="post">
                    <div class="modal-header">
                        <h5 class="modal-title">Fulfill Order #${orderDetails.order.salesOrderID}</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                        
                        <div class="mb-3">
                            <label class="form-label">Location</label>
                            <select class="form-select" name="locationId" required>
                                <option value="">Select Location</option>
                                <!-- Locations will be loaded via AJAX -->
                            </select>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Dispatched By</label>
                            <input type="text" class="form-control" name="dispatchedBy" 
                                   value="${sessionScope.username}" required>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Destination</label>
                            <input type="text" class="form-control" name="destination" 
                                   value="${orderDetails.customer.address}" required>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary">Dispatch Items</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    
    <!-- Payment Modal -->
    <div class="modal fade" id="paymentModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/sales/processPayment" method="post">
                    <div class="modal-header">
                        <h5 class="modal-title">Process Payment</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="invoiceId" value="${invoice.invoiceID}">
                        
                        <div class="mb-3">
                            <label class="form-label">Invoice #${invoice.invoiceID}</label>
                            <p class="form-control-plaintext">
                                Total: $${invoice.totalAmount} | Balance: $${invoice.balance}
                            </p>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Payment Amount</label>
                            <input type="number" class="form-control" name="amount" 
                                   value="${invoice.balance}" min="0.01" max="${invoice.balance}" 
                                   step="0.01" required>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Payment Method</label>
                            <select class="form-select" name="paymentMethod" required>
                                <option value="">Select Method</option>
                                <option value="Cash">Cash</option>
                                <option value="Card">Card</option>
                                <option value="Check">Check</option>
                                <option value="Bank Transfer">Bank Transfer</option>
                                <option value="Mobile Money">Mobile Money</option>
                            </select>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Notes (Optional)</label>
                            <textarea class="form-control" name="notes" rows="2"></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-success">Process Payment</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Load locations for fulfill modal
        document.addEventListener('DOMContentLoaded', function() {
            if (document.getElementById('fulfillModal')) {
                fetch('${pageContext.request.contextPath}/locations/active')
                    .then(response => response.text())
                    .then(html => {
                        const select = document.querySelector('#fulfillModal select[name="locationId"]');
                        select.innerHTML = '<option value="">Select Location</option>' + html;
                    });
            }
        });
    </script>
</body>
</html>