<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mouvements de stock - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../../common/styles.css" %>

        .content-container {
            max-width: 1400px;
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

        .movement-route {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--text);
            font-weight: 500;
        }

        .movement-arrow {
            color: var(--primary);
            font-weight: 700;
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
        }

        .status-completed {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }

        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .table-scroll {
            overflow-x: auto;
        }

        .table-actions form {
            display: inline;
        }

        .btn-sm-danger {
            padding: 8px 12px;
            font-size: 13px;
            border-radius: 8px;
            border: 1px solid rgba(220, 38, 38, 0.2);
            background: rgba(220, 38, 38, 0.08);
            color: var(--error);
            cursor: pointer;
            font-weight: 600;
        }

        .btn-sm-danger:hover {
            background: rgba(220, 38, 38, 0.14);
        }

        .empty-cell {
            padding: 48px 24px;
            text-align: center;
            color: var(--text-muted);
        }

        .empty-cell strong {
            display: block;
            color: var(--text);
            font-size: 16px;
            margin-bottom: 6px;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../../common/sidebar.jsp" %>

        <main class="main-content">
            <%@ include file="../../../common/topbar.jsp" %>

            <div class="content">
                <div class="content-container">
                    <div class="page-header">
                        <div class="page-title">
                            <h1>Mouvements de stock</h1>
                            <p>Suivez les transferts de stock entre emplacements.</p>
                        </div>
                        <a href="${pageContext.request.contextPath}/stock/movements/add" class="btn btn-primary">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                            Nouveau mouvement
                        </a>
                    </div>

                    <% if (request.getParameter("success") != null) { %>
                        <div class="alert alert-success">
                            <span>
                                <% if ("moved".equals(request.getParameter("success"))) { %>
                                    Mouvement de stock enregistré avec succès.
                                <% } else if ("cancelled".equals(request.getParameter("success"))) { %>
                                    Mouvement de stock annulé avec succès.
                                <% } else { %>
                                    Opération effectuée avec succès.
                                <% } %>
                            </span>
                        </div>
                    <% } %>

                    <% if (request.getParameter("error") != null) { %>
                        <div class="alert alert-error">
                            <span><%= request.getParameter("error") %></span>
                        </div>
                    <% } %>

                    <div class="data-table-container">
                        <div class="table-scroll">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Date</th>
                                        <th>Produit</th>
                                        <th>Lot</th>
                                        <th>Transfert</th>
                                        <th>Quantité</th>
                                        <th>Effectué par</th>
                                        <th>Motif</th>
                                        <th>Statut</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        List<StockMovement> movements = (List<StockMovement>) request.getAttribute("movements");
                                        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm", Locale.FRENCH);

                                        if (movements != null && !movements.isEmpty()) {
                                            for (StockMovement movement : movements) {
                                                Item item = Item.findById(Utils.DatabaseConnection.getConnection(), movement.getItemID());
                                                Batch batch = Batch.findById(Utils.DatabaseConnection.getConnection(), movement.getBatchID());
                                                Location fromLocation = Location.findById(Utils.DatabaseConnection.getConnection(), movement.getFromLocationID());
                                                Location toLocation = Location.findById(Utils.DatabaseConnection.getConnection(), movement.getToLocationID());
                                                String status = movement.getStatus() != null ? movement.getStatus() : "";
                                                boolean completed = "Completed".equalsIgnoreCase(status);
                                    %>
                                        <tr>
                                            <td><strong>#<%= movement.getMovementID() %></strong></td>
                                            <td><%= movement.getMovementDate() != null ? dateFormat.format(movement.getMovementDate()) : "-" %></td>
                                            <td><%= item != null ? item.getItemName() : "Inconnu" %></td>
                                            <td><%= batch != null ? batch.getBatchNumber() : "Inconnu" %></td>
                                            <td>
                                                <span class="movement-route">
                                                    <span><%= fromLocation != null ? fromLocation.getLocationName() : "Inconnu" %></span>
                                                    <span class="movement-arrow" aria-hidden="true">→</span>
                                                    <span><%= toLocation != null ? toLocation.getLocationName() : "Inconnu" %></span>
                                                </span>
                                            </td>
                                            <td><strong><%= movement.getQuantity() %></strong></td>
                                            <td><%= movement.getMovedBy() != null ? movement.getMovedBy() : "-" %></td>
                                            <td><%= movement.getReason() != null && !movement.getReason().trim().isEmpty() ? movement.getReason() : "-" %></td>
                                            <td>
                                                <span class="status-badge <%= completed ? "status-completed" : "status-cancelled" %>">
                                                    <%= completed ? "Terminé" : "Annulé" %>
                                                </span>
                                            </td>
                                            <td class="table-actions">
                                                <% if (completed) { %>
                                                    <form method="post" action="${pageContext.request.contextPath}/stock/movements"
                                                          onsubmit="return confirm('Annuler ce mouvement ? Le transfert de stock sera inversé.');">
                                                        <input type="hidden" name="action" value="cancelMovement">
                                                        <input type="hidden" name="movementID" value="<%= movement.getMovementID() %>">
                                                        <input type="hidden" name="reason" value="Annulé par l'utilisateur">
                                                        <button type="submit" class="btn-sm-danger">Annuler</button>
                                                    </form>
                                                <% } else { %>
                                                    <span class="text-muted">-</span>
                                                <% } %>
                                            </td>
                                        </tr>
                                    <%
                                            }
                                        } else {
                                    %>
                                        <tr>
                                            <td colspan="10">
                                                <div class="empty-cell">
                                                    <strong>Aucun mouvement de stock</strong>
                                                    <span>Créez un nouveau mouvement pour transférer du stock entre emplacements.</span>
                                                </div>
                                            </td>
                                        </tr>
                                    <%
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
