<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Item, java.util.List, java.text.DecimalFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Low Stock Alerts - Inventory Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --primary: #2C5F5D; --primary-light: #3A7B78;
            --secondary: #D4A574; --accent: #E8956F;
            --bg: #F8F6F3; --surface: #FFFFFF;
            --text: #1A1A1A; --text-muted: #6B7280; --border: #E5E7EB;
            --success: #059669; --warning: #F59E0B; --error: #DC2626;
        }
        body { font-family: 'Manrope', sans-serif; background: var(--bg); color: var(--text); line-height: 1.6; }
        .layout { display: flex; min-height: 100vh; }
        .main-content { flex: 1; margin-left: 280px; padding: 32px 40px; }
        .breadcrumb { display: flex; gap: 8px; align-items: center; font-size: 14px; color: var(--text-muted); margin-bottom: 16px; }
        .breadcrumb a { color: var(--primary); text-decoration: none; }
        .page-header { margin-bottom: 32px; }
        .page-title h1 { font-family: 'Literata', serif; font-size: 36px; font-weight: 600; margin-bottom: 6px; display: flex; align-items: center; gap: 12px; }
        .page-title h1 .icon { font-size: 40px; }
        .page-title p { color: var(--text-muted); font-size: 15px; }
        .alert-banner { background: rgba(245, 158, 11, 0.1); border: 2px solid var(--warning); border-radius: 12px; padding: 20px 24px; margin-bottom: 24px; display: flex; align-items: center; gap: 16px; }
        .alert-banner-icon { font-size: 32px; }
        .alert-banner-content h3 { font-size: 18px; font-weight: 600; margin-bottom: 4px; color: var(--text); }
        .alert-banner-content p { font-size: 14px; color: var(--text-muted); }
        .card { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; overflow: hidden; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04); }
        .card-header { padding: 24px 28px; border-bottom: 1px solid var(--border); background: rgba(44, 95, 93, 0.02); }
        .card-title { font-family: 'Literata', serif; font-size: 20px; font-weight: 600; }
        table { width: 100%; border-collapse: collapse; }
        thead th { padding: 16px 28px; text-align: left; font-size: 12px; font-weight: 700; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.8px; border-bottom: 1px solid var(--border); background: rgba(44, 95, 93, 0.03); }
        tbody td { padding: 20px 28px; border-bottom: 1px solid var(--border); font-size: 15px; }
        tbody tr { transition: background 0.2s; }
        tbody tr:hover { background: rgba(245, 158, 11, 0.03); }
        tbody tr.critical { background: rgba(220, 38, 38, 0.03); }
        tbody tr.critical:hover { background: rgba(220, 38, 38, 0.05); }
        .badge { display: inline-block; padding: 6px 12px; border-radius: 8px; font-size: 12px; font-weight: 600; text-transform: uppercase; }
        .stock-critical { background: rgba(220, 38, 38, 0.1); color: #DC2626; }
        .stock-low { background: rgba(245, 158, 11, 0.1); color: #F59E0B; }
        .stock-value { font-weight: 700; font-size: 16px; }
        .stock-value.critical { color: var(--error); }
        .stock-value.warning { color: var(--warning); }
        .action-buttons { display: flex; gap: 8px; }
        .btn { display: inline-flex; align-items: center; gap: 8px; padding: 12px 24px; font-size: 15px; font-weight: 600; border: none; border-radius: 10px; cursor: pointer; text-decoration: none; transition: all 0.3s; font-family: 'Manrope', sans-serif; }
        .btn-small { padding: 8px 14px; font-size: 13px; }
        .btn-primary { background: var(--primary); color: white; box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2); }
        .btn-primary:hover { background: var(--primary-light); transform: translateY(-2px); }
        .btn-view { background: rgba(44, 95, 93, 0.08); color: var(--primary); border: 1px solid rgba(44, 95, 93, 0.2); }
        .btn-view:hover { background: var(--primary); color: white; }
        .btn-secondary { background: rgba(107, 114, 128, 0.1); color: var(--text-muted); }
        .btn-secondary:hover { background: rgba(107, 114, 128, 0.2); }
        .empty-state { text-align: center; padding: 80px 20px; color: var(--text-muted); }
        .empty-state-icon { font-size: 64px; margin-bottom: 20px; }
        .empty-state h3 { font-family: 'Literata', serif; font-size: 24px; margin-bottom: 12px; color: var(--success); }
        @media (max-width: 768px) {
            .main-content { margin-left: 0; padding: 20px; }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="breadcrumb">
                <a href="${pageContext.request.contextPath}/dashboard">Home</a>
                <span>›</span>
                <a href="${pageContext.request.contextPath}/items">Items</a>
                <span>›</span>
                <span>Low Stock Alerts</span>
            </div>

            <%
                List<Item> lowStockItems = (List<Item>) request.getAttribute("lowStockItems");
                DecimalFormat df = new DecimalFormat("#,##0.00");
                int totalItems = lowStockItems != null ? lowStockItems.size() : 0;
            %>

            <div class="page-header">
                <div class="page-title">
                    <h1>
                        <span class="icon">⚠️</span>
                        Low Stock Alerts
                    </h1>
                    <p><%= totalItems %> item<%= totalItems != 1 ? "s" : "" %> need<%= totalItems == 1 ? "s" : "" %> attention</p>
                </div>
            </div>

            <% if (totalItems > 0) { %>
            <div class="alert-banner">
                <div class="alert-banner-icon">📋</div>
                <div class="alert-banner-content">
                    <h3>Action Required</h3>
                    <p>The following items are below their reorder levels and need to be restocked.</p>
                </div>
            </div>
            <% } %>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Items Below Reorder Level</h2>
                </div>

                <% if (totalItems > 0) { %>
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Item Name</th>
                                <th>Category</th>
                                <th>Current Stock</th>
                                <th>Reorder Level</th>
                                <th>Difference</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Item item : lowStockItems) {
                                // Note: We need to get current stock from somewhere
                                // For now, using 0 as placeholder - in production, this would come from itemDetails
                                int currentStock = 0; // This should be passed from servlet
                                int reorderLevel = item.getReorderLevel();
                                int difference = reorderLevel - currentStock;
                                boolean isCritical = currentStock == 0;
                            %>
                                <tr <%= isCritical ? "class=\"critical\"" : "" %>>
                                    <td><strong>#<%= item.getItemID() %></strong></td>
                                    <td><strong><%= item.getItemName() %></strong></td>
                                    <td>Category #<%= item.getCategoryID() %></td>
                                    <td>
                                        <span class="stock-value <%= isCritical ? "critical" : "warning" %>">
                                            <%= currentStock %> <%= item.getUnit() %>
                                        </span>
                                    </td>
                                    <td><%= reorderLevel %> <%= item.getUnit() %></td>
                                    <td style="color: var(--error); font-weight: 600;">
                                        -<%= difference %> <%= item.getUnit() %>
                                    </td>
                                    <td>
                                        <% if (isCritical) { %>
                                            <span class="badge stock-critical">OUT OF STOCK</span>
                                        <% } else { %>
                                            <span class="badge stock-low">LOW STOCK</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/items/view?id=<%= item.getItemID() %>" 
                                               class="btn btn-small btn-view">View</a>
                                            <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" 
                                               class="btn btn-small btn-primary">Reorder</a>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="empty-state">
                        <div class="empty-state-icon">✓</div>
                        <h3>All Stock Levels Good!</h3>
                        <p>No items are currently below their reorder levels.</p>
                        <br>
                        <a href="${pageContext.request.contextPath}/items" class="btn btn-secondary">
                            <span>←</span>
                            <span>Back to Items</span>
                        </a>
                    </div>
                <% } %>
            </div>

            <% if (totalItems > 0) { %>
            <div style="margin-top: 24px;">
                <a href="${pageContext.request.contextPath}/items" class="btn btn-secondary">
                    <span>←</span>
                    <span>Back to Items</span>
                </a>
            </div>
            <% } %>
        </main>
    </div>
</body>
</html>
