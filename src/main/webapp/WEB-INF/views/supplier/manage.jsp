<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Supplier, java.util.List, java.text.SimpleDateFormat, java.text.NumberFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier Management - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Supplier Specific Styles */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 32px;
        }
        
        .filter-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .filter-form {
            display: flex;
            gap: 16px;
            align-items: center;
            flex-wrap: wrap;
        }
        
        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        
        .filter-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .filter-select, .filter-input {
            padding: 10px 14px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: white;
            min-width: 180px;
        }
        
        .filter-select:focus, .filter-input:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.08);
        }
        
        .rating-display {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .rating-star {
            color: var(--warning);
            font-size: 14px;
        }
        
        .rating-value {
            font-weight: 600;
            color: var(--text);
        }
        
        .lead-time {
            display: inline-block;
            padding: 4px 10px;
            background: rgba(44, 95, 93, 0.1);
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            color: var(--primary);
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
            width: 300px;
            transition: all 0.3s ease;
        }
        
        .search-box:focus {
            border-color: var(--primary);
            outline: none;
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
        
        .status-badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .status-active {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-inactive {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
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
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }
        
        .quick-actions {
            display: flex;
            gap: 12px;
            margin-left: auto;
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
                    <h1>Supplier Management</h1>
                    <p>Manage supplier information, performance metrics, and relationships</p>
                </div>
                <div class="quick-actions">
                    <a href="${pageContext.request.contextPath}/suppliers/analytics" class="btn btn-secondary">
                        Analytics
                    </a>
                    <a href="${pageContext.request.contextPath}/suppliers/manage?view=form" class="btn btn-primary">
                        Add New Supplier
                    </a>
                </div>
            </div>
            
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    <% if ("created".equals(request.getParameter("success"))) { %>
                        Supplier created successfully
                    <% } else if ("updated".equals(request.getParameter("success"))) { %>
                        Supplier updated successfully
                    <% } else if ("deactivated".equals(request.getParameter("success"))) { %>
                        Supplier deactivated successfully
                    <% } else if ("reactivated".equals(request.getParameter("success"))) { %>
                        Supplier reactivated successfully
                    <% } %>
                </div>
            <% } %>
            
            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-error">
                    <%= request.getParameter("error") %>
                </div>
            <% } %>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error">
                    <%= request.getAttribute("error") %>
                </div>
            <% } %>
            
<div class="filter-container">
    <form method="get" action="${pageContext.request.contextPath}/suppliers" class="filter-form">

        <div class="filter-group">
            <label class="filter-label">Search</label>
            <input type="text"
                   name="filter"
                   class="filter-input"
                   placeholder="Supplier name..."
                   value="${param.filter}" />
        </div>

        <div class="filter-group">
            <label class="filter-label">Minimum Rating</label>
            <select name="rating" class="filter-select">
                <option value="">Any Rating</option>
                <option value="4.5" ${param.rating == '4.5' ? 'selected' : ''}>4.5+ Stars</option>
                <option value="4.0" ${param.rating == '4.0' ? 'selected' : ''}>4.0+ Stars</option>
                <option value="3.5" ${param.rating == '3.5' ? 'selected' : ''}>3.5+ Stars</option>
                <option value="3.0" ${param.rating == '3.0' ? 'selected' : ''}>3.0+ Stars</option>
                <option value="2.5" ${param.rating == '2.5' ? 'selected' : ''}>2.5+ Stars</option>
            </select>
        </div>

        <div class="filter-group">
            <label class="filter-label">Status</label>
            <select name="status" class="filter-select">
                <option value="">All Status</option>
                <option value="active" ${param.status == 'active' ? 'selected' : ''}>Active Only</option>
                <option value="inactive" ${param.status == 'inactive' ? 'selected' : ''}>Inactive Only</option>
            </select>
        </div>

        <button type="submit" class="btn btn-primary">Apply Filters</button>
        <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-secondary">Clear</a>
    </form>
</div>

            
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title">Suppliers</h2>
                    <input type="text" class="search-box" placeholder="Search suppliers..." id="searchInput">
                </div>
                
                <%
                    List<Supplier> suppliers = (List<Supplier>) request.getAttribute("suppliers");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                    NumberFormat ratingFormat = NumberFormat.getInstance();
                    ratingFormat.setMaximumFractionDigits(1);
                %>
                
                <% if (suppliers != null && !suppliers.isEmpty()) { %>
                    <table id="supplierTable">
                        <thead>
                            <tr>
                                <th>Supplier ID</th>
                                <th>Name</th>
                                <th>Contact</th>
                                <th>Rating</th>
                                <th>Lead Time</th>
                                <th>Status</th>
                                <th>Created</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Supplier supplier : suppliers) { 
                                String ratingStars = "";
                                for (int i = 1; i <= 5; i++) {
                                    if (i <= Math.floor(supplier.getRating())) {
                                        ratingStars += "★";
                                    } else if (i == Math.ceil(supplier.getRating()) && supplier.getRating() % 1 >= 0.5) {
                                        ratingStars += "½";
                                    } else {
                                        ratingStars += "☆";
                                    }
                                }
                            %>
                                <tr>
                                    <td><strong>#<%= supplier.getSupplierID() %></strong></td>
                                    <td>
                                        <div style="font-weight: 600;"><%= supplier.getSupplierName() %></div>
                                        <% if (supplier.getContactPerson() != null && !supplier.getContactPerson().isEmpty()) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                <%= supplier.getContactPerson() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if (supplier.getPhone() != null && !supplier.getPhone().isEmpty()) { %>
                                            <div><%= supplier.getPhone() %></div>
                                        <% } %>
                                        <% if (supplier.getEmail() != null && !supplier.getEmail().isEmpty()) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                <%= supplier.getEmail() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <div class="rating-display">
                                            <div class="rating-star"><%= ratingStars %></div>
                                            <div class="rating-value"><%= ratingFormat.format(supplier.getRating()) %></div>
                                        </div>
                                    </td>
                                    <td>
                                        <% if (supplier.getLeadTimeDays() > 0) { %>
                                            <span class="lead-time"><%= supplier.getLeadTimeDays() %> days</span>
                                        <% } else { %>
                                            <span style="color: var(--text-muted);">Not specified</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if (supplier.isActive()) { %>
                                            <span class="status-badge status-active">Active</span>
                                        <% } else { %>
                                            <span class="status-badge status-inactive">Inactive</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= dateFormat.format(supplier.getCreatedDate()) %>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/suppliers/view?id=<%= supplier.getSupplierID() %>" 
                                               class="btn-small btn-view">View</a>
                                            <a href="${pageContext.request.contextPath}/suppliers/manage?view=form&formAction=edit&id=<%= supplier.getSupplierID() %>" 
                                               class="btn-small btn-edit">Edit</a>
                                            <% if (supplier.isActive()) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/suppliers/delete" 
                                                      style="display: inline;" onsubmit="return confirmDeactivation()">
                                                    <input type="hidden" name="id" value="<%= supplier.getSupplierID() %>">
                                                    <button type="submit" class="btn-small btn-deactivate">
                                                        Deactivate
                                                    </button>
                                                </form>
                                            <% } else { %>
                                                <form method="post" action="${pageContext.request.contextPath}/suppliers/reactivate" 
                                                      style="display: inline;">
                                                    <input type="hidden" name="id" value="<%= supplier.getSupplierID() %>">
                                                    <button type="submit" class="btn-small btn-activate">
                                                        Activate
                                                    </button>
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
                        <h3>No Suppliers Found</h3>
                        <p>No suppliers match your search criteria. Try adjusting your filters or add a new supplier.</p>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        function confirmDeactivation() {
            return confirm('Are you sure you want to deactivate this supplier? This action cannot be undone and the supplier will not be available for new purchase orders.');
        }
        
        document.getElementById('searchInput').addEventListener('keyup', function() {
            const searchTerm = this.value.toLowerCase();
            const tableRows = document.querySelectorAll('#supplierTable tbody tr');
            
            tableRows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(searchTerm) ? '' : 'none';
            });
        });
    </script>
</body>
</html>