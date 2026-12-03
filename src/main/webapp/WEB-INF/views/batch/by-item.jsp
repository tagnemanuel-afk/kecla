<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> batchesData = (Map<String, Object>) request.getAttribute("batchesData");
    List<Map<String, Object>> batches = batchesData != null ?
        (List<Map<String, Object>>) batchesData.get("batches") : new ArrayList<>();
    Item item = batchesData != null ? (Item) batchesData.get("item") : null;
    int totalBatches = batchesData != null ? (Integer) batchesData.get("totalBatches") : 0;

    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy", Locale.FRENCH);
    NumberFormat currencyFormat = NumberFormat.getNumberInstance(Locale.FRANCE);
    currencyFormat.setMinimumFractionDigits(0);
    currencyFormat.setMaximumFractionDigits(0);
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lots par produit - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>

        .content-container {
            max-width: 1200px;
            margin: 0 auto;
        }

        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
            margin-bottom: 24px;
            flex-wrap: wrap;
        }

        .page-title h1 {
            font-size: 30px;
            margin-bottom: 6px;
        }

        .page-title p {
            color: var(--text-muted);
            font-size: 14px;
        }

        .info-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            box-shadow: var(--shadow-xs);
            padding: 24px;
            margin-bottom: 24px;
        }

        .info-card h2 {
            font-size: 17px;
            font-weight: 700;
            margin-bottom: 12px;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 16px;
            padding: 12px 0;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
        }

        .info-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }

        .info-label {
            color: var(--text-muted);
            font-weight: 500;
        }

        .info-value {
            color: var(--text);
            font-weight: 600;
            text-align: right;
        }

        .table-scroll {
            overflow-x: auto;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
        }

        .badge-expired,
        .badge-critical {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .badge-warning {
            background: rgba(245, 158, 11, 0.12);
            color: #B45309;
        }

        .badge-attention {
            background: rgba(201, 155, 100, 0.16);
            color: #8A5A24;
        }

        .badge-good {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }

        .action-buttons {
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            border-radius: 8px;
            color: var(--text-muted);
            text-decoration: none;
            transition: background-color 0.15s ease, color 0.15s ease;
        }

        .btn-icon:hover {
            background: var(--surface-muted);
            color: var(--primary);
        }

        .empty-state {
            padding: 48px 24px;
            text-align: center;
            color: var(--text-muted);
        }

        .empty-state-icon {
            width: 56px;
            height: 56px;
            margin: 0 auto 16px;
            border-radius: 16px;
            background: var(--surface-muted);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
        }

        .empty-state h3 {
            font-size: 17px;
            color: var(--text);
            margin-bottom: 6px;
        }

        .empty-state p {
            margin-bottom: 18px;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>

        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>

            <div class="content">
                <div class="content-container">
                    <% if (item == null) { %>
                        <div class="alert alert-error" style="margin-top: 8px;">
                            <span>Produit introuvable.</span>
                        </div>
                        <a href="${pageContext.request.contextPath}/batches" class="btn btn-secondary">
                            Retour aux lots
                        </a>
                    <% } else { %>
                        <div class="page-header">
                            <div class="page-title">
                                <h1>Lots de <%= item.getItemName() %></h1>
                                <p>Consultez tous les lots enregistrés pour ce produit.</p>
                            </div>
                            <a href="${pageContext.request.contextPath}/batches" class="btn btn-secondary">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="19" y1="12" x2="5" y2="12"></line><polyline points="12 19 5 12 12 5"></polyline></svg>
                                Retour aux lots
                            </a>
                        </div>

                        <div class="info-card">
                            <h2>Informations produit</h2>
                            <div class="info-row">
                                <span class="info-label">Nom du produit</span>
                                <span class="info-value"><%= item.getItemName() %></span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Unité</span>
                                <span class="info-value"><%= item.getUnit() != null ? item.getUnit() : "-" %></span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Prix unitaire</span>
                                <span class="info-value"><%= currencyFormat.format(item.getUnitPrice()) %> FCFA</span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Nombre de lots</span>
                                <span class="info-value"><%= totalBatches %></span>
                            </div>
                        </div>

                        <% if (batches.isEmpty()) { %>
                            <div class="data-table-container">
                                <div class="empty-state">
                                    <div class="empty-state-icon" aria-hidden="true">
                                        <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M21 8l-9-5-9 5 9 5 9-5z"></path><path d="M3 8v8l9 5 9-5V8"></path><path d="M12 13v8"></path></svg>
                                    </div>
                                    <h3>Aucun lot enregistré</h3>
                                    <p>Ce produit n'a pas encore de lot enregistré.</p>
                                    <a href="${pageContext.request.contextPath}/batches/add" class="btn btn-primary">
                                        Ajouter un premier lot
                                    </a>
                                </div>
                            </div>
                        <% } else { %>
                            <div class="data-table-container">
                                <div class="table-scroll">
                                    <table class="data-table">
                                        <thead>
                                            <tr>
                                                <th>N° de lot</th>
                                                <th>Fabrication</th>
                                                <th>Expiration</th>
                                                <th>Jours restants</th>
                                                <th>Stock actuel</th>
                                                <th>Statut</th>
                                                <th>Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% for (Map<String, Object> batchInfo : batches) {
                                                Batch batch = (Batch) batchInfo.get("batch");
                                                int currentStock = (Integer) batchInfo.get("currentStock");
                                                boolean isExpired = (Boolean) batchInfo.get("isExpired");
                                                int daysUntilExpiration = (Integer) batchInfo.get("daysUntilExpiration");

                                                String statusLabel;
                                                String statusClass;
                                                if (isExpired) {
                                                    statusLabel = "Expiré";
                                                    statusClass = "badge-expired";
                                                } else if (daysUntilExpiration <= 7) {
                                                    statusLabel = "Critique";
                                                    statusClass = "badge-critical";
                                                } else if (daysUntilExpiration <= 30) {
                                                    statusLabel = "Alerte";
                                                    statusClass = "badge-warning";
                                                } else if (daysUntilExpiration <= 90) {
                                                    statusLabel = "À surveiller";
                                                    statusClass = "badge-attention";
                                                } else {
                                                    statusLabel = "Bon";
                                                    statusClass = "badge-good";
                                                }
                                            %>
                                                <tr>
                                                    <td><strong><%= batch.getBatchNumber() %></strong></td>
                                                    <td><%= dateFormat.format(batch.getManufacturingDate()) %></td>
                                                    <td><%= dateFormat.format(batch.getExpirationDate()) %></td>
                                                    <td><%= isExpired ? "-" : daysUntilExpiration + " j" %></td>
                                                    <td><%= currentStock %> unités</td>
                                                    <td><span class="badge <%= statusClass %>"><%= statusLabel %></span></td>
                                                    <td>
                                                        <div class="action-buttons">
                                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>"
                                                               class="btn-icon" title="Voir le lot" aria-label="Voir le lot">
                                                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                                                            </a>
                                                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>"
                                                               class="btn-icon" title="Modifier le lot" aria-label="Modifier le lot">
                                                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M17 3a2.83 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z"></path></svg>
                                                            </a>
                                                        </div>
                                                    </td>
                                                </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        <% } %>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
