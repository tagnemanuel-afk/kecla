<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Category, model.Item, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Category - Inventory Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root { --primary: #2C5F5D; --primary-light: #3A7B78; --secondary: #D4A574; --accent: #E8956F; --bg: #F8F6F3; --surface: #FFFFFF; --text: #1A1A1A; --text-muted: #6B7280; --border: #E5E7EB; --success: #059669; }
        body { font-family: 'Manrope', sans-serif; background: var(--bg); color: var(--text); line-height: 1.6; }
        .layout { display: flex; min-height: 100vh; }
        .main-content { flex: 1; margin-left: 280px; padding: 32px 40px; }
        .breadcrumb { display: flex; gap: 8px; align-items: center; font-size: 14px; color: var(--text-muted); margin-bottom: 16px; }
        .breadcrumb a { color: var(--primary); text-decoration: none; }
        .page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 32px; }
        .page-title h1 { font-family: 'Literata', serif; font-size: 36px; font-weight: 600; margin-bottom: 6px; }
        .page-title p { color: var(--text-muted); font-size: 15px; }
        .card { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 32px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04); margin-bottom: 24px; }
        .card-title { font-family: 'Literata', serif; font-size: 20px; font-weight: 600; margin-bottom: 20px; padding-bottom: 16px; border-bottom: 1px solid var(--border); }
        .info-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; }
        .info-item { }
        .info-label { font-size: 13px; font-weight: 600; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 6px; }
        .info-value { font-size: 16px; font-weight: 500; color: var(--text); }
        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 20px; margin-top: 20px; }
        .stat-card { background: rgba(44, 95, 93, 0.03); border: 1px solid var(--border); border-radius: 12px; padding: 20px; text-align: center; }
        .stat-value { font-size: 32px; font-weight: 700; color: var(--primary); font-family: 'Literata', serif; margin-bottom: 8px; }
        .stat-label { font-size: 13px; color: var(--text-muted); font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }
        .btn { display: inline-flex; align-items: center; gap: 8px; padding: 12px 24px; font-size: 15px; font-weight: 600; border: none; border-radius: 10px; cursor: pointer; text-decoration: none; transition: all 0.3s; font-family: 'Manrope', sans-serif; }
        .btn-primary { background: var(--primary); color: white; box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2); }
        .btn-primary:hover { background: var(--primary-light); transform: translateY(-2px); }
        .btn-secondary { background: rgba(107, 114, 128, 0.1); color: var(--text-muted); }
        .btn-secondary:hover { background: rgba(107, 114, 128, 0.2); }
        .badge { display: inline-block; padding: 6px 12px; border-radius: 8px; font-size: 12px; font-weight: 600; text-transform: uppercase; }
        .badge-active { background: rgba(5, 150, 105, 0.1); color: var(--success); }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        thead th { padding: 12px; text-align: left; font-size: 12px; font-weight: 700; color: var(--text-muted); text-transform: uppercase; border-bottom: 1px solid var(--border); background: rgba(44, 95, 93, 0.03); }
        tbody td { padding: 16px 12px; border-bottom: 1px solid var(--border); font-size: 14px; }
        tbody tr:hover { background: rgba(44, 95, 93, 0.02); }
        @media (max-width: 768px) { .main-content { margin-left: 0; padding: 20px; } .page-header { flex-direction: column; align-items: flex-start; gap: 16px; } }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <%
                Map<String, Object> categoryDetails = (Map<String, Object>) request.getAttribute("categoryDetails");
                Map<String, Object> statistics = (Map<String, Object>) request.getAttribute("statistics");
                List<Item> items = (List<Item>) request.getAttribute("items");
                Category category = (Category) categoryDetails.get("category");
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                DecimalFormat df = new DecimalFormat("#,##0.00");
            %>
            
            <div class="breadcrumb">
                <a href="${pageContext.request.contextPath}/dashboard">Home</a>
                <span>›</span>
                <a href="${pageContext.request.contextPath}/categories">Categories</a>
                <span>›</span>
                <span><%= category.getCategoryName() %></span>
            </div>

            <div class="page-header">
                <div class="page-title">
                    <h1><%= category.getCategoryName() %></h1>
                    <p><%= category.getDescription() != null ? category.getDescription() : "No description" %></p>
                </div>
                <a href="${pageContext.request.contextPath}/categories/edit?id=<%= category.getCategoryID() %>" class="btn btn-primary">
                    <span>✎</span>
                    <span>Edit Category</span>
                </a>
            </div>

            <div class="card">
                <h2 class="card-title">Category Information</h2>
                <div class="info-grid">
                    <div class="info-item">
                        <div class="info-label">Category ID</div>
                        <div class="info-value">#<%= category.getCategoryID() %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Status</div>
                        <div class="info-value">
                            <% if (category.isActive()) { %>
                                <span class="badge badge-active">Active</span>
                            <% } %>
                        </div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Created Date</div>
                        <div class="info-value"><%= category.getCreatedDate() != null ? dateFormat.format(category.getCreatedDate()) : "-" %></div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Total Items</div>
                        <div class="info-value"><%= categoryDetails.get("itemCount") %> items</div>
                    </div>
                </div>
            </div>

            <% if (statistics != null && (boolean) statistics.get("success")) { %>
            <div class="card">
                <h2 class="card-title">Category Statistics</h2>
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value"><%= statistics.get("itemCount") %></div>
                        <div class="stat-label">Total Items</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">$<%= df.format(statistics.get("averagePrice")) %></div>
                        <div class="stat-label">Avg Price</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= statistics.get("totalStock") %></div>
                        <div class="stat-label">Total Stock</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">$<%= df.format((Double) statistics.get("totalStock") * (Double) statistics.get("averagePrice")) %></div>
                        <div class="stat-label">Stock Value</div>
                    </div>
                </div>
            </div>
            <% } %>

            <div class="card">
                <h2 class="card-title">Items in This Category (<%= items != null ? items.size() : 0 %>)</h2>
                <% if (items != null && !items.isEmpty()) { %>
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Item Name</th>
                                <th>Unit Price</th>
                                <th>Unit</th>
                                <th>Reorder Level</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Item item : items) { %>
                                <tr>
                                    <td>#<%= item.getItemID() %></td>
                                    <td><strong><%= item.getItemName() %></strong></td>
                                    <td>$<%= df.format(item.getUnitPrice()) %></td>
                                    <td><%= item.getUnit() %></td>
                                    <td><%= item.getReorderLevel() %></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <p style="text-align: center; padding: 40px; color: var(--text-muted);">No items in this category yet.</p>
                <% } %>
            </div>

            <div style="display: flex; gap: 12px;">
                <a href="${pageContext.request.contextPath}/categories" class="btn btn-secondary">
                    <span>←</span>
                    <span>Back to Categories</span>
                </a>
            </div>
        </main>
    </div>
</body>
</html>
