<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Customer, java.util.List, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Management - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Customer Specific Styles */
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
        
        .stats-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .stat-info h3 {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 4px;
        }
        
        .stat-value {
            font-size: 24px;
            font-weight: 700;
            color: var(--text);
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-change {
            font-size: 12px;
            font-weight: 600;
            padding: 4px 8px;
            border-radius: 6px;
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .badge-type {
            background: rgba(212, 165, 116, 0.15);
            color: var(--secondary);
            padding: 4px 10px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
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
        
        .credit-info {
            font-family: 'DM Sans', monospace;
            font-weight: 600;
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
                    <h1>Customer Management</h1>
                    <p>Manage customer accounts, credit limits, and transactions</p>
                </div>
                <div class="quick-actions">
                    <a href="${pageContext.request.contextPath}/customers/analytics" class="btn btn-secondary">
                        Analytics
                    </a>
                    <a href="${pageContext.request.contextPath}/customers/manage?view=form" class="btn btn-primary">
                        Add New Customer
                    </a>
                </div>
            </div>
            
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    <% if ("created".equals(request.getParameter("success"))) { %>
                        Customer created successfully
                    <% } else if ("updated".equals(request.getParameter("success"))) { %>
                        Customer updated successfully
                    <% } else if ("deactivated".equals(request.getParameter("success"))) { %>
                        Customer deactivated successfully
                    <% } else if ("reactivated".equals(request.getParameter("success"))) { %>
                        Customer reactivated successfully
                    <% } %>
                </div>
            <% } %>
            
            <% if (request.getParameter("error") != null) { %>
                <div class="alert alert-error">
                    <%= request.getParameter("error") %>
                </div>
            <% } %>
            
            <div class="filter-container">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form">
                    <div class="filter-group">
                        <label class="filter-label">Search</label>
                        <input type="text" name="filter" class="filter-input" 
                               placeholder="Customer name..." value="${param.filter}">
                    </div>
                    
<div class="filter-group">
    <label class="filter-label">Customer Type</label>
    <select name="type" class="filter-select">
        <option value="" ${empty param.type ? 'selected' : ''}>All Types</option>
        <option value="Individual" ${param.type == 'Individual' ? 'selected' : ''}>Individual</option>
        <option value="Hospital" ${param.type == 'Hospital' ? 'selected' : ''}>Hospital</option>
        <option value="Clinic" ${param.type == 'Clinic' ? 'selected' : ''}>Clinic</option>
        <option value="Pharmacy" ${param.type == 'Pharmacy' ? 'selected' : ''}>Pharmacy</option>
        <option value="Wholesale" ${param.type == 'Wholesale' ? 'selected' : ''}>Wholesale</option>
        <option value="Corporate" ${param.type == 'Corporate' ? 'selected' : ''}>Corporate</option>
        <option value="Government" ${param.type == 'Government' ? 'selected' : ''}>Government</option>
        <option value="NGO" ${param.type == 'NGO' ? 'selected' : ''}>NGO</option>
    </select>
</div>

<div class="filter-group">
    <label class="filter-label">Status</label>
    <select name="status" class="filter-select">
        <option value="" ${empty param.status ? 'selected' : ''}>All Status</option>
        <option value="active" ${param.status == 'active' ? 'selected' : ''}>Active Only</option>
        <option value="inactive" ${param.status == 'inactive' ? 'selected' : ''}>Inactive Only</option>
    </select>
</div>

                    <button type="submit" class="btn btn-primary">Apply Filters</button>
                    <a href="${pageContext.request.contextPath}/customers" class="btn btn-secondary">Clear</a>
                </form>
            </div>
            
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title">Customers</h2>
                    <input type="text" class="search-box" placeholder="Search customers..." id="searchInput">
                </div>
                
                <%
                    List<Customer> customers = (List<Customer>) request.getAttribute("customers");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                %>
                
                <% if (customers != null && !customers.isEmpty()) { %>
                    <table id="customerTable">
                        <thead>
                            <tr>
                                <th>Customer ID</th>
                                <th>Name</th>
                                <th>Type</th>
                                <th>Contact</th>
                                <th>Credit Limit</th>
                                <th>Status</th>
                                <th>Created</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Customer customer : customers) { %>
                                <tr>
                                    <td><strong>#<%= customer.getCustomerID() %></strong></td>
                                    <td>
                                        <div style="font-weight: 600;"><%= customer.getCustomerName() %></div>
                                        <% if (customer.getContactPerson() != null && !customer.getContactPerson().isEmpty()) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                <%= customer.getContactPerson() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td><span class="badge-type"><%= customer.getCustomerType() %></span></td>
                                    <td>
                                        <div><%= customer.getPhone() %></div>
                                        <% if (customer.getEmail() != null && !customer.getEmail().isEmpty()) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                <%= customer.getEmail() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td class="credit-info">
                                        $<%= String.format("%,.2f", customer.getCreditLimit()) %>
                                    </td>
                                    <td>
                                        <% if (customer.isActive()) { %>
                                            <span class="status-badge status-active">Active</span>
                                        <% } else { %>
                                            <span class="status-badge status-inactive">Inactive</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= dateFormat.format(customer.getCreatedDate()) %>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/customers/view?id=<%= customer.getCustomerID() %>" 
                                               class="btn-small btn-view">View</a>
                                            <a href="${pageContext.request.contextPath}/customers/manage?view=form&formAction=edit&id=<%= customer.getCustomerID() %>" 
                                               class="btn-small btn-edit">Edit</a>
                                            <% if (customer.isActive()) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/customers/delete" 
                                                      style="display: inline;" onsubmit="return confirmDeactivation()">
                                                    <input type="hidden" name="id" value="<%= customer.getCustomerID() %>">
                                                    <input type="hidden" name="reason" value="Administrative deactivation">
                                                    <button type="submit" class="btn-small btn-deactivate">
                                                        Deactivate
                                                    </button>
                                                </form>
                                            <% } else { %>
                                                <form method="post" action="${pageContext.request.contextPath}/customers/reactivate" 
                                                      style="display: inline;">
                                                    <input type="hidden" name="id" value="<%= customer.getCustomerID() %>">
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
                        <h3>No Customers Found</h3>
                        <p>No customers match your search criteria. Try adjusting your filters or add a new customer.</p>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        function confirmDeactivation() {
            return confirm('Are you sure you want to deactivate this customer? This action cannot be undone and the customer will not be able to place new orders.');
        }
        
        document.getElementById('searchInput').addEventListener('keyup', function() {
            const searchTerm = this.value.toLowerCase();
            const tableRows = document.querySelectorAll('#customerTable tbody tr');
            
            tableRows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(searchTerm) ? '' : 'none';
            });
        });
    </script>
</body>
</html>