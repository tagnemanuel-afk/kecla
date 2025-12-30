<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Receipt</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Monaco&family=Courier+New&display=swap');
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Courier New', monospace;
            background: white;
            color: black;
            line-height: 1.4;
            font-size: 12px;
        }
        
        @media print {
            body {
                font-size: 10px;
            }
            
            .no-print {
                display: none !important;
            }
            
            .page-break {
                page-break-after: always;
            }
        }
        
        .receipt-container {
            width: 80mm;
            margin: 0 auto;
            padding: 10px;
        }
        
        .receipt-header {
            text-align: center;
            border-bottom: 1px dashed #000;
            padding-bottom: 10px;
            margin-bottom: 10px;
        }
        
        .company-name {
            font-family: 'Monaco', monospace;
            font-size: 16px;
            font-weight: bold;
            margin-bottom: 4px;
            letter-spacing: 1px;
        }
        
        .company-address {
            font-size: 10px;
            margin-bottom: 2px;
        }
        
        .receipt-title {
            text-align: center;
            font-size: 14px;
            font-weight: bold;
            margin: 10px 0;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        
        .receipt-info {
            margin-bottom: 10px;
            border-bottom: 1px dashed #000;
            padding-bottom: 10px;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 3px;
        }
        
        .info-label {
            font-weight: bold;
        }
        
        .items-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 10px;
            border-bottom: 1px dashed #000;
            padding-bottom: 10px;
        }
        
        .items-table th {
            text-align: left;
            padding: 4px 2px;
            border-bottom: 1px solid #000;
            font-weight: bold;
            font-size: 11px;
        }
        
        .items-table td {
            padding: 3px 2px;
            border-bottom: 1px dotted #ccc;
            font-size: 10px;
        }
        
        .items-table .item-name {
            width: 50%;
        }
        
        .items-table .item-qty {
            width: 15%;
            text-align: center;
        }
        
        .items-table .item-price {
            width: 20%;
            text-align: right;
        }
        
        .items-table .item-total {
            width: 15%;
            text-align: right;
        }
        
        .totals-section {
            margin-bottom: 15px;
        }
        
        .total-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 5px;
            padding: 3px 0;
        }
        
        .total-row.grand-total {
            border-top: 2px solid #000;
            border-bottom: 2px solid #000;
            font-weight: bold;
            font-size: 14px;
            margin-top: 8px;
            padding: 8px 0;
        }
        
        .total-label {
            font-weight: bold;
        }
        
        .total-value {
            font-weight: bold;
        }
        
        .payment-info {
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 1px dashed #000;
        }
        
        .footer {
            text-align: center;
            font-size: 9px;
            color: #666;
            margin-top: 20px;
            padding-top: 10px;
            border-top: 1px dashed #000;
        }
        
        .barcode {
            text-align: center;
            margin: 15px 0;
            font-family: 'Monaco', monospace;
            letter-spacing: 2px;
        }
        
        .thank-you {
            text-align: center;
            font-weight: bold;
            margin: 15px 0;
            font-size: 11px;
        }
        
        /* Print Controls */
        .print-controls {
            position: fixed;
            top: 20px;
            right: 20px;
            background: white;
            padding: 15px;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            z-index: 1000;
            display: flex;
            gap: 10px;
        }
        
        .print-btn {
            padding: 10px 20px;
            border: none;
            border-radius: 6px;
            background: #2C5F5D;
            color: white;
            font-weight: bold;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
        }
        
        .print-btn:hover {
            background: #3A7B78;
            transform: translateY(-2px);
        }
        
        .close-btn {
            padding: 10px 20px;
            border: 2px solid #2C5F5D;
            border-radius: 6px;
            background: white;
            color: #2C5F5D;
            font-weight: bold;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
        }
        
        .close-btn:hover {
            background: #2C5F5D;
            color: white;
        }
        
        /* Batch info */
        .batch-info {
            font-size: 9px;
            color: #666;
            margin-top: 2px;
        }
        
        /* Warning for low stock */
        .stock-warning {
            color: #DC2626;
            font-size: 9px;
            font-style: italic;
        }
        
        /* Customer info */
        .customer-section {
            background: #f8f8f8;
            padding: 8px;
            border-radius: 4px;
            margin-bottom: 10px;
            border-left: 3px solid #2C5F5D;
        }
        
        .customer-name {
            font-weight: bold;
            font-size: 11px;
            margin-bottom: 2px;
        }
        
        .customer-detail {
            font-size: 10px;
            color: #666;
        }
    </style>
</head>
<body>
    <div class="no-print print-controls">
        <button class="print-btn" onclick="window.print()">
            🖨 Print Receipt
        </button>
        <button class="close-btn" onclick="window.close()">
            ✕ Close
        </button>
    </div>
    
    <div class="receipt-container">
        <!-- Receipt Header -->
        <div class="receipt-header">
            <div class="company-name">PHARMACY STORE</div>
            <div class="company-address">123 Medical Street, City</div>
            <div class="company-address">Phone: (123) 456-7890</div>
            <div class="company-address">Email: pharmacy@example.com</div>
            <div class="company-address">VAT No: 123456789</div>
        </div>
        
        <div class="receipt-title">SALES RECEIPT</div>
        
        <!-- Receipt Info -->
        <div class="receipt-info">
            <div class="info-row">
                <span class="info-label">Receipt No:</span>
                <span>#${orderDetails.order.salesOrderID}</span>
            </div>
            <div class="info-row">
                <span class="info-label">Date:</span>
                <span>${orderDetails.order.orderDate}</span>
            </div>
            <div class="info-row">
                <span class="info-label">Time:</span>
                <span>
                    <c:set var="timestamp" value="${orderDetails.order.orderDate}" />
                    <c:if test="${not empty timestamp}">
                        ${timestamp.toString().substring(11, 16)}
                    </c:if>
                </span>
            </div>
            <div class="info-row">
                <span class="info-label">Cashier:</span>
                <span>${orderDetails.order.createdBy}</span>
            </div>
        </div>
        
        <!-- Customer Info -->
        <c:if test="${not empty orderDetails.customer}">
            <div class="customer-section">
                <div class="customer-name">${orderDetails.customer.customerName}</div>
                <div class="customer-detail">${orderDetails.customer.customerType}</div>
                <div class="customer-detail">Phone: ${orderDetails.customer.phone}</div>
                <c:if test="${not empty orderDetails.customer.address}">
                    <div class="customer-detail">${orderDetails.customer.address}</div>
                </c:if>
            </div>
        </c:if>
        
        <!-- Items Table -->
        <table class="items-table">
            <thead>
                <tr>
                    <th class="item-name">Description</th>
                    <th class="item-qty">Qty</th>
                    <th class="item-price">Price</th>
                    <th class="item-total">Total</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="item" items="${orderDetails.items}" varStatus="status">
                    <tr>
                        <td class="item-name">
                            <c:set var="itemDetails" value="${stockDAO.getItemDetails(item.itemID)}" />
                            ${itemDetails.itemName}
                            <div class="batch-info">Batch: ${item.batchID}</div>
                            <c:if test="${item.discount > 0}">
                                <div class="stock-warning">Disc: $${item.discount}</div>
                            </c:if>
                        </td>
                        <td class="item-qty">${item.quantity}</td>
                        <td class="item-price">$${item.unitPrice}</td>
                        <td class="item-total">$${item.totalPrice}</td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
        
        <!-- Totals -->
        <div class="totals-section">
            <div class="total-row">
                <span class="total-label">Subtotal:</span>
                <span>$${orderDetails.order.subtotal}</span>
            </div>
            
            <c:if test="${orderDetails.order.tax > 0}">
                <div class="total-row">
                    <span class="total-label">Tax:</span>
                    <span>$${orderDetails.order.tax}</span>
                </div>
            </c:if>
            
            <c:if test="${orderDetails.order.discount > 0}">
                <div class="total-row">
                    <span class="total-label">Discount:</span>
                    <span>-$${orderDetails.order.discount}</span>
                </div>
            </c:if>
            
            <div class="total-row grand-total">
                <span class="total-label">TOTAL:</span>
                <span class="total-value">$${orderDetails.order.totalAmount}</span>
            </div>
        </div>
        
        <!-- Payment Info -->
        <div class="payment-info">
            <div class="info-row">
                <span class="info-label">Payment Method:</span>
                <span>Cash</span>
            </div>
            <div class="info-row">
                <span class="info-label">Amount Paid:</span>
                <span>$${orderDetails.order.totalAmount}</span>
            </div>
            <div class="info-row">
                <span class="info-label">Change Due:</span>
                <span>$0.00</span>
            </div>
        </div>
        
        <!-- Barcode -->
        <div class="barcode">
            * ${orderDetails.order.salesOrderID} *
        </div>
        
        <!-- Thank You Message -->
        <div class="thank-you">
            THANK YOU FOR YOUR BUSINESS!
        </div>
        
        <!-- Footer -->
        <div class="footer">
            <div style="margin-bottom: 5px;">** THIS IS A COMPUTER GENERATED RECEIPT **</div>
            <div>Goods sold are not returnable unless defective</div>
            <div>Valid for 7 days from date of purchase</div>
            <div>Please retain this receipt for warranty claims</div>
            <div style="margin-top: 10px;">www.pharmacystore.com</div>
        </div>
    </div>
    
    <script>
        // Auto-print on load
        window.onload = function() {
            // Give a moment for everything to load, then print
            setTimeout(function() {
                window.print();
            }, 500);
        };
        
        // Close window after print
        window.onafterprint = function() {
            // Optionally close window after printing
            // window.close();
        };
        
        // Format date for display
        function formatDate(dateString) {
            const date = new Date(dateString);
            return date.toLocaleDateString() + ' ' + date.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
        }
    </script>
</body>
</html>