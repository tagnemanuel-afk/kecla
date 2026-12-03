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
    <title>Historique des factures - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>

        .filters-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(170px, 1fr));
            gap: 16px;
            align-items: end;
        }

        .filter-actions {
            display: flex;
            justify-content: flex-end;
            margin-top: 16px;
        }

        .table-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            flex-wrap: wrap;
            margin-bottom: 18px;
        }

        .summary-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
            padding-top: 16px;
            margin-top: 18px;
            border-top: 1px solid var(--border);
            color: var(--text-muted);
            font-size: 14px;
        }

        .summary-total {
            color: var(--primary);
            font-weight: 700;
            font-size: 15px;
        }

        .order-ref {
            font-weight: 700;
            color: var(--text);
        }

        .order-meta {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 2px;
        }

        @media (max-width: 640px) {
            .page-header {
                flex-direction: column;
                align-items: flex-start;
            }

            .page-header .btn {
                width: 100%;
                justify-content: center;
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
                        <h1>Historique des factures</h1>
                        <p>Consultez, filtrez et suivez toutes les ventes enregistrées au dépôt.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/sales" class="btn btn-primary">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                            <path d="M12 5v14m-7-7h14"/>
                        </svg>
                        <span>Nouvelle vente</span>
                    </a>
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

                <c:if test="${not empty error}">
                    <div class="alert alert-error">
                        <span>${error}</span>
                    </div>
                </c:if>

                <div class="card">
                    <div class="table-header">
                        <h2 class="card-title">Filtrer les ventes</h2>
                    </div>
                    <form method="get" action="${pageContext.request.contextPath}/sales/list">
                        <div class="filters-grid">
                            <div class="form-group">
                                <label class="form-label" for="status">Statut</label>
                                <select class="form-select" id="status" name="status">
                                    <option value="">Tous les statuts</option>
                                    <option value="Pending" ${param.status == 'Pending' ? 'selected' : ''}>En attente</option>
                                    <option value="Approved" ${param.status == 'Approved' ? 'selected' : ''}>Approuvée</option>
                                    <option value="Completed" ${param.status == 'Completed' ? 'selected' : ''}>Terminée</option>
                                    <option value="Cancelled" ${param.status == 'Cancelled' ? 'selected' : ''}>Annulée</option>
                                </select>
                            </div>

                            <div class="form-group">
                                <label class="form-label" for="customerId">Client</label>
                                <select class="form-select" id="customerId" name="customerId">
                                    <option value="">Tous les clients</option>
                                    <c:forEach var="customer" items="${customers}">
                                        <option value="${customer.customerID}" ${param.customerId == customer.customerID.toString() ? 'selected' : ''}>
                                            ${customer.customerName}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <div class="form-group">
                                <label class="form-label" for="startDate">Date de début</label>
                                <input type="date" class="form-input" id="startDate" name="startDate" value="${param.startDate}">
                            </div>

                            <div class="form-group">
                                <label class="form-label" for="endDate">Date de fin</label>
                                <input type="date" class="form-input" id="endDate" name="endDate" value="${param.endDate}">
                            </div>
                        </div>
                        <div class="filter-actions">
                            <button type="submit" class="btn btn-primary">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                    <circle cx="11" cy="11" r="8"/>
                                    <path d="m21 21-4.35-4.35"/>
                                </svg>
                                <span>Appliquer les filtres</span>
                            </button>
                        </div>
                    </form>
                </div>

                <div class="card">
                    <div class="table-header">
                        <h2 class="card-title">Ventes enregistrées</h2>
                    </div>

                    <c:choose>
                        <c:when test="${not empty orders and orders.size() > 0}">
                            <div class="table-responsive">
                                <table class="data-table">
                                    <thead>
                                        <tr>
                                            <th>Facture</th>
                                            <th>Date</th>
                                            <th>Client</th>
                                            <th>Statut</th>
                                            <th>Articles</th>
                                            <th>Montant</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="order" items="${orders}">
                                            <tr>
                                                <td>
                                                    <div class="order-ref">#${order.salesOrderID}</div>
                                                    <div class="order-meta">${order.createdBy}</div>
                                                </td>
                                                <td>
                                                    <fmt:formatDate value="${order.orderDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty customerNames[order.customerID]}">
                                                            ${customerNames[order.customerID]}
                                                        </c:when>
                                                        <c:otherwise>Client #${order.customerID}</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${order.status == 'Pending'}">
                                                            <span class="badge badge-warning">En attente</span>
                                                        </c:when>
                                                        <c:when test="${order.status == 'Approved'}">
                                                            <span class="badge badge-info">Approuvée</span>
                                                        </c:when>
                                                        <c:when test="${order.status == 'Completed'}">
                                                            <span class="badge badge-success">Terminée</span>
                                                        </c:when>
                                                        <c:when test="${order.status == 'Cancelled'}">
                                                            <span class="badge badge-error">Annulée</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge">${order.status}</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:set var="itemCount" value="${itemCounts[order.salesOrderID]}"/>
                                                    ${itemCount != null ? itemCount : 0}
                                                </td>
                                                <td>
                                                    <strong><fmt:formatNumber value="${order.totalAmount}" pattern="#,##0"/> FCFA</strong>
                                                </td>
                                                <td>
                                                    <div class="action-buttons">
                                                        <a href="${pageContext.request.contextPath}/sales/order/view?id=${order.salesOrderID}"
                                                           class="btn btn-sm btn-view">Voir</a>
                                                        <a href="${pageContext.request.contextPath}/sales/receipt?orderId=${order.salesOrderID}"
                                                           target="_blank"
                                                           class="btn btn-sm btn-secondary">Reçu</a>
                                                    </div>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <div class="summary-bar">
                                <span>${orders.size()} vente(s) affichée(s)</span>
                                <span>
                                    <c:set var="totalRevenue" value="0"/>
                                    <c:forEach var="order" items="${orders}">
                                        <c:set var="totalRevenue" value="${totalRevenue + order.totalAmount}"/>
                                    </c:forEach>
                                    Chiffre d'affaires filtré :
                                    <span class="summary-total"><fmt:formatNumber value="${totalRevenue}" pattern="#,##0"/> FCFA</span>
                                </span>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="empty-state">
                                <div class="empty-state-icon" aria-hidden="true">
                                    <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                                        <path d="M14 2v6h6M9 13h6M9 17h6"/>
                                    </svg>
                                </div>
                                <h3>Aucune vente trouvée</h3>
                                <p>Aucune vente ne correspond aux filtres sélectionnés. Créez une vente ou ajustez vos critères.</p>
                                <div class="action-buttons" style="justify-content: center; margin-top: 20px;">
                                    <a href="${pageContext.request.contextPath}/sales" class="btn btn-primary">Créer une vente</a>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </main>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function () {
            const startDate = document.getElementById('startDate');
            const endDate = document.getElementById('endDate');
            const today = new Date().toISOString().split('T')[0];

            const oneMonthAgo = new Date();
            oneMonthAgo.setMonth(oneMonthAgo.getMonth() - 1);
            const oneMonthAgoStr = oneMonthAgo.toISOString().split('T')[0];

            if (!startDate.value) {
                startDate.value = oneMonthAgoStr;
            }
            if (!endDate.value) {
                endDate.value = today;
            }

            startDate.addEventListener('change', function () {
                endDate.min = this.value;
            });
            endDate.addEventListener('change', function () {
                startDate.max = this.value;
            });
        });
    </script>
</body>
</html>
