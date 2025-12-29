<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Item, model.Category, java.util.Map, java.text.DecimalFormat, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Item - Inventory Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root { --primary: #2C5F5D; --primary-light: #3A7B78; --secondary: #D4A574; --accent: #E8956F; --bg: #F8F6F3; --surface: #FFFFFF; --text: #1A1A1A; --text-muted: #6B7280; --border: #E5E7EB; --success: #059669; --warning: #F59E0B; --error: #DC2626; }
        body { font-family: 'Manrope', sans-serif; background: var(--bg); color: var(--text); line-height: 1.6; }
        .layout { display: flex; min-height: 100vh; }
        .main-content { flex: 1; margin-left: 280px; padding: 32px 40px; }
        .breadcrumb { display: flex; gap: 8px; align-items: center; font-size: 14px; color: var(--text-muted); margin-bottom: 16px; }
        .breadcrumb a { color: var(--primary); text-decoration: none; }
        .page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 32px; }
        .page-title h1 { font-family: 'Literata', serif; font-size: 36px; font-weight: 600; margin-bottom: 6px; }
        .page-title p { color: var(--text-muted); font-size: 15px; }
        .badge { display: inline-block; padding: 6px 12px; border-radius: 8px; font-size: 12px; font-weight: 600; text-transform: uppercase; }
        .badge-active { background: rgba(5, 150, 105, 0.1); color: var(--success); }
        .card { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 32px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04); margin-bottom: 24px; }
        .card-title { font-family: 'Literata', serif; font-size: 20px; font-weight: 600; margin-bottom: 20px; padding-bottom: 16px; border-bottom: 1px solid var(--border); }
        .info-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 24px; }
        .info-item { }
        .info-label { font-size: 13px; font-weight: 600; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 6px; }
        .info-value { font-size: 16px; font-weight: 500; color: var(--text); }
        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin-top: 20px; }
        .stat-card { background: rgba(44, 95, 93, 0.03); border: 1px solid var(--border); border-radius: 12px; padding: 24px; text-align: center; transition: all 0.3s; }
        .stat-card.alert { background: rgba(245, 158, 11, 0.08); border-color: var(--warning); }
        .stat-card.danger { background: rgba(220, 38, 38, 0.08); border-color: var(--error); }
        .stat-value { font-size: 36px; font-weight: 700; color: var(--primary); font-family: 'Literata', serif; margin-bottom: 8px; }
        .stat-card.alert .stat-value { color: var(--warning); }
        .stat-card.danger .stat-value { color: var(--error); }
        .stat-label { font-size: 13px; color: var(--text-muted); font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }
        .stat-warning { font-size: 13px; color: var(--error); font-weight: 600; margin-top: 8px; }
        .btn { display: inline-flex; align-items: center; gap: 8px; padding: 12px 24px; font-size: 15px; font-weight: 600; border: none; border-radius: 10px; cursor: pointer; text-decoration: none; transition: all 0.3s; font-family: 'Manrope', sans-serif; }
        .btn-primary { background: var(--primary); color: white; box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2); }
        .btn-primary:hover { background: var(--primary-light); transform: translateY(-2px); }
        .btn-secondary { background: rgba(107, 114, 128, 0.1); color: var(--text-muted); }
        .btn-secondary:hover { background: rgba(107, 114, 128, 0.2); }
        .actions { display: flex; gap: 12px; }
        @media (max-width: 768px) { .main-content { margin-left: 0; padding: 20px; } .page-header { flex-direction: column; align-items: flex-start; gap: 16px; } }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <%
                Map<String, Object> itemDetails = (Map<String, Object>) request.getAttribute("itemDetails");
                Item item = (Item) itemDetails.get("item");
                Category category = (Category) itemDetails.get("category");
                int currentStock = (int) itemDetails.get("currentStock");
                int reorderLevel = (int) itemDetails.get("reorderLevel");
                boolean isBelowReorder = (boolean) itemDetails.get("isBelowReorderLevel");
                DecimalFormat df = new DecimalFormat("#,##0.00");
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
            %>
            
            <div class="breadcrumb">
                <a href="${pageContext.request.contextPath}/dashboard">Home</a>
                <span>›</span>
                <a href="${pageContext.request.contextPath}/items">Items</a>
                <span>›</span>
                <span><%= item.getItemName() %></span>
            </div>

            <div class="page-header">
                <div class="page-title">
                    <h1><%= item.getItemName() %></h1>
                    <p><%= item.getDescription() != null ? item.getDescription() : "No description available" %></p>
                </div>
                <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" class="btn btn-primary">
                    <span>✎</span>
                    <span>Edit Item</span>
                </a>
            </div>

            <div class="card">
                <h2 class="card-title">Item Information</h2>
                <div class="info-grid">
                    <div class="info-item">
                        <div class="info-label">Item ID</div>
                        <div class="info-value">#<%= item.getItemID() %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Category</div>
                        <div class="info-value"><%= category != null ? category.getCategoryName() : "N/A" %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Barcode</div>
                        <div class="info-value"><%= item.getBarcode() != null && !item.getBarcode().isEmpty() ? item.getBarcode() : "-" %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Unit Price</div>
                        <div class="info-value">$<%= df.format(item.getUnitPrice()) %> / <%= item.getUnit() %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Unit of Measure</div>
                        <div class="info-value"><%= item.getUnit() %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Status</div>
                        <div class="info-value">
                            <% if (item.isActive()) { %>
                                <span class="badge badge-active">Active</span>
                            <% } %>
                        </div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Created Date</div>
                        <div class="info-value"><%= item.getCreatedDate() != null ? dateFormat.format(item.getCreatedDate()) : "-" %></div>
                    </div>
                </div>
            </div>

            <div class="card">
                <h2 class="card-title">Stock Information</h2>
                <div class="stats-grid">
                    <div class="stat-card <%= currentStock == 0 ? "danger" : (isBelowReorder ? "alert" : "") %>">
                        <div class="stat-value"><%= currentStock %></div>
                        <div class="stat-label">Current Stock (<%= item.getUnit() %>)</div>
                        <% if (currentStock == 0) { %>
                            <div class="stat-warning">⚠️ OUT OF STOCK</div>
                        <% } else if (isBelowReorder) { %>
                            <div class="stat-warning">⚠️ BELOW REORDER LEVEL</div>
                        <% } %>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-value"><%= reorderLevel %></div>
                        <div class="stat-label">Reorder Level</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-value">$<%= df.format(currentStock * item.getUnitPrice()) %></div>
                        <div class="stat-label">Stock Value</div>
                    </div>
                    
                    <div class="stat-card">
                        <div class="stat-value">
                            <% if (currentStock == 0) { %>
                                0%
                            <% } else if (reorderLevel == 0) { %>
                                100%
                            <% } else { %>
                                <%= (int)((currentStock / (double)reorderLevel) * 100) %>%
                            <% } %>
                        </div>
                        <div class="stat-label">Stock Level</div>
                    </div>
                </div>
            </div>

            <% if (item.getDescription() != null && !item.getDescription().isEmpty()) { %>
            <div class="card">
                <h2 class="card-title">Description</h2>
                <p style="line-height: 1.8; color: var(--text);"><%= item.getDescription() %></p>
            </div>
            <% } %>

            <div class="actions">
                <a href="${pageContext.request.contextPath}/items" class="btn btn-secondary">
                    <span>←</span>
                    <span>Back to Items</span>
                </a>
                <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" class="btn btn-primary">
                    <span>✎</span>
                    <span>Edit Item</span>
                </a>
            </div>
        </main>
    </div>
</body>
</html>
