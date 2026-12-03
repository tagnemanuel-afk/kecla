<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Category, java.util.List, java.util.Locale, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Categories - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-header {
            margin-bottom: 32px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }
        
        .page-title h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .page-title p {
            color: var(--text-muted);
            font-size: 15px;
        }
        
        .alert {
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 12px;
            border: 1px solid transparent;
        }
        
        .alert:before {
            content: '';
            display: block;
            width: 20px;
            height: 20px;
            background-size: contain;
            background-repeat: no-repeat;
            flex-shrink: 0;
        }
        
        .alert-success {
            background: rgba(5, 150, 105, 0.05);
            color: var(--success);
            border-color: rgba(5, 150, 105, 0.2);
        }
        
        .alert-success:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23059669"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.05);
            color: var(--error);
            border-color: rgba(220, 38, 38, 0.2);
        }
        
        .alert-error:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23DC2626"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>');
        }
        
        .dashboard-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            transition: transform 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
        }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--primary);
            line-height: 1;
            margin-bottom: 8px;
        }
        
        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
            font-weight: 500;
        }
        
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .card-header {
            padding: 24px 32px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(44, 95, 93, 0.02);
        }
        
        .card-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .search-container {
            position: relative;
            width: 320px;
        }
        
        .search-input {
            width: 100%;
            padding: 12px 16px 12px 44px;
            border: 2px solid var(--border);
            border-radius: 10px;
            font-size: 15px;
            font-family: 'DM Sans', sans-serif;
            transition: all 0.3s ease;
            background: var(--surface);
            color: var(--text);
        }
        
        .search-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .search-icon {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            min-width: 800px;
        }
        
        .data-table th {
            text-align: left;
            padding: 20px 32px;
            font-size: 12px;
            font-weight: 700;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.8px;
            background: rgba(44, 95, 93, 0.03);
            border-bottom: 2px solid var(--border);
        }
        
        .data-table td {
            padding: 20px 32px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            color: var(--text);
            vertical-align: middle;
        }
        
        .data-table tbody tr {
            transition: background-color 0.2s ease;
        }
        
        .data-table tbody tr:hover {
            background-color: rgba(44, 95, 93, 0.02);
        }
        
        .badge {
            display: inline-flex;
            align-items: center;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            letter-spacing: 0.2px;
        }
        
        .badge-success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .badge-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .badge-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .action-group {
            display: flex;
            gap: 8px;
        }
        
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 16px;
            font-size: 14px;
            font-weight: 600;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.3s ease;
            font-family: 'DM Sans', sans-serif;
        }
        
        .btn-sm {
            padding: 6px 12px;
            font-size: 13px;
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(44, 95, 93, 0.15);
        }
        
        .btn-secondary {
            background: var(--surface);
            color: var(--text);
            border: 2px solid var(--border);
        }
        
        .btn-secondary:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .btn-view {
            background: rgba(44, 95, 93, 0.08);
            color: var(--primary);
            border: 1px solid rgba(44, 95, 93, 0.2);
        }
        
        .btn-view:hover {
            background: var(--primary);
            color: white;
        }
        
        .btn-edit {
            background: rgba(245, 158, 11, 0.08);
            color: var(--warning);
            border: 1px solid rgba(245, 158, 11, 0.2);
        }
        
        .btn-edit:hover {
            background: var(--warning);
            color: white;
        }
        
        .btn-delete {
            background: rgba(220, 38, 38, 0.08);
            color: var(--error);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }
        
        .btn-delete:hover {
            background: var(--error);
            color: white;
        }
        
        .empty-state {
            padding: 80px 20px;
            text-align: center;
            color: var(--text-muted);
        }
        
        .empty-state-icon {
            margin-bottom: 20px;
            color: var(--text-muted);
            opacity: 0.5;
        }
        
        .empty-state h3 {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .empty-state p {
            font-size: 14px;
            margin-bottom: 24px;
            max-width: 400px;
            margin-left: auto;
            margin-right: auto;
        }
        
        .pagination {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 32px;
            border-top: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .pagination-info {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .pagination-controls {
            display: flex;
            gap: 8px;
        }
        
        .pagination-btn {
            padding: 8px 16px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: var(--surface);
            color: var(--text);
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .pagination-btn:hover:not(:disabled) {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .pagination-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .search-container {
                width: 100%;
            }
            
            .dashboard-cards {
                grid-template-columns: 1fr;
            }
            
            .card-header {
                flex-direction: column;
                gap: 16px;
                align-items: stretch;
            }
            
            .pagination {
                flex-direction: column;
                gap: 16px;
                text-align: center;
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
                        <h1>Catégories de produits</h1>
                        <p>Organisez et gérez les catégories de votre inventaire.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/categories/add" class="btn btn-primary">
                        <span class="btn-icon">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 5v14M5 12h14"/>
                            </svg>
                        </span>
                        <span>Nouvelle catégorie</span>
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        <span>
                            <% if ("created".equals(request.getParameter("success"))) { %>
                                Catégorie créée avec succès.
                            <% } else if ("updated".equals(request.getParameter("success"))) { %>
                                Catégorie mise à jour avec succès.
                            <% } else if ("deleted".equals(request.getParameter("success"))) { %>
                                Catégorie désactivée avec succès.
                            <% } %>
                        </span>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        <span><%= request.getParameter("error") %></span>
                    </div>
                <% } %>
                
                <%
                    List<Category> categories = (List<Category>) request.getAttribute("categories");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy", Locale.FRENCH);
                    int activeCount = 0;
                    int totalCount = categories != null ? categories.size() : 0;
                    
                    if (categories != null) {
                        for (Category cat : categories) {
                            if (cat.isActive()) activeCount++;
                        }
                    }
                    int activeRate = totalCount > 0 ? Math.round(activeCount * 100f / totalCount) : 0;
                %>
                
                <div class="dashboard-cards">
                    <div class="stat-card">
                        <div class="stat-value"><%= totalCount %></div>
                        <div class="stat-label">Catégories au total</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" style="color: var(--success);"><%= activeCount %></div>
                        <div class="stat-label">Catégories actives</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" style="color: var(--warning);"><%= totalCount - activeCount %></div>
                        <div class="stat-label">Catégories inactives</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value" style="color: var(--primary);"><%= activeRate %>%</div>
                        <div class="stat-label">Taux d'activité</div>
                    </div>
                </div>
                
                <div class="card">
                    <div class="card-header">
                        <h2 class="card-title">Toutes les catégories</h2>
                        <div class="search-container">
                            <svg class="search-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <circle cx="11" cy="11" r="8"/>
                                <path d="m21 21-4.35-4.35"/>
                            </svg>
                            <input type="text" 
                                   class="search-input" 
                                   placeholder="Rechercher une catégorie…" 
                                   id="searchInput"
                                   aria-label="Rechercher une catégorie"
                                   onkeyup="filterTable()">
                        </div>
                    </div>
                    
                    <% if (categories != null && !categories.isEmpty()) { %>
                        <div class="table-container">
                            <table class="data-table" id="categoriesTable">
                                <thead>
                                    <tr>
                                        <th width="80">ID</th>
                                        <th width="200">Nom de la catégorie</th>
                                        <th>Description</th>
                                        <th width="100">Statut</th>
                                        <th width="120">Date de création</th>
                                        <th width="200">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Category category : categories) { %>
                                        <tr>
                                            <td>
                                                <strong>#<%= category.getCategoryID() %></strong>
                                            </td>
                                            <td>
                                                <strong><%= category.getCategoryName() %></strong>
                                            </td>
                                            <td>
                                                <span style="color: var(--text-muted);">
                                                    <%= category.getDescription() != null && !category.getDescription().isEmpty() ? 
                                                        category.getDescription().length() > 60 ? 
                                                        category.getDescription().substring(0, 60) + "..." : 
                                                        category.getDescription() : 
                                                        "<span style='color: var(--text-muted); font-style: italic;'>Aucune description</span>" 
                                                    %>
                                                </span>
                                            </td>
                                            <td>
                                                <% if (category.isActive()) { %>
                                                    <span class="badge badge-success">Active</span>
                                                <% } else { %>
                                                    <span class="badge badge-error">Inactive</span>
                                                <% } %>
                                            </td>
                                            <td>
                                                <span style="color: var(--text-muted); font-size: 13px;">
                                                    <%= category.getCreatedDate() != null ? dateFormat.format(category.getCreatedDate()) : "-" %>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="action-group">
                                                    <a href="${pageContext.request.contextPath}/categories/view?id=<%= category.getCategoryID() %>" 
                                                       class="btn btn-sm btn-view">
                                                        <span class="btn-icon">
                                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                                                <circle cx="12" cy="12" r="3"/>
                                                            </svg>
                                                        </span>
                                                        Voir
                                                    </a>
                                                    <a href="${pageContext.request.contextPath}/categories/edit?id=<%= category.getCategoryID() %>" 
                                                       class="btn btn-sm btn-edit">
                                                        <span class="btn-icon">
                                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                                <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                                                <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                                                            </svg>
                                                        </span>
                                                        Modifier
                                                    </a>
                                                    <% if (category.isActive()) { %>
                                                        <form method="post" 
                                                              action="${pageContext.request.contextPath}/categories" 
                                                              style="display: inline;"
                                                              onsubmit="return confirm('Voulez-vous vraiment désactiver cette catégorie ?');">
                                                            <input type="hidden" name="action" value="delete">
                                                            <input type="hidden" name="id" value="<%= category.getCategoryID() %>">
                                                            <button type="submit" class="btn btn-sm btn-delete">
                                                                <span class="btn-icon">
                                                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                                        <path d="M3 6h18M19 6v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"/>
                                                                    </svg>
                                                                </span>
                                                                Désactiver
                                                            </button>
                                                        </form>
                                                    <% } else { %>
                                                        <form method="post" 
                                                              action="${pageContext.request.contextPath}/categories" 
                                                              style="display: inline;"
                                                              onsubmit="return confirm('Voulez-vous vraiment réactiver cette catégorie ?');">
                                                            <input type="hidden" name="action" value="activate">
                                                            <input type="hidden" name="id" value="<%= category.getCategoryID() %>">
                                                            <button type="submit" class="btn btn-sm" style="background: rgba(5, 150, 105, 0.08); color: var(--success); border: 1px solid rgba(5, 150, 105, 0.2);">
                                                                <span class="btn-icon">
                                                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                                        <path d="M5 13l4 4L19 7"/>
                                                                    </svg>
                                                                </span>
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
                        
                        <div class="pagination">
                            <div class="pagination-info">
                                <%= totalCount %> catégorie<%= totalCount > 1 ? "s" : "" %> affichée<%= totalCount > 1 ? "s" : "" %>
                            </div>
                            <div class="pagination-controls">
                                <button class="pagination-btn" disabled>
                                    Précédent
                                </button>
                                <span style="padding: 8px 16px; color: var(--text-muted);">Page 1</span>
                                <button class="pagination-btn" disabled>
                                    Suivant
                                </button>
                            </div>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1">
                                    <path d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-6l-2-2H5a2 2 0 00-2 2z"/>
                                </svg>
                            </div>
                            <h3>Aucune catégorie</h3>
                            <p>Commencez par créer une catégorie pour organiser votre inventaire.</p>
                            <a href="${pageContext.request.contextPath}/categories/add" class="btn btn-primary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 5v14M5 12h14"/>
                                    </svg>
                                </span>
                                <span>Créer la première catégorie</span>
                            </a>
                        </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        function filterTable() {
            const input = document.getElementById('searchInput');
            const filter = input.value.toLowerCase();
            const table = document.getElementById('categoriesTable');
            const rows = table.getElementsByTagName('tr');
            
            for (let i = 1; i < rows.length; i++) {
                const cells = rows[i].getElementsByTagName('td');
                let found = false;
                
                for (let j = 0; j < cells.length - 1; j++) { // Exclude actions column
                    const cellText = cells[j].textContent || cells[j].innerText;
                    if (cellText.toLowerCase().indexOf(filter) > -1) {
                        found = true;
                        break;
                    }
                }
                
                rows[i].style.display = found ? '' : 'none';
            }
        }
        
        // Add keyboard shortcuts
        document.addEventListener('keydown', function(e) {
            // Ctrl/Cmd + F to focus search
            if ((e.ctrlKey || e.metaKey) && e.key === 'f') {
                e.preventDefault();
                document.getElementById('searchInput').focus();
            }
            
            // Ctrl/Cmd + N to add new category
            if ((e.ctrlKey || e.metaKey) && e.key === 'n') {
                e.preventDefault();
                window.location.href = '${pageContext.request.contextPath}/categories/add';
            }
        });
        
        // Auto-refresh statistics every 30 seconds
        let refreshInterval;
        
        function startAutoRefresh() {
            refreshInterval = setInterval(() => {
                // In a real application, you would fetch updated data here
                console.log('Refreshing category statistics...');
            }, 30000);
        }
        
        function stopAutoRefresh() {
            if (refreshInterval) {
                clearInterval(refreshInterval);
            }
        }
        
        // Start auto-refresh when page loads
        window.addEventListener('load', startAutoRefresh);
        
        // Stop auto-refresh when page is not visible
        document.addEventListener('visibilitychange', function() {
            if (document.hidden) {
                stopAutoRefresh();
            } else {
                startAutoRefresh();
            }
        });
    </script>
</body>
</html>