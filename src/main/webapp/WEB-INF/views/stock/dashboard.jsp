<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Dashboard - Pharmacy Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2C5F5D;
            --primary-light: #3A7B78;
            --primary-dark: #1F4543;
            --secondary: #D4A574;
            --accent: #E8956F;
            --background: #F8F6F3;
            --surface: #FFFFFF;
            --text: #1A1A1A;
            --text-muted: #6B7280;
            --border: #E5E7EB;
            --success: #059669;
            --warning: #F59E0B;
            --error: #DC2626;
            --info: #3B82F6;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Manrope', sans-serif;
            background: var(--background);
            color: var(--text);
            line-height: 1.6;
        }
        
        .layout {
            display: flex;
            min-height: 100vh;
        }
        
        .main-content {
            flex: 1;
            margin-left: 280px;
            transition: margin-left 0.3s ease;
        }
        
        .topbar {
            background: var(--surface);
            border-bottom: 1px solid var(--border);
            padding: 1rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .content {
            padding: 2rem;
        }
        
        .breadcrumb {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 1.5rem;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }
        
        .page-header {
            margin-bottom: 2rem;
        }
        
        .page-header h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }
        
        .page-header p {
            color: var(--text-muted);
            font-size: 1rem;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .stat-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 1.5rem;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
            border-left: 4px solid var(--primary);
        }
        
        .stat-card.success {
            border-left-color: var(--success);
        }
        
        .stat-card.warning {
            border-left-color: var(--warning);
        }
        
        .stat-card.error {
            border-left-color: var(--error);
        }
        
        .stat-card.info {
            border-left-color: var(--info);
        }
        
        .stat-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 1rem;
        }
        
        .stat-icon {
            font-size: 2rem;
        }
        
        .stat-label {
            color: var(--text-muted);
            font-size: 0.875rem;
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.25rem;
        }
        
        .stat-description {
            color: var(--text-muted);
            font-size: 0.875rem;
        }
        
        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(450px, 1fr));
            gap: 1.5rem;
        }
        
        .dashboard-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 1.5rem;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }
        
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--border);
        }
        
        .card-title {
            font-family: 'Literata', serif;
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--primary-dark);
        }
        
        .card-link {
            color: var(--primary);
            text-decoration: none;
            font-size: 0.875rem;
            font-weight: 500;
        }
        
        .card-link:hover {
            color: var(--primary-dark);
        }
        
        .alert-list {
            list-style: none;
        }
        
        .alert-item {
            padding: 1rem;
            margin-bottom: 0.75rem;
            border-radius: 8px;
            background: var(--background);
            border-left: 3px solid var(--warning);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .alert-item.critical {
            border-left-color: var(--error);
            background: rgba(220, 38, 38, 0.05);
        }
        
        .alert-info {
            flex: 1;
        }
        
        .alert-name {
            font-weight: 600;
            color: var(--text);
            margin-bottom: 0.25rem;
        }
        
        .alert-details {
            font-size: 0.875rem;
            color: var(--text-muted);
        }
        
        .alert-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 12px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .badge-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .badge-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .badge-pending {
            background: rgba(59, 130, 246, 0.1);
            color: var(--info);
        }
        
        .empty-state {
            text-align: center;
            padding: 3rem 1rem;
            color: var(--text-muted);
        }
        
        .empty-icon {
            font-size: 3rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }
        
        .empty-message {
            font-size: 1rem;
            margin-bottom: 0.5rem;
        }
        
        .action-buttons {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            font-size: 0.95rem;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
            box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2);
        }
        
        .btn-primary:hover {
            background: var(--primary-light);
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(44, 95, 93, 0.3);
        }
        
        .btn-secondary {
            background: var(--secondary);
            color: white;
            box-shadow: 0 4px 12px rgba(212, 165, 116, 0.2);
        }
        
        .btn-secondary:hover {
            background: #C89963;
            transform: translateY(-2px);
        }
        
        @media (max-width: 1024px) {
            .main-content {
                margin-left: 200px;
            }
        }
        
        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }
            
            .content {
                padding: 1rem;
            }
            
            .stats-grid,
            .dashboard-grid {
                grid-template-columns: 1fr;
            }
            
            .action-buttons {
                flex-direction: column;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a> / 
                    <span>Stock Overview</span>
                </div>
                
                <div class="page-header">
                    <h1>📦 Stock Dashboard</h1>
                    <p>Monitor your inventory levels, track stock movements, and manage alerts</p>
                </div>
                
                <%
                    Map<String, Object> valuation = (Map<String, Object>) request.getAttribute("valuation");
                    List<Item> lowStockItems = (List<Item>) request.getAttribute("lowStockItems");
                    List<StockAdjustment> pendingAdjustments = (List<StockAdjustment>) request.getAttribute("pendingAdjustments");
                    List<Batch> expiringSoon = (List<Batch>) request.getAttribute("expiringSoon");
                    
                    double totalValue = valuation != null ? (Double) valuation.get("totalValue") : 0.0;
                    int uniqueItems = valuation != null ? (Integer) valuation.get("uniqueItems") : 0;
                    int totalUnits = valuation != null ? (Integer) valuation.get("totalUnits") : 0;
                    
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance(new Locale("en", "US"));
                    NumberFormat numberFormat = NumberFormat.getNumberInstance(new Locale("en", "US"));
                %>
                
                <!-- Statistics Grid -->
                <div class="stats-grid">
                    <div class="stat-card success">
                        <div class="stat-header">
                            <div class="stat-icon">💰</div>
                        </div>
                        <div class="stat-label">Total Stock Value</div>
                        <div class="stat-value"><%= currencyFormat.format(totalValue) %></div>
                        <div class="stat-description">Current inventory valuation</div>
                    </div>
                    
                    <div class="stat-card info">
                        <div class="stat-header">
                            <div class="stat-icon">📦</div>
                        </div>
                        <div class="stat-label">Unique Items</div>
                        <div class="stat-value"><%= numberFormat.format(uniqueItems) %></div>
                        <div class="stat-description">Different products in stock</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-header">
                            <div class="stat-icon">📊</div>
                        </div>
                        <div class="stat-label">Total Units</div>
                        <div class="stat-value"><%= numberFormat.format(totalUnits) %></div>
                        <div class="stat-description">Total quantity in inventory</div>
                    </div>
                    
                    <div class="stat-card <%= (lowStockItems != null && lowStockItems.size() > 0) ? "warning" : "success" %>">
                        <div class="stat-header">
                            <div class="stat-icon">⚠️</div>
                        </div>
                        <div class="stat-label">Low Stock Alerts</div>
                        <div class="stat-value"><%= lowStockItems != null ? lowStockItems.size() : 0 %></div>
                        <div class="stat-description">Items below reorder level</div>
                    </div>
                </div>
                
                <!-- Quick Actions -->
                <div class="action-buttons">
                    <a href="${pageContext.request.contextPath}/stock/entries/add" class="btn btn-primary">
                        ➕ Receive Stock
                    </a>
                    <a href="${pageContext.request.contextPath}/stock/dispatches/add" class="btn btn-secondary">
                        📤 Dispatch Stock
                    </a>
                    <a href="${pageContext.request.contextPath}/stock/movements/add" class="btn btn-secondary">
                        🔄 Move Stock
                    </a>
                    <a href="${pageContext.request.contextPath}/stock/adjustments/add" class="btn btn-secondary">
                        ⚙️ Adjust Stock
                    </a>
                </div>
                
                <!-- Dashboard Cards Grid -->
                <div class="dashboard-grid" style="margin-top: 2rem;">
                    <!-- Low Stock Alerts -->
                    <div class="dashboard-card">
                        <div class="card-header">
                            <h2 class="card-title">⚠️ Low Stock Alerts</h2>
                            <a href="${pageContext.request.contextPath}/items/lowstock" class="card-link">View All →</a>
                        </div>
                        
                        <% if (lowStockItems != null && lowStockItems.size() > 0) { %>
                            <ul class="alert-list">
                                <% 
                                    int displayCount = Math.min(5, lowStockItems.size());
                                    for (int i = 0; i < displayCount; i++) {
                                        Item item = lowStockItems.get(i);
                                        int currentStock = item.getCurrentStock(Utils.DatabaseConnection.getConnection());
                                        boolean isCritical = currentStock == 0;
                                %>
                                    <li class="alert-item <%= isCritical ? "critical" : "" %>">
                                        <div class="alert-info">
                                            <div class="alert-name"><%= item.getItemName() %></div>
                                            <div class="alert-details">
                                                Current: <%= currentStock %> | Reorder: <%= item.getReorderLevel() %>
                                            </div>
                                        </div>
                                        <span class="alert-badge <%= isCritical ? "badge-error" : "badge-warning" %>">
                                            <%= isCritical ? "Out of Stock" : "Low Stock" %>
                                        </span>
                                    </li>
                                <% } %>
                            </ul>
                        <% } else { %>
                            <div class="empty-state">
                                <div class="empty-icon">✅</div>
                                <div class="empty-message">All items are adequately stocked</div>
                            </div>
                        <% } %>
                    </div>
                    
                    <!-- Pending Adjustments -->
                    <div class="dashboard-card">
                        <div class="card-header">
                            <h2 class="card-title">⏳ Pending Adjustments</h2>
                            <a href="${pageContext.request.contextPath}/stock/adjustments" class="card-link">View All →</a>
                        </div>
                        
                        <% if (pendingAdjustments != null && pendingAdjustments.size() > 0) { %>
                            <ul class="alert-list">
                                <% 
                                    int displayCount = Math.min(5, pendingAdjustments.size());
                                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                                    for (int i = 0; i < displayCount; i++) {
                                        StockAdjustment adj = pendingAdjustments.get(i);
                                        Item item = Item.findById(Utils.DatabaseConnection.getConnection(), adj.getItemID());
                                %>
                                    <li class="alert-item">
                                        <div class="alert-info">
                                            <div class="alert-name"><%= item != null ? item.getItemName() : "Unknown Item" %></div>
                                            <div class="alert-details">
                                                <%= adj.getAdjustmentType() %>: <%= adj.getQuantityChange() > 0 ? "+" : "" %><%= adj.getQuantityChange() %> units
                                                <br><small><%= dateFormat.format(adj.getAdjustmentDate()) %></small>
                                            </div>
                                        </div>
                                        <span class="alert-badge badge-pending">Pending</span>
                                    </li>
                                <% } %>
                            </ul>
                        <% } else { %>
                            <div class="empty-state">
                                <div class="empty-icon">✅</div>
                                <div class="empty-message">No pending adjustments</div>
                            </div>
                        <% } %>
                    </div>
                    
                    <!-- Expiring Soon -->
                    <div class="dashboard-card">
                        <div class="card-header">
                            <h2 class="card-title">📅 Expiring Soon (30 days)</h2>
                            <a href="${pageContext.request.contextPath}/batches" class="card-link">View All →</a>
                        </div>
                        
                        <% if (expiringSoon != null && expiringSoon.size() > 0) { %>
                            <ul class="alert-list">
                                <% 
                                    int displayCount = Math.min(5, expiringSoon.size());
                                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                                    for (int i = 0; i < displayCount; i++) {
                                        Batch batch = expiringSoon.get(i);
                                        Item item = Item.findById(Utils.DatabaseConnection.getConnection(), batch.getItemID());
                                        boolean isExpired = batch.isExpired();
                                %>
                                    <li class="alert-item <%= isExpired ? "critical" : "" %>">
                                        <div class="alert-info">
                                            <div class="alert-name"><%= item != null ? item.getItemName() : "Unknown Item" %></div>
                                            <div class="alert-details">
                                                Batch: <%= batch.getBatchNumber() %> | Expires: <%= dateFormat.format(batch.getExpirationDate()) %>
                                            </div>
                                        </div>
                                        <span class="alert-badge <%= isExpired ? "badge-error" : "badge-warning" %>">
                                            <%= isExpired ? "Expired" : "Expiring" %>
                                        </span>
                                    </li>
                                <% } %>
                            </ul>
                        <% } else { %>
                            <div class="empty-state">
                                <div class="empty-icon">✅</div>
                                <div class="empty-message">No batches expiring soon</div>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
