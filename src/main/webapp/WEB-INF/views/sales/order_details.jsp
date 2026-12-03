<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#245B58">
    <link rel="manifest" href="${pageContext.request.contextPath}/manifest.json">
    <title>Détail de la commande - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>

        .overview-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 20px;
        }

        .info-grid {
            display: grid;
            gap: 12px;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
            padding-bottom: 10px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
        }

        .info-row:last-child {
            border-bottom: 0;
            padding-bottom: 0;
        }

        .info-label {
            color: var(--text-muted);
            flex-shrink: 0;
        }

        .info-value {
            text-align: right;
            font-weight: 600;
            color: var(--text);
            overflow-wrap: anywhere;
        }

        .item-name {
            font-weight: 600;
            color: var(--text);
        }

        .item-meta {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 2px;
        }

        .totals-block {
            margin-left: auto;
            max-width: 380px;
            padding-top: 18px;
            margin-top: 18px;
            border-top: 1px solid var(--border);
        }

        .total-row {
            display: flex;
            justify-content: space-between;
            gap: 24px;
            padding: 7px 0;
            font-size: 14px;
            color: var(--text-muted);
        }

        .total-row.grand-total {
            margin-top: 8px;
            padding-top: 14px;
            border-top: 1px solid var(--border);
            font-size: 17px;
            font-weight: 700;
            color: var(--primary);
        }

        .invoice-section {
            margin-top: 4px;
        }

        .invoice-section > h2 {
            font-size: 18px;
            margin-bottom: 14px;
        }

        .status-overdue {
            color: var(--error);
            font-weight: 700;
            font-size: 12px;
        }

        .modal-overlay {
            display: none;
        }

        .modal-overlay.open {
            display: flex;
        }

        .modal-actions {
            display: flex;
            gap: 12px;
            justify-content: flex-end;
            margin-top: 24px;
        }

        @media (max-width: 720px) {
            .page-header {
                flex-direction: column;
                align-items: flex-start;
            }

            .page-header .action-buttons {
                width: 100%;
            }

            .info-row {
                flex-direction: column;
                gap: 2px;
            }

            .info-value {
                text-align: left;
            }

            .totals-block {
                max-width: none;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>

        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>

            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Commande #${orderDetails.order.salesOrderID}</h1>
                        <p>
                            Créée le <fmt:formatDate value="${orderDetails.order.orderDate}" pattern="dd/MM/yyyy à HH:mm"/>
                            par ${orderDetails.order.createdBy}
                        </p>
                    </div>
                    <div class="action-buttons">
                        <a href="${pageContext.request.contextPath}/sales/list" class="btn btn-secondary">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M19 12H5M12 19l-7-7 7-7"/>
                            </svg>
                            <span>Retour à l'historique</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/sales/receipt?orderId=${orderDetails.order.salesOrderID}"
                           target="_blank"
                           class="btn btn-secondary">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M6 9V2h12v7M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/>
                                <path d="M6 14h12v8H6z"/>
                            </svg>
                            <span>Imprimer le reçu</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/sales" class="btn btn-primary">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M12 5v14m-7-7h14"/>
                            </svg>
                            <span>Nouvelle vente</span>
                        </a>
                    </div>
                </div>

                <c:if test="${not empty sessionScope.success}">
                    <div class="alert alert-success">
                        <span>${sessionScope.success}</span>
                    </div>
                    <c:remove var="success" scope="session"/>
                </c:if>

                <c:if test="${not empty sessionScope.error}">
                    <div class="alert alert-error">
                        <span>${sessionScope.error}</span>
                    </div>
                    <c:remove var="error" scope="session"/>
                </c:if>

                <c:choose>
                    <c:when test="${orderDetails.order.status == 'Pending'}">
                        <div class="alert alert-info">
                            <span>Cette commande est <strong>en attente</strong> d'approbation. Approuvez-la pour poursuivre la préparation.</span>
                        </div>
                    </c:when>
                    <c:when test="${orderDetails.order.status == 'Approved'}">
                        <div class="alert alert-success">
                            <span>Cette commande est <strong>approuvée</strong> et prête à être préparée.</span>
                        </div>
                    </c:when>
                    <c:when test="${orderDetails.order.status == 'Completed'}">
                        <div class="alert alert-success">
                            <span>Cette commande a été <strong>terminée</strong> avec succès.</span>
                        </div>
                    </c:when>
                    <c:when test="${orderDetails.order.status == 'Cancelled'}">
                        <div class="alert alert-error">
                            <span>Cette commande a été <strong>annulée</strong>.</span>
                        </div>
                    </c:when>
                </c:choose>

                <div class="overview-grid">
                    <div class="card">
                        <div class="card-header">
                            <h2 class="card-title">Informations de la commande</h2>
                            <c:choose>
                                <c:when test="${orderDetails.order.status == 'Pending'}">
                                    <span class="badge badge-warning">En attente</span>
                                </c:when>
                                <c:when test="${orderDetails.order.status == 'Approved'}">
                                    <span class="badge badge-info">Approuvée</span>
                                </c:when>
                                <c:when test="${orderDetails.order.status == 'Completed'}">
                                    <span class="badge badge-success">Terminée</span>
                                </c:when>
                                <c:when test="${orderDetails.order.status == 'Cancelled'}">
                                    <span class="badge badge-error">Annulée</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge">${orderDetails.order.status}</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="info-grid">
                            <div class="info-row">
                                <span class="info-label">N° de commande</span>
                                <span class="info-value">#${orderDetails.order.salesOrderID}</span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Date</span>
                                <span class="info-value"><fmt:formatDate value="${orderDetails.order.orderDate}" pattern="dd/MM/yyyy HH:mm"/></span>
                            </div>
                            <c:if test="${not empty orderDetails.order.deliveryDate}">
                                <div class="info-row">
                                    <span class="info-label">Date de livraison</span>
                                    <span class="info-value"><fmt:formatDate value="${orderDetails.order.deliveryDate}" pattern="dd/MM/yyyy"/></span>
                                </div>
                            </c:if>
                            <div class="info-row">
                                <span class="info-label">Enregistrée par</span>
                                <span class="info-value">${orderDetails.order.createdBy}</span>
                            </div>
                            <c:if test="${not empty orderDetails.order.notes}">
                                <div class="info-row">
                                    <span class="info-label">Notes</span>
                                    <span class="info-value">${orderDetails.order.notes}</span>
                                </div>
                            </c:if>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-header">
                            <h2 class="card-title">Client</h2>
                        </div>
                        <div class="info-grid">
                            <div class="info-row">
                                <span class="info-label">Nom</span>
                                <span class="info-value">${orderDetails.customer.customerName}</span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Type</span>
                                <span class="info-value">${orderDetails.customer.customerType}</span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Téléphone</span>
                                <span class="info-value">${orderDetails.customer.phone}</span>
                            </div>
                            <c:if test="${not empty orderDetails.customer.email}">
                                <div class="info-row">
                                    <span class="info-label">E-mail</span>
                                    <span class="info-value">${orderDetails.customer.email}</span>
                                </div>
                            </c:if>
                            <div class="info-row">
                                <span class="info-label">Limite de crédit</span>
                                <span class="info-value"><fmt:formatNumber value="${orderDetails.customer.creditLimit}" pattern="#,##0"/> FCFA</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="card">
                    <div class="card-header">
                        <h2 class="card-title">Articles commandés (${orderDetails.itemCount})</h2>
                    </div>

                    <c:choose>
                        <c:when test="${not empty orderDetails.items}">
                            <div class="table-responsive">
                                <table class="data-table">
                                    <thead>
                                        <tr>
                                            <th>#</th>
                                            <th>Produit</th>
                                            <th>Lot</th>
                                            <th>Qté</th>
                                            <th>Prix unitaire</th>
                                            <th>Remise</th>
                                            <th>Total</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${orderDetails.items}" varStatus="status">
                                            <c:set var="itemDetails" value="${stockDAO.getItemDetails(item.itemID)}"/>
                                            <c:set var="batchDetails" value="${stockDAO.getBatchDetails(item.batchID)}"/>
                                            <tr>
                                                <td>${status.index + 1}</td>
                                                <td>
                                                    <div class="item-name">
                                                        <c:choose>
                                                            <c:when test="${not empty itemDetails}">${itemDetails.itemName}</c:when>
                                                            <c:otherwise>Produit #${item.itemID}</c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                    <c:if test="${not empty itemDetails.barcode}">
                                                        <div class="item-meta">Code-barres : ${itemDetails.barcode}</div>
                                                    </c:if>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty batchDetails}">
                                                            ${batchDetails.batchNumber}
                                                            <div class="item-meta">Expire le : <fmt:formatDate value="${batchDetails.expirationDate}" pattern="dd/MM/yyyy"/></div>
                                                        </c:when>
                                                        <c:otherwise>Lot #${item.batchID}</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>${item.quantity}</td>
                                                <td><fmt:formatNumber value="${item.unitPrice}" pattern="#,##0"/> FCFA</td>
                                                <td><fmt:formatNumber value="${item.discount}" pattern="#,##0"/> FCFA</td>
                                                <td><strong><fmt:formatNumber value="${item.totalPrice}" pattern="#,##0"/> FCFA</strong></td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <div class="totals-block">
                                <div class="total-row">
                                    <span>Sous-total</span>
                                    <span><fmt:formatNumber value="${orderDetails.order.subtotal}" pattern="#,##0"/> FCFA</span>
                                </div>
                                <div class="total-row">
                                    <span>TVA / taxe</span>
                                    <span><fmt:formatNumber value="${orderDetails.order.tax}" pattern="#,##0"/> FCFA</span>
                                </div>
                                <c:if test="${orderDetails.order.discount > 0}">
                                    <div class="total-row">
                                        <span>Remise commande</span>
                                        <span>-<fmt:formatNumber value="${orderDetails.order.discount}" pattern="#,##0"/> FCFA</span>
                                    </div>
                                </c:if>
                                <div class="total-row grand-total">
                                    <span>Montant total</span>
                                    <span><fmt:formatNumber value="${orderDetails.order.totalAmount}" pattern="#,##0"/> FCFA</span>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="empty-state">
                                <div class="empty-state-icon" aria-hidden="true">
                                    <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                                        <path d="M21 8l-9-5-9 5 9 5 9-5zM3 8v8l9 5 9-5V8"/>
                                    </svg>
                                </div>
                                <h3>Aucun article</h3>
                                <p>Cette commande ne contient aucun article.</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="card">
                    <div class="card-header">
                        <h2 class="card-title">Actions sur la commande</h2>
                    </div>
                    <div class="action-buttons">
                        <c:choose>
                            <c:when test="${orderDetails.order.status == 'Pending'}">
                                <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <input type="hidden" name="action" value="APPROVE">
                                    <button type="submit" class="btn btn-success"
                                            onclick="return confirm('Approuver cette commande ?')">
                                        Approuver la commande
                                    </button>
                                </form>
                                <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <input type="hidden" name="action" value="CANCEL">
                                    <button type="submit" class="btn btn-error"
                                            onclick="return confirm('Annuler cette commande ? Cette action est irréversible.')">
                                        Annuler la commande
                                    </button>
                                </form>
                            </c:when>

                            <c:when test="${orderDetails.order.status == 'Approved'}">
                                <button type="button" class="btn btn-primary" onclick="showFulfillModal()">
                                    Préparer la livraison
                                </button>
                                <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <input type="hidden" name="action" value="COMPLETE">
                                    <button type="submit" class="btn btn-success"
                                            onclick="return confirm('Marquer cette commande comme terminée ?')">
                                        Marquer comme terminée
                                    </button>
                                </form>
                                <form action="${pageContext.request.contextPath}/sales/order/status" method="post" style="display:inline;">
                                    <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">
                                    <input type="hidden" name="action" value="CANCEL">
                                    <button type="submit" class="btn btn-error"
                                            onclick="return confirm('Annuler cette commande ? Cette action est irréversible.')">
                                        Annuler la commande
                                    </button>
                                </form>
                            </c:when>

                            <c:when test="${orderDetails.order.status == 'Completed'}">
                                <c:if test="${empty invoice}">
                                    <a href="${pageContext.request.contextPath}/sales/invoice?orderId=${orderDetails.order.salesOrderID}"
                                       class="btn btn-warning">
                                        Générer la facture
                                    </a>
                                </c:if>
                                <c:if test="${not empty invoice}">
                                    <a href="${pageContext.request.contextPath}/invoices/view?id=${invoice.invoiceID}"
                                       class="btn btn-info">
                                        Voir la facture
                                    </a>
                                    <button type="button" class="btn btn-success" onclick="showPaymentModal()">
                                        Enregistrer un paiement
                                    </button>
                                </c:if>
                            </c:when>
                        </c:choose>
                    </div>
                </div>

                <c:if test="${not empty invoice}">
                    <div class="invoice-section">
                        <h2>Facture</h2>
                        <div class="card">
                            <div class="info-grid">
                                <div class="info-row">
                                    <span class="info-label">N° de facture</span>
                                    <span class="info-value">#${invoice.invoiceID}</span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Date de facture</span>
                                    <span class="info-value"><fmt:formatDate value="${invoice.invoiceDate}" pattern="dd/MM/yyyy"/></span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Échéance</span>
                                    <span class="info-value">
                                        <fmt:formatDate value="${invoice.dueDate}" pattern="dd/MM/yyyy"/>
                                        <c:if test="${invoice.isOverdue}">
                                            <span class="status-overdue">(en retard)</span>
                                        </c:if>
                                    </span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Montant total</span>
                                    <span class="info-value"><fmt:formatNumber value="${invoice.totalAmount}" pattern="#,##0"/> FCFA</span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Montant payé</span>
                                    <span class="info-value"><fmt:formatNumber value="${invoice.amountPaid}" pattern="#,##0"/> FCFA</span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Solde restant</span>
                                    <span class="info-value"><fmt:formatNumber value="${invoice.balance}" pattern="#,##0"/> FCFA</span>
                                </div>
                                <div class="info-row">
                                    <span class="info-label">Statut</span>
                                    <span class="info-value">
                                        <c:choose>
                                            <c:when test="${invoice.status == 'Paid'}">
                                                <span class="badge badge-success">Payée</span>
                                            </c:when>
                                            <c:when test="${invoice.status == 'PartiallyPaid'}">
                                                <span class="badge badge-warning">Partiellement payée</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-error">Non payée</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:if>
            </div>
        </main>
    </div>

    <div id="fulfillModal" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="fulfillTitle">
        <div class="modal-content">
            <h2 class="card-title" id="fulfillTitle" style="margin-bottom: 20px;">Préparer la livraison</h2>
            <form id="fulfillForm" action="${pageContext.request.contextPath}/sales/order/fulfill" method="post">
                <input type="hidden" name="orderId" value="${orderDetails.order.salesOrderID}">

                <div class="form-group">
                    <label class="form-label" for="locationId">Emplacement</label>
                    <select class="form-select" id="locationId" name="locationId" required>
                        <option value="">Sélectionner un emplacement</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label" for="dispatchedBy">Expédié par</label>
                    <input class="form-input" type="text" id="dispatchedBy" name="dispatchedBy"
                           value="${sessionScope.username}" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="destination">Destination</label>
                    <input class="form-input" type="text" id="destination" name="destination"
                           value="${orderDetails.customer.address}" required>
                </div>

                <div class="modal-actions">
                    <button type="button" class="btn btn-secondary" onclick="closeModal('fulfillModal')">Annuler</button>
                    <button type="submit" class="btn btn-primary">Expédier les articles</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function showFulfillModal() {
            document.getElementById('fulfillModal').classList.add('open');
        }

        function closeModal(modalId) {
            document.getElementById(modalId).classList.remove('open');
        }

        document.querySelectorAll('.modal-overlay').forEach(function (overlay) {
            overlay.addEventListener('click', function (event) {
                if (event.target === overlay) {
                    overlay.classList.remove('open');
                }
            });
        });

        function loadLocations() {
            fetch('${pageContext.request.contextPath}/locations/active')
                .then(function (response) { return response.text(); })
                .then(function (html) {
                    const select = document.querySelector('#fulfillModal select[name="locationId"]');
                    select.innerHTML = '<option value="">Sélectionner un emplacement</option>' + html;
                });
        }

        document.addEventListener('DOMContentLoaded', function () {
            if (document.getElementById('fulfillModal')) {
                loadLocations();
            }
        });

        function showPaymentModal() {
            const invoiceBalance = ${invoice != null ? invoice.balance : 0};
            const amount = prompt('Montant du paiement :', invoiceBalance);
            if (amount && !isNaN(amount) && amount > 0) {
                const paymentMethod = prompt('Moyen de paiement (Espèces, Mobile Money, etc.) :', 'Espèces');
                if (paymentMethod) {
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
