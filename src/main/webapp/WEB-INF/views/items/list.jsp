<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Item, model.Category, java.util.List, java.util.Map, java.text.DecimalFormat, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Items - Inventory Management</title>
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
        .page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 32px; }
        .page-title h1 { font-family: 'Literata', serif; font-size: 36px; font-weight: 600; margin-bottom: 6px; }
        .page-title p { color: var(--text-muted); font-size: 15px; }
        .alert { padding: 16px 20px; border-radius: 12px; margin-bottom: 24px; font-size: 14px; font-weight: 500; display: flex; align-items: center; gap: 10px; }
        .alert-success { background: rgba(5, 150, 105, 0.1); color: var(--success); border: 1px solid rgba(5, 150, 105, 0.2); }
        .alert-error { background: rgba(220, 38, 38, 0.1); color: var(--error); border: 1px solid rgba(220, 38, 38, 0.2); }
        .card { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; overflow: hidden; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04); }
        .card-header { padding: 24px 28px; border-bottom: 1px solid var(--border); display: flex; justify-content: space-between; align-items: center; background: rgba(44, 95, 93, 0.02); flex-wrap: wrap; gap: 16px; }
        .card-title { font-family: 'Literata', serif; font-size: 20px; font-weight: 600; }
        .filters { display: flex; gap: 12px; align-items: center; flex-wrap: wrap; }
        .search-box { padding: 10px 16px 10px 40px; border: 2px solid var(--border); border-radius: 10px; font-size: 14px; outline: none; width: 280px; background: var(--surface) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%236B7280' stroke-width='2'%3E%3Ccircle cx='11' cy='11' r='8'/%3E%3Cpath d='m21 21-4.35-4.35'/%3E%3C/svg%3E") no-repeat 12px center; transition: all 0.3s; }
        .search-box:focus { border-color: var(--primary); box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.08); }
        .filter-select { padding: 10px 16px; border: 2px solid var(--border); border-radius: 10px; font-size: 14px; outline: none; background: var(--surface); transition: all 0.3s; }
        .filter-select:focus { border-color: var(--primary); box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.08); }
        table { width: 100%; border-collapse: collapse; }
        thead th { padding: 16px 28px; text-align: left; font-size: 12px; font-weight: 700; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.8px; border-bottom: 1px solid var(--border); background: rgba(44, 95, 93, 0.03); }
        tbody td { padding: 20px 28px; border-bottom: 1px solid var(--border); font-size: 15px; }
        tbody tr { transition: background 0.2s; }
        tbody tr:hover { background: rgba(44, 95, 93, 0.02); }
        .badge { display: inline-block; padding: 6px 12px; border-radius: 8px; font-size: 12px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.3px; }
        .stock-out { background: rgba(220, 38, 38, 0.1); color: #DC2626; }
        .stock-low { background: rgba(245, 158, 11, 0.1); color: #F59E0B; }
        .stock-adequate { background: rgba(234, 179, 8, 0.1); color: #EAB308; }
        .stock-sufficient { background: rgba(5, 150, 105, 0.1); color: #059669; }
        .action-buttons { display: flex; gap: 8px; }
        .btn { display: inline-flex; align-items: center; gap: 8px; padding: 12px 24px; font-size: 15px; font-weight: 600; border: none; border-radius: 10px; cursor: pointer; text-decoration: none; transition: all 0.3s; font-family: 'Manrope', sans-serif; }
        .btn-primary { background: var(--primary); color: white; box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2); }
        .btn-primary:hover { background: var(--primary-light); transform: translateY(-2px); }
        .btn-small { padding: 8px 14px; font-size: 13px; }
        .btn-view { background: rgba(44, 95, 93, 0.08); color: var(--primary); border: 1px solid rgba(44, 95, 93, 0.2); }
        .btn-view:hover { background: var(--primary); color: white; }
        .btn-edit { background: rgba(245, 158, 11, 0.08); color: var(--warning); border: 1px solid rgba(245, 158, 11, 0.2); }
        .btn-edit:hover { background: var(--warning); color: white; }
        .btn-delete { background: rgba(220, 38, 38, 0.08); color: var(--error); border: 1px solid rgba(220, 38, 38, 0.2); }
        .btn-delete:hover { background: var(--error); color: white; }
        .empty-state { text-align: center; padding: 80px 20px; color: var(--text-muted); }
        .empty-state-icon { font-size: 64px; margin-bottom: 20px; opacity: 0.5; }
        .empty-state h3 { font-family: 'Literata', serif; font-size: 24px; margin-bottom: 12px; color: var(--text); }
        @media (max-width: 768px) {
            .main-content { margin-left: 0; padding: 20px; }
            .page-header { flex-direction: column; align-items: flex-start; gap: 16px; }
            .filters { width: 100%; }
            .search-box, .filter-select { width: 100%; }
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
                <span>Inventory</span>
                <span>›</span>
                <span>Items</span>
            </div>

            <div class="page-header">
                <div class="page-title">
                    <h1>Inventory Items</h1>
                    <p>Manage your product catalog with stock tracking</p>
                </div>
                <a href="${pageContext.request.contextPath}/items/add" class="btn btn-primary">
                    <span>➕</span>
                    <span>Add New Item</span>
                </a>
            </div>

            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    <span>✓</span>
                    <% String success = request.getParameter("success");
                       if ("created".equals(success)) { %>
                        Item created successfully!
                    <% } else if ("updated".equals(success)) { %>
                        Item updated successfully!
                    <% } else if ("deleted".equals(success)) { %>
                        Item deactivated successfully!
                    <% } else if ("pricesUpdated".equals(success)) { %>
                        Prices updated for <%= request.getParameter("count") %> items!
                    <% } %>
                </div>
            <% } %>

            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-error">
                    <span>⚠</span>
                    <%= request.getParameter("error") %>
                </div>
            <% } %>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">All Items</h2>
                    <div class="filters">
                        <input type="text" class="search-box" placeholder="Search items..." id="searchInput">
                        <select class="filter-select" id="categoryFilter">
                            <option value="">All Categories</option>
                            <%
                                List<Category> categories = (List<Category>) request.getAttribute("categories");
                                if (categories != null) {
                                    for (Category cat : categories) {
                            %>
                                <option value="<%= cat.getCategoryID() %>"><%= cat.getCategoryName() %></option>
                            <%
                                    }
                                }
                            %>
                        </select>
                        <select class="filter-select" id="stockFilter">
                            <option value="">All Stock Levels</option>
                            <option value="OUT_OF_STOCK">Out of Stock</option>
                            <option value="LOW_STOCK">Low Stock</option>
                            <option value="ADEQUATE">Adequate</option>
                            <option value="SUFFICIENT">Sufficient</option>
                        </select>
                    </div>
                </div>

                <%
                    List<Map<String, Object>> items = (List<Map<String, Object>>) request.getAttribute("items");
                    DecimalFormat df = new DecimalFormat("#,##0.00");
                %>

                <% if (items != null && !items.isEmpty()) { %>
                    <table id="itemsTable">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Item Name</th>
                                <th>Category</th>
                                <th>Barcode</th>
                                <th>Price</th>
                                <th>Current Stock</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> itemData : items) {
                                Item item = (Item) itemData.get("item");
                                int currentStock = (int) itemData.get("currentStock");
                                String stockStatus = (String) itemData.get("stockStatus");
                                
                                String statusClass = "";
                                switch(stockStatus) {
                                    case "OUT_OF_STOCK": statusClass = "stock-out"; break;
                                    case "LOW_STOCK": statusClass = "stock-low"; break;
                                    case "ADEQUATE": statusClass = "stock-adequate"; break;
                                    case "SUFFICIENT": statusClass = "stock-sufficient"; break;
                                }
                            %>
                                <tr data-category="<%= item.getCategoryID() %>" data-status="<%= stockStatus %>">
                                    <td><strong>#<%= item.getItemID() %></strong></td>
                                    <td><strong><%= item.getItemName() %></strong></td>
                                    <td>Category #<%= item.getCategoryID() %></td>
                                    <td><%= item.getBarcode() != null && !item.getBarcode().isEmpty() ? item.getBarcode() : "-" %></td>
                                    <td>$<%= df.format(item.getUnitPrice()) %> / <%= item.getUnit() %></td>
                                    <td>
                                        <%= currentStock %> <%= item.getUnit() %>
                                        <% if (currentStock <= item.getReorderLevel()) { %>
                                            <br><small style="color: var(--error);">⚠ Reorder at: <%= item.getReorderLevel() %></small>
                                        <% } %>
                                    </td>
                                    <td><span class="badge <%= statusClass %>"><%= stockStatus.replace("_", " ") %></span></td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/items/view?id=<%= item.getItemID() %>" class="btn btn-small btn-view">View</a>
                                            <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" class="btn btn-small btn-edit">Edit</a>
                                            <% if (item.isActive()) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/items" style="display: inline;">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<%= item.getItemID() %>">
                                                    <button type="submit" class="btn btn-small btn-delete" onclick="return confirm('Deactivate this item?')">Delete</button>
                                                </form>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="empty-state">
                        <div class="empty-state-icon">📦</div>
                        <h3>No Items Yet</h3>
                        <p>Start building your inventory by adding your first item.</p>
                        <a href="${pageContext.request.contextPath}/items/add" class="btn btn-primary">
                            <span>➕</span>
                            <span>Add First Item</span>
                        </a>
                    </div>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        const searchInput = document.getElementById('searchInput');
        const categoryFilter = document.getElementById('categoryFilter');
        const stockFilter = document.getElementById('stockFilter');
        
        function filterTable() {
            const searchTerm = searchInput.value.toLowerCase();
            const selectedCategory = categoryFilter.value;
            const selectedStatus = stockFilter.value;
            const rows = document.querySelectorAll('#itemsTable tbody tr');
            
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                const category = row.dataset.category;
                const status = row.dataset.status;
                
                const matchesSearch = text.includes(searchTerm);
                const matchesCategory = !selectedCategory || category === selectedCategory;
                const matchesStatus = !selectedStatus || status === selectedStatus;
                
                row.style.display = (matchesSearch && matchesCategory && matchesStatus) ? '' : 'none';
            });
        }
        
        searchInput.addEventListener('keyup', filterTable);
        categoryFilter.addEventListener('change', filterTable);
        stockFilter.addEventListener('change', filterTable);
    </script>
</body>
</html>
