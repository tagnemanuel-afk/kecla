<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map, java.util.List, java.text.NumberFormat, java.util.Locale, model.Item" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tableau de bord - KeclaSARL Yaoundé Jouvence</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .dashboard-container {
            max-width: 1400px;
            margin: 0 auto;
        }
        
        .welcome-message {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 20px;
            padding: 40px;
            margin-bottom: 40px;
            color: white;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .welcome-text h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 36px;
            font-weight: 600;
            margin-bottom: 8px;
            color: white;
        }
        
        .welcome-text p {
            font-size: 16px;
            opacity: 0.9;
            margin-bottom: 0;
            color: rgba(255, 255, 255, 0.9);
        }
        
        .welcome-actions {
            display: flex;
            gap: 16px;
        }
        
        .btn-white {
            background: white;
            color: var(--primary);
            padding: 12px 24px;
            border-radius: 10px;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            font-size: 15px;
        }
        
        .btn-white:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(255, 255, 255, 0.2);
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 24px;
            margin-bottom: 40px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }
        
        .stat-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 12px 24px rgba(44, 95, 93, 0.1);
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
        }
        
        .stat-card.primary::before {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
        }
        
        .stat-card.success::before {
            background: linear-gradient(135deg, var(--success) 0%, #10B981 100%);
        }
        
        .stat-card.warning::before {
            background: linear-gradient(135deg, var(--warning) 0%, #FBBF24 100%);
        }
        
        .stat-card.accent::before {
            background: linear-gradient(135deg, var(--accent) 0%, #FF7E5F 100%);
        }
        
        .stat-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 20px;
        }
        
        .stat-icon {
            width: 56px;
            height: 56px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            font-weight: 600;
        }
        
        .stat-icon.primary {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .stat-icon.success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .stat-icon.warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .stat-icon.accent {
            background: rgba(232, 149, 111, 0.1);
            color: var(--accent);
        }
        
        .stat-value {
            font-size: 40px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 4px;
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-label {
            font-size: 15px;
            color: var(--text-muted);
            font-weight: 500;
        }
        
        .stat-details {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 12px;
        }
        
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 24px;
            margin-bottom: 40px;
        }
        
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
        }
        
        .card-title {
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 28px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        .role-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 0;
            border-bottom: 1px solid var(--border);
        }
        
        .role-item:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }
        
        .role-item:first-child {
            padding-top: 0;
        }
        
        .role-name {
            font-size: 15px;
            font-weight: 500;
            color: var(--text);
        }
        
        .role-count {
            font-size: 18px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .quick-actions {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .action-btn {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 16px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            text-decoration: none;
            color: var(--text);
            transition: border-color 0.18s ease, background-color 0.18s ease, box-shadow 0.18s ease;
        }
        
        .action-btn:hover {
            border-color: var(--primary);
            background: rgba(36, 91, 88, 0.02);
            box-shadow: 0 1px 3px rgba(16, 32, 28, 0.05);
        }

        .action-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            flex-shrink: 0;
            color: var(--primary);
            background: rgba(36, 91, 88, 0.08);
            border-radius: 10px;
        }

        .action-icon svg {
            width: 19px;
            height: 19px;
        }

        .action-copy {
            display: flex;
            flex-direction: column;
            flex: 1;
            min-width: 0;
        }

        .action-arrow {
            flex-shrink: 0;
            color: var(--text-subtle);
            transition: transform 0.18s ease, color 0.18s ease;
        }

        .action-btn:hover .action-arrow {
            color: var(--primary);
            transform: translateX(2px);
        }
        
        .action-btn-title {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 3px;
            color: var(--text);
        }
        
        .action-btn-desc {
            font-size: 12.5px;
            color: var(--text-muted);
            line-height: 1.5;
        }
        
        .recent-activity {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
        }
        
        .activity-list {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        .activity-item {
            display: flex;
            gap: 16px;
            align-items: flex-start;
        }
        
        .activity-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            background: rgba(44, 95, 93, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            flex-shrink: 0;
        }
        
        .activity-content {
            flex: 1;
        }
        
        .activity-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .activity-time {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-state-icon {
            font-size: 48px;
            margin-bottom: 16px;
            opacity: 0.5;
        }
        
        .products-card {
            background: var(--surface);
            border-radius: 16px;
            padding: 24px;
            border: 1px solid var(--border);
            margin-bottom: 32px;
        }
        .products-header {
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            margin-bottom: 16px;
        }
        .search-box {
            padding: 10px 14px;
            border: 1px solid var(--border);
            border-radius: 10px;
            font-size: 14px;
            min-width: 240px;
            max-width: 100%;
            font-family: inherit;
        }
        .products-table {
            width: 100%;
            border-collapse: collapse;
        }
        .products-table th, .products-table td {
            padding: 12px 10px;
            text-align: left;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
        }
        .products-table th {
            color: var(--text-muted);
            font-weight: 600;
            font-size: 12px;
            text-transform: uppercase;
        }
        .badge-ok { background: rgba(5,150,105,0.12); color: #059669; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; white-space: nowrap; }
        .badge-low { background: rgba(245,158,11,0.14); color: #D97706; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; white-space: nowrap; }
        .badge-out { background: rgba(220,38,38,0.12); color: #DC2626; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; white-space: nowrap; }
        .btn-mini { padding: 6px 10px; border-radius: 8px; font-size: 12px; font-weight: 600; text-decoration: none; display: inline-block; margin-right: 4px; }
        .btn-mini-edit { background: rgba(44,95,93,0.1); color: var(--primary); }
        .btn-mini-view { background: rgba(212,165,116,0.18); color: #8B5E34; }

        @media (max-width: 1200px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }
        
        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .welcome-message {
                flex-direction: column;
                text-align: center;
                gap: 24px;
            }
            
            .welcome-actions {
                flex-direction: column;
                width: 100%;
            }
            
            .btn-white {
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="dashboard-container">
                <!-- Welcome Section -->
                <div class="welcome-message">
                    <div class="welcome-text">
                        <h1>Bienvenue, <%= session.getAttribute("name") != null ? session.getAttribute("name") : "KeclaSARL" %></h1>
                        <p>KeclaSARL • Dépôt de Boissons — Yaoundé, Jouvence</p>
                    </div>
                    <div class="welcome-actions">
                        <a href="${pageContext.request.contextPath}/sales" class="btn-white">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M5 3h14v18l-3-2-3 2-3-2-3 2V3Z"/>
                                <path d="M9 8h6M9 12h6"/>
                            </svg>
                            Nouvelle facture
                        </a>
                        <a href="${pageContext.request.contextPath}/items/add" class="btn-white">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
                                <path d="M12 5v14M5 12h14"/>
                            </svg>
                            Ajouter un produit
                        </a>
                    </div>
                </div>

                <!-- Statistics -->
                <%
                    Map<String, Object> statistics = (Map<String, Object>) request.getAttribute("statistics");
                    boolean hasStats = statistics != null && Boolean.TRUE.equals(statistics.get("success"));
                    int totalAdmins = hasStats ? ((Number) statistics.get("totalAdmins")).intValue() : 0;
                    int activeAdmins = hasStats ? ((Number) statistics.get("activeAdmins")).intValue() : 0;
                    String userRole = (String) session.getAttribute("role");

                    Map<String, Object> invSummary = (Map<String, Object>) request.getAttribute("inventorySummary");
                    boolean hasInv = invSummary != null && Boolean.TRUE.equals(invSummary.get("success"));
                    int totalItems = hasInv && invSummary.get("totalItems") != null ? ((Number) invSummary.get("totalItems")).intValue() : 0;
                    int totalUnits = hasInv && invSummary.get("totalUnits") != null ? ((Number) invSummary.get("totalUnits")).intValue() : 0;
                    double totalValue = hasInv && invSummary.get("totalValue") != null ? ((Number) invSummary.get("totalValue")).doubleValue() : 0.0;
                    int lowStockItems = hasInv && invSummary.get("lowStockItems") != null ? ((Number) invSummary.get("lowStockItems")).intValue() : 0;

                    NumberFormat fcfaFormat = NumberFormat.getInstance(Locale.FRANCE);
                    fcfaFormat.setMaximumFractionDigits(0);

                    List<Map<String, Object>> storeProducts = (List<Map<String, Object>>) request.getAttribute("storeProducts");
                %>

                <div class="stats-grid">
                    <div class="stat-card primary">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value"><%= totalItems %></div>
                                <div class="stat-label">Produits / Boissons</div>
                            </div>
                            <div class="stat-icon primary" aria-hidden="true">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M21 8l-9-5-9 5 9 5 9-5Z"/>
                                    <path d="M3 8v8l9 5 9-5V8"/>
                                    <path d="M12 13v8"/>
                                </svg>
                            </div>
                        </div>
                        <div class="stat-details">
                            Références actives dans le dépôt
                        </div>
                    </div>

                    <div class="stat-card success">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value"><%= fcfaFormat.format(totalUnits) %></div>
                                <div class="stat-label">Stock Total</div>
                            </div>
                            <div class="stat-icon success" aria-hidden="true">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M3 7l9-4 9 4-9 4-9-4Z"/>
                                    <path d="M3 12l9 4 9-4M3 17l9 4 9-4"/>
                                </svg>
                            </div>
                        </div>
                        <div class="stat-details">
                            Casiers, packs et cartons disponibles
                        </div>
                    </div>

                    <div class="stat-card accent">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value" style="font-size: 24px;"><%= fcfaFormat.format(totalValue) %> FCFA</div>
                                <div class="stat-label">Valeur du Stock</div>
                            </div>
                            <div class="stat-icon accent" aria-hidden="true">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                    <circle cx="12" cy="12" r="9"/>
                                    <path d="M8 9.5c0-1.4 1.6-2.5 4-2.5s4 1.1 4 2.5-1.6 2.5-4 2.5-4 1.1-4 2.5 1.6 2.5 4 2.5 4-1.1 4-2.5"/>
                                    <path d="M12 5v2M12 17v2"/>
                                </svg>
                            </div>
                        </div>
                        <div class="stat-details">
                            Estimation totale du magasin
                        </div>
                    </div>

                    <div class="stat-card warning">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value"><%= lowStockItems %></div>
                                <div class="stat-label">Stock Faible / Rupture</div>
                            </div>
                            <div class="stat-icon warning" aria-hidden="true">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M12 3 2.5 20h19L12 3Z"/>
                                    <path d="M12 9v5M12 17h.01"/>
                                </svg>
                            </div>
                        </div>
                        <div class="stat-details">
                            Boissons à réapprovisionner rapidement
                        </div>
                    </div>
                </div>

                <!-- Produits du Magasin -->
                <div class="products-card">
                    <div class="products-header">
                        <div>
                            <h3 class="card-title" style="margin-bottom: 4px;">Produits du Magasin (KeclaSARL)</h3>
                            <p style="font-size: 13px; color: var(--text-muted);">Kadji, UCB, Brasseries (SABC), Guinness, RT & Autres</p>
                        </div>
                        <div style="display: flex; gap: 10px; flex-wrap: wrap; align-items: center;">
                            <input type="text" id="dashboardSearch" class="search-box" placeholder="Rechercher une boisson..." oninput="filterDashboardProducts()">
                            <a href="${pageContext.request.contextPath}/items" class="btn btn-secondary" style="padding: 8px 14px; font-size: 13px;">Tout voir</a>
                        </div>
                    </div>

                    <% if (storeProducts != null && !storeProducts.isEmpty()) { %>
                    <table class="products-table" id="dashboardProductsTable">
                        <thead>
                            <tr>
                                <th>Produit / Boisson</th>
                                <th>Unité</th>
                                <th>Prix Unitaire</th>
                                <th>En Stock</th>
                                <th>Statut</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> row : storeProducts) {
                                Item item = (Item) row.get("item");
                                int qty = row.get("currentStock") != null ? ((Number) row.get("currentStock")).intValue() : 0;
                                String status = (String) row.get("stockStatus");
                                String badgeClass = "badge-ok";
                                String statusLabel = "Disponible";
                                if ("OUT_OF_STOCK".equals(status)) { badgeClass = "badge-out"; statusLabel = "Rupture"; }
                                else if ("LOW_STOCK".equals(status)) { badgeClass = "badge-low"; statusLabel = "Stock faible"; }
                            %>
                            <tr class="product-row">
                                <td><strong><%= item.getItemName() %></strong></td>
                                <td><%= item.getUnit() %></td>
                                <td><%= fcfaFormat.format(item.getUnitPrice()) %> FCFA</td>
                                <td><strong><%= qty %></strong></td>
                                <td><span class="<%= badgeClass %>"><%= statusLabel %></span></td>
                                <td style="white-space: nowrap;">
                                    <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" class="btn-mini btn-mini-edit">Modifier</a>
                                    <a href="${pageContext.request.contextPath}/items/view?id=<%= item.getItemID() %>" class="btn-mini btn-mini-view">Détails</a>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                    <% } else { %>
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M21 8l-9-5-9 5 9 5 9-5Z"/>
                                    <path d="M3 8v8l9 5 9-5V8"/>
                                    <path d="M12 13v8"/>
                                </svg>
                            </div>
                            <h3>Aucun produit enregistré</h3>
                            <p>Ajoutez vos premières boissons (Kadji, 33 Export, RT...) pour commencer.</p>
                        </div>
                    <% } %>
                </div>

                <!-- Content Grid -->
                <div class="content-grid">
                    <!-- Quick Actions -->
                    <div class="card">
                        <h3 class="card-title">Actions Rapides</h3>
                        <div class="quick-actions">
                            <a href="${pageContext.request.contextPath}/sales" class="action-btn">
                                <span class="action-icon" aria-hidden="true">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M5 3h14v18l-3-2-3 2-3-2-3 2V3Z"/>
                                        <path d="M9 8h6M9 12h6"/>
                                    </svg>
                                </span>
                                <span class="action-copy">
                                    <span class="action-btn-title">Créer une facture</span>
                                    <span class="action-btn-desc">Vendre des boissons et générer une facture client</span>
                                </span>
                                <svg class="action-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M9 18l6-6-6-6"/>
                                </svg>
                            </a>
                            <a href="${pageContext.request.contextPath}/stock/entries/add" class="action-btn">
                                <span class="action-icon" aria-hidden="true">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M12 3v12M7 10l5 5 5-5"/>
                                        <path d="M4 19h16"/>
                                    </svg>
                                </span>
                                <span class="action-copy">
                                    <span class="action-btn-title">Entrée de stock</span>
                                    <span class="action-btn-desc">Enregistrer un arrivage fournisseur</span>
                                </span>
                                <svg class="action-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M9 18l6-6-6-6"/>
                                </svg>
                            </a>
                            <a href="${pageContext.request.contextPath}/stock/dispatches/add" class="action-btn">
                                <span class="action-icon" aria-hidden="true">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M12 15V3M7 8l5-5 5 5"/>
                                        <path d="M4 19h16"/>
                                    </svg>
                                </span>
                                <span class="action-copy">
                                    <span class="action-btn-title">Sortie de stock</span>
                                    <span class="action-btn-desc">Retirer des casiers ou packs du dépôt</span>
                                </span>
                                <svg class="action-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M9 18l6-6-6-6"/>
                                </svg>
                            </a>
                            <a href="${pageContext.request.contextPath}/items/add" class="action-btn">
                                <span class="action-icon" aria-hidden="true">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M12 5v14M5 12h14"/>
                                        <circle cx="12" cy="12" r="9"/>
                                    </svg>
                                </span>
                                <span class="action-copy">
                                    <span class="action-btn-title">Nouveau produit</span>
                                    <span class="action-btn-desc">Ajouter une boisson au catalogue</span>
                                </span>
                                <svg class="action-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M9 18l6-6-6-6"/>
                                </svg>
                            </a>
                        </div>
                    </div>

                    <!-- Team & System Info -->
                    <div class="card">
                        <h3 class="card-title">Équipe & Dépôt</h3>
                        <div class="role-item">
                            <span class="role-name">Structure</span>
                            <span class="role-count" style="font-size: 14px;">KeclaSARL</span>
                        </div>
                        <div class="role-item">
                            <span class="role-name">Localisation</span>
                            <span class="role-count" style="font-size: 14px;">Yaoundé, Jouvence</span>
                        </div>
                        <div class="role-item">
                            <span class="role-name">Votre Rôle</span>
                            <span class="role-count" style="font-size: 14px;"><%= userRole != null ? userRole : "Admin" %></span>
                        </div>
                        <div class="role-item">
                            <span class="role-name">Comptes Actifs</span>
                            <span class="role-count"><%= activeAdmins %> / <%= totalAdmins %></span>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
    <script>
        function filterDashboardProducts() {
            var q = (document.getElementById('dashboardSearch').value || '').toLowerCase();
            var rows = document.querySelectorAll('#dashboardProductsTable .product-row');
            rows.forEach(function(row) {
                var text = row.textContent.toLowerCase();
                row.style.display = text.indexOf(q) !== -1 ? '' : 'none';
            });
        }
    </script>
</body>
</html>