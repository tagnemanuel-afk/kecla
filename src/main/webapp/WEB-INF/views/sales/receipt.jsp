<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="model.*, java.util.*, java.text.*" %>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Facture - KeclaSARL Yaoundé Jouvence</title>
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
            🖨 Imprimer la Facture
        </button>
        <button class="close-btn" onclick="window.close()">
            ✕ Fermer
        </button>
    </div>
    
    <div class="receipt-container">
        <!-- Receipt Header -->
        <div class="receipt-header">
            <div class="company-name">KECLASARL</div>
            <div class="company-address">Dépôt de Boissons • Yaoundé, Quartier Jouvence</div>
            <div class="company-address">Tél : (+237) 690 00 00 01</div>
            <div class="company-address">Email : contact@keclasarl.cm</div>
        </div>
        
        <div class="receipt-title">FACTURE / REÇU DE VENTE</div>
        
        <!-- Receipt Info -->
        <div class="receipt-info">
            <div class="info-row">
                <span class="info-label">Facture N° :</span>
                <span>#FAC-${orderDetails.order.salesOrderID}</span>
            </div>
            <div class="info-row">
                <span class="info-label">Date :</span>
                <span>${orderDetails.order.orderDate}</span>
            </div>
            <div class="info-row">
                <span class="info-label">Heure :</span>
                <span>
                    <c:set var="timestamp" value="${orderDetails.order.orderDate}" />
                    <c:if test="${not empty timestamp}">
                        ${timestamp.toString().substring(11, 16)}
                    </c:if>
                </span>
            </div>
            <div class="info-row">
                <span class="info-label">Caissier :</span>
                <span>${orderDetails.order.createdBy}</span>
            </div>
        </div>
        
        <!-- Customer Info -->
        <c:if test="${not empty orderDetails.customer}">
            <div class="customer-section">
                <div class="customer-name">Client : ${orderDetails.customer.customerName}</div>
                <div class="customer-detail">${orderDetails.customer.customerType}</div>
                <c:if test="${not empty orderDetails.customer.phone}">
                    <div class="customer-detail">Tél : ${orderDetails.customer.phone}</div>
                </c:if>
                <c:if test="${not empty orderDetails.customer.address}">
                    <div class="customer-detail">${orderDetails.customer.address}</div>
                </c:if>
            </div>
        </c:if>
        
        <!-- Items Table -->
        <table class="items-table">
            <thead>
                <tr>
                    <th class="item-name">Boisson / Produit</th>
                    <th class="item-qty">Qté</th>
                    <th class="item-price">P.U.</th>
                    <th class="item-total">Total</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="item" items="${orderDetails.items}" varStatus="status">
                    <tr>
                        <td class="item-name">
                            <c:set var="itemDetails" value="${stockDAO.getItemDetails(item.itemID)}" />
                            ${itemDetails.itemName}
                            <div class="batch-info">Lot : ${item.batchID}</div>
                            <c:if test="${item.discount > 0}">
                                <div class="stock-warning">Remise : ${item.discount} FCFA</div>
                            </c:if>
                        </td>
                        <td class="item-qty">${item.quantity}</td>
                        <td class="item-price">${item.unitPrice} F</td>
                        <td class="item-total">${item.totalPrice} F</td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
        
        <!-- Totals -->
        <div class="totals-section">
            <div class="total-row">
                <span class="total-label">Sous-total :</span>
                <span>${orderDetails.order.subtotal} FCFA</span>
            </div>
            
            <c:if test="${orderDetails.order.tax > 0}">
                <div class="total-row">
                    <span class="total-label">TVA / Taxe :</span>
                    <span>${orderDetails.order.tax} FCFA</span>
                </div>
            </c:if>
            
            <c:if test="${orderDetails.order.discount > 0}">
                <div class="total-row">
                    <span class="total-label">Remise :</span>
                    <span>-${orderDetails.order.discount} FCFA</span>
                </div>
            </c:if>
            
            <div class="total-row grand-total">
                <span class="total-label">TOTAL NET :</span>
                <span class="total-value">${orderDetails.order.totalAmount} FCFA</span>
            </div>
        </div>
        
        <!-- Payment Info -->
        <div class="payment-info">
            <div class="info-row">
                <span class="info-label">Mode de paiement :</span>
                <span>Espèces / Mobile Money</span>
            </div>
            <div class="info-row">
                <span class="info-label">Montant payé :</span>
                <span>${orderDetails.order.totalAmount} FCFA</span>
            </div>
            <div class="info-row">
                <span class="info-label">Reste / Monnaie :</span>
                <span>0 FCFA</span>
            </div>
        </div>
        
        <!-- Barcode -->
        <div class="barcode">
            * KECLA-${orderDetails.order.salesOrderID} *
        </div>
        
        <!-- Thank You Message -->
        <div class="thank-you">
            MERCI POUR VOTRE CONFIANCE !
        </div>
        
        <!-- Footer -->
        <div class="footer">
            <div style="margin-bottom: 5px;">** KECLASARL - YAOUNDÉ JOUVENCE **</div>
            <div>Les marchandises vendues et livrées ne sont ni reprises ni échangées</div>
            <div>Vérifiez vos casiers et bouteilles avant de quitter le dépôt</div>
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