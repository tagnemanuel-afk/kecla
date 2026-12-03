<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Admin, java.util.List, java.util.Locale, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Administrators - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 32px;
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

        .table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
        }

        .table-header {
            padding: 24px 28px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .table-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
        }

        .search-box {
            padding: 10px 16px;
            border: 2px solid var(--border);
            border-radius: 10px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            outline: none;
            transition: all 0.3s ease;
            width: 300px;
        }

        .search-box:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.08);
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        thead th {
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

        tbody td {
            padding: 20px 28px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            color: var(--text);
        }

        tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }

        tbody tr:last-child td {
            border-bottom: none;
        }

        .badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .badge-active {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }

        .badge-inactive {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .badge-role {
            background: rgba(212, 165, 116, 0.15);
            color: var(--secondary);
        }

        .action-buttons {
            display: flex;
            gap: 8px;
        }

        .btn-small {
            padding: 8px 14px;
            font-size: 13px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
        }

        .btn-view {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }

        .btn-view:hover {
            background: var(--primary);
            color: white;
        }

        .btn-edit {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }

        .btn-edit:hover {
            background: var(--warning);
            color: white;
        }

        .btn-deactivate {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .btn-deactivate:hover {
            background: var(--error);
            color: white;
        }

        .btn-activate {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }

        .btn-activate:hover {
            background: var(--success);
            color: white;
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }

        .empty-state-icon {
            font-size: 48px;
            margin-bottom: 16px;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>

        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>

            <div class="page-header">
                <div class="page-title">
                    <h1>Gérer les administrateurs</h1>
                    <p>Consultez et gérez les comptes qui accèdent au dépôt.</p>
                </div>
                <a href="${pageContext.request.contextPath}/admin/manage?action=add" class="btn btn-primary">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                        <path d="M12 5v14m-7-7h14"/>
                    </svg>
                    <span>Nouvel administrateur</span>
                </a>
            </div>

            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    <svg width="16" height="16" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M4 10.5L8 14.5L16 5.5"/>
                    </svg>
                    <% if ("created".equals(request.getParameter("success"))) { %>
                        Administrateur créé avec succès.
                    <% } else if ("updated".equals(request.getParameter("success"))) { %>
                        Administrateur mis à jour avec succès.
                    <% } %>
                </div>
            <% } %>

            <% if (request.getParameter("message") != null) { %>
                <div class="alert alert-success">
                    <span><%= request.getParameter("message") %></span>
                </div>
            <% } %>

            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title">Tous les administrateurs</h2>
                    <input type="text" class="search-box" placeholder="Rechercher un administrateur…" id="searchInput" aria-label="Rechercher un administrateur">
                </div>

                <%
                    List<Admin> admins = (List<Admin>) request.getAttribute("admins");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm", Locale.FRENCH);
                %>

                <% if (admins != null && !admins.isEmpty()) { %>
                    <div class="table-responsive">
                    <table id="adminTable" class="data-table">
                        <thead>
                            <tr>
                                <th>Identifiant</th>
                                <th>Nom</th>
                                <th>E-mail</th>
                                <th>Rôle</th>
                                <th>Statut</th>
                                <th>Dernière connexion</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Admin admin : admins) { %>
                                <tr>
                                    <td><strong><%= admin.getUserID() %></strong></td>
                                    <td><%= admin.getName() %></td>
                                    <td><%= admin.getEmail() %></td>
                                    <td><span class="badge badge-role"><%= admin.getRole() %></span></td>
                                    <td>
                                        <% if (admin.isActive()) { %>
                                            <span class="badge badge-active">Actif</span>
                                        <% } else { %>
                                            <span class="badge badge-inactive">Inactif</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= admin.getLastLogin() != null ? 
                                            dateFormat.format(admin.getLastLogin()) : "Jamais" %>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/admin/manage?action=view&id=<%= admin.getAdminID() %>" 
                                               class="btn-small btn-view">Voir</a>
                                            <a href="${pageContext.request.contextPath}/admin/manage?action=edit&id=<%= admin.getAdminID() %>" 
                                               class="btn-small btn-edit">Modifier</a>
                                            <% if (admin.isActive() && admin.getAdminID() != (int) session.getAttribute("adminID")) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/admin/manage" style="display: inline;">
                                                    <input type="hidden" name="action" value="deactivate">
                                                    <input type="hidden" name="id" value="<%= admin.getAdminID() %>">
                                                    <button type="submit" class="btn-small btn-deactivate" 
                                                            onclick="return confirm('Désactiver cet administrateur ?')">
                                                        Désactiver
                                                    </button>
                                                </form>
                                            <% } else if (!admin.isActive()) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/admin/manage" style="display: inline;">
                                                    <input type="hidden" name="action" value="reactivate">
                                                    <input type="hidden" name="id" value="<%= admin.getAdminID() %>">
                                                    <button type="submit" class="btn-small btn-activate">
                                                        Réactiver
                                                    </button>
                                                </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                    </div>
                <% } else { %>
                    <div class="empty-state">
                        <div class="empty-state-icon" aria-hidden="true">
                            <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                                <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                                <circle cx="9" cy="7" r="4"/>
                                <path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>
                            </svg>
                        </div>
                        <h3>Aucun administrateur</h3>
                        <p>Commencez par ajouter votre premier administrateur.</p>
                    </div>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        // Simple search functionality
        document.getElementById('searchInput').addEventListener('keyup', function() {
            const searchTerm = this.value.toLowerCase();
            const tableRows = document.querySelectorAll('#adminTable tbody tr');
            
            tableRows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(searchTerm) ? '' : 'none';
            });
        });
    </script>
</body>
</html>
