<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Item, model.Category, java.util.List, java.util.Map, java.text.DecimalFormat, java.text.SimpleDateFormat" %>
<%
    List<Map<String, Object>> items = (List<Map<String, Object>>) request.getAttribute("items");
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    DecimalFormat df = new DecimalFormat("#,##0.00");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Boissons & Produits - KeclaSARL Yaoundé Jouvence</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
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
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
        }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
            font-weight: 500;
        }
        
        .stat-trend {
            font-size: 12px;
            font-weight: 600;
            margin-top: 8px;
        }
        
        .trend-up {
            color: var(--success);
        }
        
        .trend-down {
            color: var(--error);
        }
        
        .data-table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .table-header {
            padding: 24px 28px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
        }
        
        .table-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .table-filters {
            display: flex;
            gap: 12px;
            align-items: center;
            flex-wrap: wrap;
        }
        
        .search-box {
            padding: 10px 16px 10px 40px;
            border: 2px solid var(--border);
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            width: 280px;
            background: var(--surface);
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="%236B7280" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>');
            background-repeat: no-repeat;
            background-position: 12px center;
            background-size: 16px;
            transition: all 0.3s ease;
        }
        
        .search-box:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .filter-select {
            padding: 10px 16px;
            border: 2px solid var(--border);
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            background: var(--surface);
            color: var(--text);
            transition: all 0.3s ease;
        }
        
        .filter-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .table-responsive {
            overflow-x: auto;
        }
        
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        .data-table th {
            padding: 16px 28px;
            text-align: left;
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
            white-space: nowrap;
        }
        
        .data-table td {
            padding: 20px 28px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            vertical-align: middle;
        }
        
        .data-table tbody tr {
            transition: background 0.2s ease;
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .stock-badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .stock-out {
            background: rgba(220, 38, 38, 0.08);
            color: var(--error);
        }
        
        .stock-low {
            background: rgba(245, 158, 11, 0.08);
            color: var(--warning);
        }
        
        .stock-adequate {
            background: rgba(234, 179, 8, 0.08);
            color: #EAB308;
        }
        
        .stock-sufficient {
            background: rgba(5, 150, 105, 0.08);
            color: var(--success);
        }
        
        .action-buttons {
            display: flex;
            gap: 8px;
        }
        
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 24px;
            font-size: 15px;
            font-weight: 600;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.3s ease;
            font-family: 'DM Sans', sans-serif;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(44, 95, 93, 0.15);
        }
        
        .btn-sm {
            padding: 8px 14px;
            font-size: 13px;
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
            font-size: 48px;
            margin-bottom: 20px;
            opacity: 0.3;
        }
        
        .empty-state h3 {
            font-family: 'Crimson Pro', serif;
            font-size: 24px;
            margin-bottom: 12px;
            color: var(--text);
        }
        
        .empty-state p {
            font-size: 15px;
            margin-bottom: 24px;
            max-width: 400px;
            margin-left: auto;
            margin-right: auto;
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
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .table-header {
                flex-direction: column;
                align-items: stretch;
            }
            
            .search-box {
                width: 100%;
            }
            
            .table-filters {
                width: 100%;
            }
            
            .filter-select {
                flex: 1;
            }
            
            .action-buttons {
                flex-wrap: wrap;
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
                        <h1>Produits &amp; Boissons du Dépôt</h1>
                        <p>Gérez votre catalogue et suivez les niveaux de stock en temps réel.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/items/add" class="btn btn-primary">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M12 5v14m-7-7h14"/>
                        </svg>
                        <span>Nouveau produit</span>
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        <% String success = request.getParameter("success");
                           if ("created".equals(success)) { %>
                            Produit créé avec succès.
                        <% } else if ("updated".equals(success)) { %>
                            Produit mis à jour avec succès.
                        <% } else if ("deleted".equals(success)) { %>
                            Produit désactivé avec succès.
                        <% } else if ("pricesUpdated".equals(success)) { %>
                            Prix mis à jour pour <%= request.getParameter("count") %> produit(s).
                        <% } %>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        <span><%= request.getParameter("error") %></span>
                    </div>
                <% } %>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value">
                            <%= items != null ? items.size() : 0 %>
                        </div>
                        <div class="stat-label">Références au catalogue</div>
                        <div class="stat-trend">Produits actifs dans le dépôt</div>
                    </div>
                    
                    <div class="stat-card">
                        <%
                            int lowStockCount = 0;
                            int outOfStockCount = 0;
                            if (items != null) {
                                for (Map<String, Object> itemData : items) {
                                    String stockStatus = (String) itemData.get("stockStatus");
                                    if ("LOW_STOCK".equals(stockStatus)) lowStockCount++;
                                    if ("OUT_OF_STOCK".equals(stockStatus)) outOfStockCount++;
                                }
                            }
                        %>
                        <div class="stat-value" style="color: var(--warning);"><%= lowStockCount %></div>
                        <div class="stat-label">Produits en stock faible</div>
                        <div class="stat-trend <%= lowStockCount > 0 ? "trend-up" : "" %>">
                            <%= lowStockCount > 0 ? "À réapprovisionner" : "Niveaux corrects" %>
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-value" style="color: var(--error);"><%= outOfStockCount %></div>
                        <div class="stat-label">Produits en rupture</div>
                        <div class="stat-trend <%= outOfStockCount > 0 ? "trend-up" : "" %>">
                            <%= outOfStockCount > 0 ? "Action requise" : "Aucune rupture" %>
                        </div>
                    </div>
                    
                    <div class="stat-card">
                        <%
                            int totalValue = 0;
                            if (items != null) {
                                for (Map<String, Object> itemData : items) {
                                    Item item = (Item) itemData.get("item");
                                    int currentStock = (int) itemData.get("currentStock");
                                    totalValue += currentStock * item.getUnitPrice();
                                }
                            }
                        %>
                        <div class="stat-value"><%= df.format(totalValue) %> FCFA</div>
                        <div class="stat-label">Valeur du stock</div>
                        <div class="stat-trend">Estimation au prix unitaire</div>
                    </div>
                </div>
                
                <div class="data-table-container">
                    <div class="table-header">
                        <h2 class="table-title">Catalogue des produits</h2>
                        <div class="table-filters">
                            <input type="text" class="search-box" placeholder="Rechercher un produit..." id="searchInput" aria-label="Rechercher un produit">
                            <select class="filter-select" id="categoryFilter" aria-label="Filtrer par catégorie">
                                <option value="">Toutes les catégories</option>
                                <% if (categories != null) {
                                    for (Category cat : categories) { %>
                                    <option value="<%= cat.getCategoryID() %>"><%= cat.getCategoryName() %></option>
                                <% }
                                } %>
                            </select>
                            <select class="filter-select" id="stockFilter" aria-label="Filtrer par niveau de stock">
                                <option value="">Tous les niveaux</option>
                                <option value="OUT_OF_STOCK">Rupture</option>
                                <option value="LOW_STOCK">Stock faible</option>
                                <option value="ADEQUATE">Adéquat</option>
                                <option value="SUFFICIENT">Suffisant</option>
                            </select>
                        </div>
                    </div>
                    
                    <% if (items != null && !items.isEmpty()) { %>
                        <div class="table-responsive">
                            <table class="data-table" id="itemsTable">
                                <thead>
                                    <tr>
                                        <th>Réf.</th>
                                        <th>Produit</th>
                                        <th>Catégorie</th>
                                        <th>Code-barres</th>
                                        <th>Prix</th>
                                        <th>Stock actuel</th>
                                        <th>Statut</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Map<String, Object> itemData : items) {
                                        Item item = (Item) itemData.get("item");
                                        int currentStock = (int) itemData.get("currentStock");
                                        String stockStatus = (String) itemData.get("stockStatus");
                                        
                                        String statusClass = "";
                                        String statusLabel = stockStatus;
                                        switch(stockStatus) {
                                            case "OUT_OF_STOCK": statusClass = "stock-out"; statusLabel = "Rupture"; break;
                                            case "LOW_STOCK": statusClass = "stock-low"; statusLabel = "Stock faible"; break;
                                            case "ADEQUATE": statusClass = "stock-adequate"; statusLabel = "Adéquat"; break;
                                            case "SUFFICIENT": statusClass = "stock-sufficient"; statusLabel = "Suffisant"; break;
                                        }
                                        
                                        // Get category name
                                        String categoryName = "Catégorie #" + item.getCategoryID();
                                        if (categories != null) {
                                            for (Category cat : categories) {
                                                if (cat.getCategoryID() == item.getCategoryID()) {
                                                    categoryName = cat.getCategoryName();
                                                    break;
                                                }
                                            }
                                        }
                                    %>
                                        <tr data-category="<%= item.getCategoryID() %>" data-status="<%= stockStatus %>" data-search="<%= item.getItemName().toLowerCase() %> <%= item.getBarcode() != null ? item.getBarcode().toLowerCase() : "" %> <%= categoryName.toLowerCase() %>">
                                            <td>
                                                <strong>#<%= item.getItemID() %></strong>
                                            </td>
                                            <td>
                                                <strong><%= item.getItemName() %></strong>
                                                <% if (item.getDescription() != null && !item.getDescription().isEmpty()) { %>
                                                    <div style="font-size: 12px; color: var(--text-muted); margin-top: 4px;">
                                                        <%= item.getDescription().length() > 50 ? item.getDescription().substring(0, 50) + "..." : item.getDescription() %>
                                                    </div>
                                                <% } %>
                                            </td>
                                            <td><%= categoryName %></td>
                                            <td><code><%= item.getBarcode() != null && !item.getBarcode().isEmpty() ? item.getBarcode() : "—" %></code></td>
                                            <td>
                                                <strong><%= df.format(item.getUnitPrice()) %> FCFA</strong>
                                                <div style="font-size: 12px; color: var(--text-muted);">par <%= item.getUnit() %></div>
                                            </td>
                                            <td>
                                                <div><strong><%= currentStock %> <%= item.getUnit() %></strong></div>
                                                <% if (item.getReorderLevel() > 0) { %>
                                                    <div style="font-size: 12px; color: var(--text-muted);">
                                                        Seuil : <%= item.getReorderLevel() %>
                                                    </div>
                                                <% } %>
                                                <% if (currentStock <= item.getReorderLevel() && currentStock > 0) { %>
                                                    <div style="font-size: 11px; color: var(--warning); margin-top: 2px;">
                                                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: middle;">
                                                            <path d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L4.346 16.5c-.77.833.192 2.5 1.732 2.5z"/>
                                                        </svg>
                                                        Sous le seuil de réapprovisionnement
                                                    </div>
                                                <% } %>
                                            </td>
                                            <td>
                                                <span class="stock-badge <%= statusClass %>">
                                                    <%= statusLabel %>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="action-buttons">
                                                    <a href="${pageContext.request.contextPath}/items/view?id=<%= item.getItemID() %>" class="btn btn-sm btn-view" title="Voir le détail">
                                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                                            <circle cx="12" cy="12" r="3"/>
                                                        </svg>
                                                        Voir
                                                    </a>
                                                    <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" class="btn btn-sm btn-edit" title="Modifier le produit">
                                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                            <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                                            <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                                                        </svg>
                                                        Modifier
                                                    </a>
                                                    <% if (item.isActive()) { %>
                                                        <form method="post" action="${pageContext.request.contextPath}/items" style="display: inline;">
                                                            <input type="hidden" name="action" value="delete">
                                                            <input type="hidden" name="id" value="<%= item.getItemID() %>">
                                                            <button type="submit" class="btn btn-sm btn-delete" 
                                                                    onclick="return confirm('Voulez-vous vraiment désactiver ce produit ? Les nouveaux lots ne pourront plus être ajoutés.')"
                                                                    title="Désactiver le produit">
                                                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                                    <path d="M3 6h18M19 6v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"/>
                                                                </svg>
                                                                Désactiver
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
                            <div class="empty-state-icon">
                                <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1">
                                    <path d="M20.5 7.5l-.586-.585A2 2 0 0018.172 6.5H5.828a2 2 0 00-1.414.586L3.5 7.5m17 0H3.5m17 0v10a2 2 0 01-2 2h-12a2 2 0 01-2-2v-10m4 4h.01M12 11.5h.01M16 15.5h.01M12 15.5h.01M8 15.5h.01"/>
                                </svg>
                            </div>
                            <h3>Aucun produit trouvé</h3>
                            <p>Commencez par ajouter votre premier produit au catalogue du dépôt.</p>
                            <a href="${pageContext.request.contextPath}/items/add" class="btn btn-primary">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 5v14m-7-7h14"/>
                                </svg>
                                Ajouter un produit
                            </a>
                        </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Filter table function
        function filterTable() {
            const searchInput = document.getElementById('searchInput');
            const categoryFilter = document.getElementById('categoryFilter');
            const stockFilter = document.getElementById('stockFilter');
            const rows = document.querySelectorAll('#itemsTable tbody tr');
            
            const searchTerm = searchInput.value.toLowerCase();
            const selectedCategory = categoryFilter.value;
            const selectedStatus = stockFilter.value;
            
            let visibleCount = 0;
            
            rows.forEach(row => {
                const searchText = row.dataset.search || '';
                const category = row.dataset.category;
                const status = row.dataset.status;
                
                const matchesSearch = !searchTerm || searchText.includes(searchTerm);
                const matchesCategory = !selectedCategory || category === selectedCategory;
                const matchesStatus = !selectedStatus || status === selectedStatus;
                
                if (matchesSearch && matchesCategory && matchesStatus) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });
            
            // Show/hide empty state if needed
            const emptyState = document.querySelector('.empty-state');
            if (visibleCount === 0 && rows.length > 0) {
                if (!emptyState) {
                    const tableBody = document.querySelector('#itemsTable tbody');
                    const emptyRow = document.createElement('tr');
                    emptyRow.innerHTML = `
                        <td colspan="8" style="text-align: center; padding: 60px 20px; color: var(--text-muted);">
                            <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" style="opacity: 0.3; margin-bottom: 16px;">
                                <path d="M9.172 16.172a4 4 0 015.656 0M9 10h.01M15 10h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                            <h3 style="font-family: 'Crimson Pro', serif; font-size: 20px; margin-bottom: 8px; color: var(--text);">No matching items</h3>
                            <p>Try adjusting your search or filters</p>
                        </td>
                    `;
                    tableBody.appendChild(emptyRow);
                }
            } else if (emptyState) {
                emptyState.remove();
            }
        }
        
        // Event listeners for filtering
        document.getElementById('searchInput').addEventListener('keyup', filterTable);
        document.getElementById('categoryFilter').addEventListener('change', filterTable);
        document.getElementById('stockFilter').addEventListener('change', filterTable);
        
        // Initialize filtering
        window.addEventListener('DOMContentLoaded', filterTable);
        
        // Add keyboard shortcuts
        document.addEventListener('keydown', (e) => {
            // Ctrl/Cmd + F focuses search
            if ((e.ctrlKey || e.metaKey) && e.key === 'f') {
                e.preventDefault();
                document.getElementById('searchInput').focus();
            }
            
            // Clear filters with Escape
            if (e.key === 'Escape') {
                document.getElementById('searchInput').value = '';
                document.getElementById('categoryFilter').value = '';
                document.getElementById('stockFilter').value = '';
                filterTable();
            }
        });
    </script>
</body>
</html>