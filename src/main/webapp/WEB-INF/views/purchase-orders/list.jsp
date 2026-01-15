<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.PurchaseOrder, Utils.*, model.Supplier, java.util.List, java.util.Map, java.util.HashMap, java.text.SimpleDateFormat, java.text.NumberFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Purchase Orders - StockFlow</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .purchase-orders-container {
            max-width: 1400px;
            margin: 0 auto;
        }
        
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
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            align-items: end;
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
            width: 100%;
        }
        
        .filter-button-group {
            display: flex;
            gap: 12px;
            align-items: center;
        }
        
        .quick-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 16px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 16px rgba(44, 95, 93, 0.1);
        }
        
        .stat-card.pending { border-left: 4px solid var(--warning); }
        .stat-card.approved { border-left: 4px solid var(--primary); }
        .stat-card.received { border-left: 4px solid var(--success); }
        .stat-card.cancelled { border-left: 4px solid var(--error); }
        
        .stat-value {
            font-size: 24px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 4px;
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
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
        
        .order-status {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-approved {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .status-received {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .order-amount {
            font-family: 'DM Sans', monospace;
            font-weight: 600;
        }
        
        .supplier-info {
            font-size: 13px;
            color: var(--text-muted);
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
        
        .btn-approve {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .btn-approve:hover {
            background: var(--success);
            color: white;
        }
        
        .btn-receive {
            background: rgba(212, 165, 116, 0.1);
            color: var(--secondary);
        }
        
        .btn-receive:hover {
            background: var(--secondary);
            color: white;
        }
        
        .btn-cancel {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .btn-cancel:hover {
            background: var(--error);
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
        
        .status-filters {
            display: flex;
            gap: 8px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }
        
        .status-filter-btn {
            padding: 8px 16px;
            border: 2px solid var(--border);
            background: white;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .status-filter-btn.active {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
        }
        
        .status-filter-btn:hover:not(.active) {
            border-color: var(--primary);
            color: var(--primary);
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="purchase-orders-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Purchase Orders</h1>
                        <p>Manage supplier orders and inventory procurement</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/purchase-orders/create" class="btn btn-primary">
                        Create New Order
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        Purchase order <%= request.getParameter("success") %> successfully
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        <%= request.getParameter("error") %>
                    </div>
                <% } %>
                
                <div class="filter-container">
                    <form method="get" action="${pageContext.request.contextPath}/purchase-orders" class="filter-form">
                        <div class="filter-group">
                            <label class="filter-label">Status</label>
                            <select name="status" class="filter-select">
                                <option value="">All Status</option>
                                <option value="Pending" <%= "Pending".equals(request.getParameter("status")) ? "selected" : "" %>>Pending</option>
                                <option value="Approved" <%= "Approved".equals(request.getParameter("status")) ? "selected" : "" %>>Approved</option>
                                <option value="Received" <%= "Received".equals(request.getParameter("status")) ? "selected" : "" %>>Received</option>
                                <option value="Cancelled" <%= "Cancelled".equals(request.getParameter("status")) ? "selected" : "" %>>Cancelled</option>
                            </select>
                        </div>
                        
                        <div class="filter-group">
                            <label class="filter-label">Supplier</label>
                            <select name="supplier" class="filter-select">
                                <option value="">All Suppliers</option>
                                <%
                                    List<Supplier> suppliers = (List<Supplier>) request.getAttribute("suppliers");
                                    String selectedSupplier = request.getParameter("supplier");
                                    if (suppliers != null) {
                                        for (Supplier supplier : suppliers) {
                                %>
                                    <option value="<%= supplier.getSupplierID() %>" 
                                        <%= String.valueOf(supplier.getSupplierID()).equals(selectedSupplier) ? "selected" : "" %>>
                                        <%= supplier.getSupplierName() %>
                                    </option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                        </div>
                        
                        <div class="filter-group">
                            <label class="filter-label">Start Date</label>
                            <input type="date" name="startDate" class="filter-input" 
                                   value="<%= request.getParameter("startDate") %>">
                        </div>
                        
                        <div class="filter-group">
                            <label class="filter-label">End Date</label>
                            <input type="date" name="endDate" class="filter-input" 
                                   value="<%= request.getParameter("endDate") %>">
                        </div>
                        
                        <div class="filter-button-group">
                            <button type="submit" class="btn btn-primary">Apply Filters</button>
                            <a href="${pageContext.request.contextPath}/purchase-orders" class="btn btn-secondary">Clear</a>
                        </div>
                    </form>
                </div>
                
                <%
                    List<PurchaseOrder> purchaseOrders = (List<PurchaseOrder>) request.getAttribute("purchaseOrders");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                    SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    
                    // Count orders by status
                    int pendingCount = 0, approvedCount = 0, receivedCount = 0, cancelledCount = 0;
                    if (purchaseOrders != null) {
                        for (PurchaseOrder order : purchaseOrders) {
                            switch (order.getStatus()) {
                                case "Pending": pendingCount++; break;
                                case "Approved": approvedCount++; break;
                                case "Received": receivedCount++; break;
                                case "Cancelled": cancelledCount++; break;
                            }
                        }
                    }
                %>
                
                <div class="quick-stats">
                    <div class="stat-card pending" onclick="filterByStatus('Pending')">
                        <div class="stat-value"><%= pendingCount %></div>
                        <div class="stat-label">Pending</div>
                    </div>
                    
                    <div class="stat-card approved" onclick="filterByStatus('Approved')">
                        <div class="stat-value"><%= approvedCount %></div>
                        <div class="stat-label">Approved</div>
                    </div>
                    
                    <div class="stat-card received" onclick="filterByStatus('Received')">
                        <div class="stat-value"><%= receivedCount %></div>
                        <div class="stat-label">Received</div>
                    </div>
                    
                    <div class="stat-card cancelled" onclick="filterByStatus('Cancelled')">
                        <div class="stat-value"><%= cancelledCount %></div>
                        <div class="stat-label">Cancelled</div>
                    </div>
                </div>
                
                <div class="table-container">
                    <div class="table-header">
                        <h2 class="table-title">Purchase Orders</h2>
                        <input type="text" class="search-box" placeholder="Search orders..." id="searchInput">
                    </div>
                    
                    <% if (purchaseOrders != null && !purchaseOrders.isEmpty()) { %>
                        <table id="ordersTable">
                            <thead>
                                <tr>
                                    <th>Order ID</th>
                                    <th>Supplier</th>
                                    <th>Order Date</th>
                                    <th>Expected Delivery</th>
                                    <th>Amount</th>
                                    <th>Status</th>
                                    <th>Created By</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (PurchaseOrder order : purchaseOrders) { 
                                    String statusClass = "";
                                    switch (order.getStatus()) {
                                        case "Pending": statusClass = "status-pending"; break;
                                        case "Approved": statusClass = "status-approved"; break;
                                        case "Received": statusClass = "status-received"; break;
                                        case "Cancelled": statusClass = "status-cancelled"; break;
                                    }
                                %>
                                    <tr>
                                        <td>
                                            <strong>#<%= order.getOrderID() %></strong>
                                        </td>
                                        <td>
                                            <%
                                                try {
                                                    Supplier supplier = Supplier.findById(DatabaseConnection.getConnection(), order.getSupplierID());
                                                    if (supplier != null) {
                                            %>
                                                <div style="font-weight: 600;"><%= supplier.getSupplierName() %></div>
                                                <div class="supplier-info">
                                                    <%= supplier.getContactPerson() != null ? supplier.getContactPerson() : "" %>
                                                </div>
                                            <%
                                                    } else {
                                                        out.print("Supplier #" + order.getSupplierID());
                                                    }
                                                } catch (Exception e) {
                                                    out.print("Supplier #" + order.getSupplierID());
                                                }
                                            %>
                                        </td>
                                        <td><%= dateTimeFormat.format(order.getOrderDate()) %></td>
                                        <td>
                                            <%= order.getExpectedDeliveryDate() != null ? 
                                                dateFormat.format(order.getExpectedDeliveryDate()) : "Not set" %>
                                        </td>
                                        <td class="order-amount">
                                            <%= currencyFormat.format(order.getTotalAmount()) %>
                                        </td>
                                        <td>
                                            <span class="order-status <%= statusClass %>">
                                                <%= order.getStatus() %>
                                            </span>
                                        </td>
                                        <td><%= order.getCreatedBy() %></td>
                                        <td>
                                            <div class="action-buttons">
                                                <a href="${pageContext.request.contextPath}/purchase-orders/view?id=<%= order.getOrderID() %>" 
                                                   class="btn-small btn-view">View</a>
                                                
                                                <% if ("Pending".equals(order.getStatus())) { %>
                                                    <a href="${pageContext.request.contextPath}/purchase-orders/approve?id=<%= order.getOrderID() %>" 
                                                       class="btn-small btn-approve"
                                                       onclick="return confirm('Approve this purchase order?')">Approve</a>
                                                    <a href="${pageContext.request.contextPath}/purchase-orders/edit?id=<%= order.getOrderID() %>" 
                                                       class="btn-small btn-view">Edit</a>
                                                <% } else if ("Approved".equals(order.getStatus())) { %>
                                                    <a href="${pageContext.request.contextPath}/purchase-orders/receive?id=<%= order.getOrderID() %>" 
                                                       class="btn-small btn-receive">Receive</a>
                                                <% } %>
                                                
                                                <% if (!"Received".equals(order.getStatus()) && !"Cancelled".equals(order.getStatus())) { %>
                                                    <form method="post" action="${pageContext.request.contextPath}/purchase-orders/cancel" 
                                                          style="display: inline;">
                                                        <input type="hidden" name="id" value="<%= order.getOrderID() %>">
                                                        <input type="hidden" name="reason" value="Cancelled by user">
                                                        <button type="submit" class="btn-small btn-cancel"
                                                                onclick="return confirm('Cancel this purchase order?')">
                                                            Cancel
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
                            <h3>No Purchase Orders Found</h3>
                            <p>No purchase orders match your search criteria. Create your first purchase order to get started.</p>
                        </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        function filterByStatus(status) {
            window.location.href = '${pageContext.request.contextPath}/purchase-orders?status=' + status;
        }
        
        document.getElementById('searchInput').addEventListener('keyup', function() {
            const searchTerm = this.value.toLowerCase();
            const tableRows = document.querySelectorAll('#ordersTable tbody tr');
            
            tableRows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(searchTerm) ? '' : 'none';
            });
        });
    </script>
</body>
</html>