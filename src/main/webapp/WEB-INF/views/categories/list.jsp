<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Category, java.util.List, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Categories - Inventory Management</title>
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
        .card-header { padding: 24px 28px; border-bottom: 1px solid var(--border); display: flex; justify-content: space-between; align-items: center; background: rgba(44, 95, 93, 0.02); }
        .card-title { font-family: 'Literata', serif; font-size: 20px; font-weight: 600; }
        .search-box { padding: 10px 16px 10px 40px; border: 2px solid var(--border); border-radius: 10px; font-size: 14px; outline: none; width: 320px; background: var(--surface) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%236B7280' stroke-width='2'%3E%3Ccircle cx='11' cy='11' r='8'/%3E%3Cpath d='m21 21-4.35-4.35'/%3E%3C/svg%3E") no-repeat 12px center; transition: all 0.3s; }
        .search-box:focus { border-color: var(--primary); box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.08); }
        table { width: 100%; border-collapse: collapse; }
        thead th { padding: 16px 28px; text-align: left; font-size: 12px; font-weight: 700; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.8px; border-bottom: 1px solid var(--border); background: rgba(44, 95, 93, 0.03); }
        tbody td { padding: 20px 28px; border-bottom: 1px solid var(--border); font-size: 15px; }
        tbody tr { transition: background 0.2s; }
        tbody tr:hover { background: rgba(44, 95, 93, 0.02); }
        .badge { display: inline-block; padding: 6px 12px; border-radius: 8px; font-size: 12px; font-weight: 600; text-transform: uppercase; }
        .badge-active { background: rgba(5, 150, 105, 0.1); color: var(--success); }
        .badge-inactive { background: rgba(220, 38, 38, 0.1); color: var(--error); }
        .badge-count { background: rgba(212, 165, 116, 0.15); color: var(--secondary); }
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
        .action-buttons { display: flex; gap: 8px; }
        .empty-state { text-align: center; padding: 80px 20px; color: var(--text-muted); }
        .empty-state-icon { font-size: 64px; margin-bottom: 20px; opacity: 0.5; }
        .empty-state h3 { font-family: 'Literata', serif; font-size: 24px; margin-bottom: 12px; color: var(--text); }
        @media (max-width: 768px) {
            .main-content { margin-left: 0; padding: 20px; }
            .page-header { flex-direction: column; align-items: flex-start; gap: 16px; }
            .search-box { width: 100%; }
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
                <span>Categories</span>
            </div>

            <div class="page-header">
                <div class="page-title">
                    <h1>Product Categories</h1>
                    <p>Organize your inventory by product categories</p>
                </div>
                <a href="${pageContext.request.contextPath}/categories/add" class="btn btn-primary">
                    <span>➕</span>
                    <span>Add Category</span>
                </a>
            </div>

            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    <span>✓</span>
                    <% if ("created".equals(request.getParameter("success"))) { %>
                        Category created successfully!
                    <% } else if ("updated".equals(request.getParameter("success"))) { %>
                        Category updated successfully!
                    <% } else if ("deleted".equals(request.getParameter("success"))) { %>
                        Category deactivated successfully!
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
                    <h2 class="card-title">All Categories</h2>
                    <input type="text" class="search-box" placeholder="Search categories..." id="searchInput">
                </div>

                <%
                    List<Category> categories = (List<Category>) request.getAttribute("categories");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                %>

                <% if (categories != null && !categories.isEmpty()) { %>
                    <table id="categoriesTable">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Category Name</th>
                                <th>Description</th>
                                <th>Status</th>
                                <th>Created Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Category category : categories) { %>
                                <tr>
                                    <td><strong>#<%= category.getCategoryID() %></strong></td>
                                    <td><strong><%= category.getCategoryName() %></strong></td>
                                    <td><%= category.getDescription() != null ? category.getDescription() : "-" %></td>
                                    <td>
                                        <% if (category.isActive()) { %>
                                            <span class="badge badge-active">Active</span>
                                        <% } else { %>
                                            <span class="badge badge-inactive">Inactive</span>
                                        <% } %>
                                    </td>
                                    <td><%= category.getCreatedDate() != null ? dateFormat.format(category.getCreatedDate()) : "-" %></td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/categories/view?id=<%= category.getCategoryID() %>" class="btn btn-small btn-view">View</a>
                                            <a href="${pageContext.request.contextPath}/categories/edit?id=<%= category.getCategoryID() %>" class="btn btn-small btn-edit">Edit</a>
                                            <% if (category.isActive()) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/categories" style="display: inline;">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<%= category.getCategoryID() %>">
                                                    <button type="submit" class="btn btn-small btn-delete" onclick="return confirm('Deactivate this category?')">Delete</button>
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
                        <div class="empty-state-icon">📁</div>
                        <h3>No Categories Yet</h3>
                        <p>Start organizing your inventory by creating your first category.</p>
                        <a href="${pageContext.request.contextPath}/categories/add" class="btn btn-primary">
                            <span>➕</span>
                            <span>Create First Category</span>
                        </a>
                    </div>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        document.getElementById('searchInput').addEventListener('keyup', function() {
            const searchTerm = this.value.toLowerCase();
            const rows = document.querySelectorAll('#categoriesTable tbody tr');
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(searchTerm) ? '' : 'none';
            });
        });
    </script>
</body>
</html>
