<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Customer, model.SalesOrder, java.util.Map, java.util.List, java.text.SimpleDateFormat, java.text.NumberFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Details - StockFlow</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .details-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--primary);
            text-decoration: none;
            font-weight: 600;
        }
        
        .customer-header {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
        }
        
        .customer-info-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 32px;
        }
        
        .customer-basic h1 {
            font-size: 28px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .customer-type {
            display: inline-block;
            background: rgba(212, 165, 116, 0.15);
            color: var(--secondary);
            padding: 6px 14px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 16px;
        }
        
        .customer-contact {
            margin-top: 24px;
        }
        
        .contact-item {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 12px;
            color: var(--text-muted);
        }
        
        .contact-label {
            font-weight: 600;
            min-width: 120px;
            color: var(--text);
        }
        
        .customer-stats {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
        }
        
        .stat-item {
            margin-bottom: 20px;
        }
        
        .stat-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
            margin-bottom: 4px;
        }
        
        .stat-value {
            font-size: 20px;
            font-weight: 700;
            color: var(--text);
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-value.positive {
            color: var(--success);
        }
        
        .stat-value.negative {
            color: var(--error);
        }
        
        .tabs-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 24px;
        }
        
        .tabs-header {
            display: flex;
            border-bottom: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .tab-button {
            padding: 18px 32px;
            border: none;
            background: none;
            font-size: 15px;
            font-weight: 600;
            color: var(--text-muted);
            cursor: pointer;
            position: relative;
            transition: all 0.3s ease;
        }
        
        .tab-button:hover {
            color: var(--text);
        }
        
        .tab-button.active {
            color: var(--primary);
        }
        
        .tab-button.active:after {
            content: '';
            position: absolute;
            bottom: -1px;
            left: 0;
            right: 0;
            height: 3px;
            background: var(--primary);
        }
        
        .tab-content {
            padding: 32px;
        }
        
        .tab-pane {
            display: none;
        }
        
        .tab-pane.active {
            display: block;
        }
        
        .orders-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .orders-table th {
            padding: 16px;
            text-align: left;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .orders-table td {
            padding: 20px 16px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            color: var(--text);
        }
        
        .orders-table tr:last-child td {
            border-bottom: none;
        }
        
        .orders-table tr:hover {
            background: rgba(44, 95, 93, 0.02);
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
        
        .status-completed {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .credit-limit-form {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
            margin-top: 24px;
        }
        
        .form-row {
            display: flex;
            gap: 16px;
            align-items: flex-end;
        }
        
        .form-group {
            flex: 1;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="details-container">
                <div class="page-actions">
                    <a href="${pageContext.request.contextPath}/customers" class="back-link">
                        ← Back to Customers
                    </a>
                    <div>
                        <a href="${pageContext.request.contextPath}/customers/manage?view=form&formAction=edit&id=${param.id}" 
                           class="btn btn-primary">Edit Customer</a>
                    </div>
                </div>
                
                <%
                    Map<String, Object> customerData = (Map<String, Object>) request.getAttribute("customerData");
                    if (customerData == null || !(Boolean) customerData.get("success")) {
                        response.sendRedirect(request.getContextPath() + "/customers?error=Customer not found");
                        return;
                    }
                    
                    Customer customer = (Customer) customerData.get("customer");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                    SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    
                    int totalOrders = (Integer) customerData.get("totalOrders");
                    double totalPurchaseAmount = (Double) customerData.get("totalPurchaseAmount");
                    double outstandingBalance = (Double) customerData.get("outstandingBalance");
                    double availableCredit = (Double) customerData.get("availableCredit");
                    List<SalesOrder> recentOrders = (List<SalesOrder>) customerData.get("recentOrders");
                %>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success" style="margin-bottom: 24px;">
                        <% if ("credit_limit_updated".equals(request.getParameter("success"))) { %>
                            Credit limit updated successfully
                        <% } %>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error" style="margin-bottom: 24px;">
                        <%= request.getParameter("error") %>
                    </div>
                <% } %>
                
                <div class="customer-header">
                    <div class="customer-info-grid">
                        <div class="customer-basic">
                            <h1><%= customer.getCustomerName() %></h1>
                            <div class="customer-type"><%= customer.getCustomerType() %></div>
                            <% if (!customer.isActive()) { %>
                                <div style="display: inline-block; background: rgba(220, 38, 38, 0.1); color: var(--error); padding: 6px 14px; border-radius: 8px; font-size: 14px; font-weight: 600; margin-left: 8px;">
                                    Inactive
                                </div>
                            <% } %>
                            
                            <div class="customer-contact">
                                <% if (customer.getContactPerson() != null && !customer.getContactPerson().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Contact Person:</span>
                                        <span><%= customer.getContactPerson() %></span>
                                    </div>
                                <% } %>
                                
                                <div class="contact-item">
                                    <span class="contact-label">Phone:</span>
                                    <span><%= customer.getPhone() %></span>
                                </div>
                                
                                <% if (customer.getEmail() != null && !customer.getEmail().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Email:</span>
                                        <span><%= customer.getEmail() %></span>
                                    </div>
                                <% } %>
                                
                                <% if (customer.getAddress() != null && !customer.getAddress().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Address:</span>
                                        <span><%= customer.getAddress() %></span>
                                    </div>
                                <% } %>
                                
                                <% if (customer.getPaymentTerms() != null && !customer.getPaymentTerms().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Payment Terms:</span>
                                        <span><%= customer.getPaymentTerms() %></span>
                                    </div>
                                <% } %>
                                
                                <div class="contact-item">
                                    <span class="contact-label">Member Since:</span>
                                    <span><%= dateFormat.format(customer.getCreatedDate()) %></span>
                                </div>
                            </div>
                        </div>
                        
                        <div class="customer-stats">
                            <div class="stat-item">
                                <div class="stat-label">Credit Limit</div>
                                <div class="stat-value"><%= currencyFormat.format(customer.getCreditLimit()) %></div>
                            </div>
                            
                            <div class="stat-item">
                                <div class="stat-label">Outstanding Balance</div>
                                <div class="stat-value <%= outstandingBalance > 0 ? "negative" : "positive" %>">
                                    <%= currencyFormat.format(outstandingBalance) %>
                                </div>
                            </div>
                            
                            <div class="stat-item">
                                <div class="stat-label">Available Credit</div>
                                <div class="stat-value <%= availableCredit > 0 ? "positive" : "negative" %>">
                                    <%= currencyFormat.format(availableCredit) %>
                                </div>
                            </div>
                            
                            <div class="stat-item">
                                <div class="stat-label">Total Orders</div>
                                <div class="stat-value"><%= totalOrders %></div>
                            </div>
                            
                            <div class="stat-item">
                                <div class="stat-label">Lifetime Value</div>
                                <div class="stat-value"><%= currencyFormat.format(totalPurchaseAmount) %></div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="tabs-container">
                    <div class="tabs-header">
                        <button class="tab-button active" data-tab="overview">Overview</button>
                        <button class="tab-button" data-tab="orders">Recent Orders</button>
                        <button class="tab-button" data-tab="credit">Credit Management</button>
                        <button class="tab-button" data-tab="activity">Activity Log</button>
                    </div>
                    
                    <div class="tab-content">
                        <!-- Overview Tab -->
                        <div id="overview" class="tab-pane active">
                            <h3 style="margin-bottom: 24px; font-size: 18px; font-weight: 600;">Customer Summary</h3>
                            <p style="color: var(--text-muted); line-height: 1.6; margin-bottom: 32px;">
                                This <%= customer.getCustomerType().toLowerCase() %> account was created on 
                                <%= dateFormat.format(customer.getCreatedDate()) %>. 
                                <% if (totalOrders > 0) { %>
                                    They have placed <%= totalOrders %> order(s) with a total value of 
                                    <%= currencyFormat.format(totalPurchaseAmount) %>.
                                <% } else { %>
                                    They have not placed any orders yet.
                                <% } %>
                            </p>
                            
                            <% if (recentOrders != null && !recentOrders.isEmpty()) { %>
                                <h4 style="margin-bottom: 16px; font-size: 16px; font-weight: 600;">Recent Orders</h4>
                                <table class="orders-table">
                                    <thead>
                                        <tr>
                                            <th>Order ID</th>
                                            <th>Date</th>
                                            <th>Amount</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (SalesOrder order : recentOrders) { %>
                                            <tr>
                                                <td>#<%= order.getSalesOrderID() %></td>
                                                <td><%= dateFormat.format(order.getOrderDate()) %></td>
                                                <td><%= currencyFormat.format(order.getTotalAmount()) %></td>
                                                <td>
                                                    <% 
                                                        String statusClass = "status-pending";
                                                        if ("Completed".equals(order.getStatus())) statusClass = "status-completed";
                                                        else if ("Cancelled".equals(order.getStatus())) statusClass = "status-cancelled";
                                                    %>
                                                    <span class="order-status <%= statusClass %>"><%= order.getStatus() %></span>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            <% } %>
                        </div>
                        
                        <!-- Orders Tab -->
                        <div id="orders" class="tab-pane">
                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px;">
                                <h3 style="font-size: 18px; font-weight: 600;">Order History</h3>
                                <a href="${pageContext.request.contextPath}/sales?customer=<%= customer.getCustomerID() %>" 
                                   class="btn btn-secondary">View All Orders</a>
                            </div>
                            
                            <% if (recentOrders != null && !recentOrders.isEmpty()) { %>
                                <table class="orders-table">
                                    <thead>
                                        <tr>
                                            <th>Order ID</th>
                                            <th>Date</th>
                                            <th>Items</th>
                                            <th>Amount</th>
                                            <th>Status</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (SalesOrder order : recentOrders) { %>
                                            <tr>
                                                <td>#<%= order.getSalesOrderID() %></td>
                                                <td><%= dateTimeFormat.format(order.getOrderDate()) %></td>
                                                <td>Items count placeholder</td>
                                                <td><strong><%= currencyFormat.format(order.getTotalAmount()) %></strong></td>
                                                <td>
                                                    <% 
                                                        String statusClass = "status-pending";
                                                        if ("Completed".equals(order.getStatus())) statusClass = "status-completed";
                                                        else if ("Cancelled".equals(order.getStatus())) statusClass = "status-cancelled";
                                                    %>
                                                    <span class="order-status <%= statusClass %>"><%= order.getStatus() %></span>
                                                </td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/sales/view?id=<%= order.getSalesOrderID() %>" 
                                                       class="btn-small btn-view">View</a>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            <% } else { %>
                                <div class="empty-state">
                                    <h3>No Orders Found</h3>
                                    <p>This customer has not placed any orders yet.</p>
                                </div>
                            <% } %>
                        </div>
                        
                        <!-- Credit Management Tab -->
                        <div id="credit" class="tab-pane">
                            <h3 style="margin-bottom: 24px; font-size: 18px; font-weight: 600;">Credit Management</h3>
                            
                            <div style="background: rgba(44, 95, 93, 0.03); border-radius: 12px; padding: 24px; margin-bottom: 24px;">
                                <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px;">
                                    <div>
                                        <div style="font-size: 13px; font-weight: 600; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.3px; margin-bottom: 8px;">
                                            Current Credit Limit
                                        </div>
                                        <div style="font-size: 24px; font-weight: 700; color: var(--text);">
                                            <%= currencyFormat.format(customer.getCreditLimit()) %>
                                        </div>
                                    </div>
                                    
                                    <div>
                                        <div style="font-size: 13px; font-weight: 600; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.3px; margin-bottom: 8px;">
                                            Credit Utilization
                                        </div>
                                        <div style="font-size: 24px; font-weight: 700; color: <%= outstandingBalance > 0 ? "var(--error)" : "var(--success)" %>;">
                                            <%= String.format("%.1f", customer.getCreditLimit() > 0 ? (outstandingBalance / customer.getCreditLimit() * 100) : 0) %>%
                                        </div>
                                    </div>
                                    
                                    <div>
                                        <div style="font-size: 13px; font-weight: 600; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.3px; margin-bottom: 8px;">
                                            Available Credit
                                        </div>
                                        <div style="font-size: 24px; font-weight: 700; color: <%= availableCredit > 0 ? "var(--success)" : "var(--error)" %>;">
                                            <%= currencyFormat.format(availableCredit) %>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="credit-limit-form">
                                <h4 style="margin-bottom: 16px; font-size: 16px; font-weight: 600;">Update Credit Limit</h4>
                                <form method="post" action="${pageContext.request.contextPath}/customers/credit-limit" 
                                      onsubmit="return validateCreditLimit()">
                                    <input type="hidden" name="customerID" value="<%= customer.getCustomerID() %>">
                                    
                                    <div class="form-row">
                                        <div class="form-group">
                                            <label style="display: block; font-size: 14px; font-weight: 600; margin-bottom: 8px;">
                                                New Credit Limit
                                            </label>
                                            <input type="number" name="creditLimit" class="form-input" 
                                                   value="<%= String.format("%.2f", customer.getCreditLimit()) %>" 
                                                   min="0" max="10000000" step="0.01" required>
                                        </div>
                                        
                                        <div class="form-group">
                                            <label style="display: block; font-size: 14px; font-weight: 600; margin-bottom: 8px;">
                                                Reason for Change
                                            </label>
                                            <input type="text" name="reason" class="form-input" 
                                                   placeholder="E.g., Good payment history, Increased business" required>
                                        </div>
                                        
                                        <button type="submit" class="btn btn-primary" style="height: fit-content;">
                                            Update Limit
                                        </button>
                                    </div>
                                </form>
                            </div>
                            
                            <% if (outstandingBalance > 0) { %>
                                <div style="margin-top: 32px; padding: 20px; background: rgba(245, 158, 11, 0.1); border-radius: 12px; border: 1px solid rgba(245, 158, 11, 0.2);">
                                    <h4 style="font-size: 16px; font-weight: 600; color: var(--warning); margin-bottom: 8px;">
                                        Outstanding Balance Notice
                                    </h4>
                                    <p style="color: var(--warning); font-size: 14px;">
                                        This customer has an outstanding balance of <%= currencyFormat.format(outstandingBalance) %>. 
                                        Consider reviewing their payment status before increasing credit limits.
                                    </p>
                                </div>
                            <% } %>
                        </div>
                        
                        <!-- Activity Log Tab -->
                        <div id="activity" class="tab-pane">
                            <h3 style="margin-bottom: 24px; font-size: 18px; font-weight: 600;">Activity Log</h3>
                            <div class="empty-state">
                                <h3>No Activity Log Available</h3>
                                <p>Activity logging will be available in a future update.</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Tab switching
        document.querySelectorAll('.tab-button').forEach(button => {
            button.addEventListener('click', function() {
                const tabId = this.getAttribute('data-tab');
                
                // Update active tab button
                document.querySelectorAll('.tab-button').forEach(btn => {
                    btn.classList.remove('active');
                });
                this.classList.add('active');
                
                // Show active tab content
                document.querySelectorAll('.tab-pane').forEach(pane => {
                    pane.classList.remove('active');
                });
                document.getElementById(tabId).classList.add('active');
            });
        });
        
        function validateCreditLimit() {
            const newLimit = document.querySelector('input[name="creditLimit"]');
            const limit = parseFloat(newLimit.value);
            
            if (isNaN(limit) || limit < 0 || limit > 10000000) {
                alert('Credit limit must be between 0 and 10,000,000.');
                newLimit.focus();
                return false;
            }
            
            if (limit === <%= customer.getCreditLimit() %>) {
                alert('New credit limit is the same as current limit.');
                newLimit.focus();
                return false;
            }
            
            return confirm('Are you sure you want to update the credit limit?');
        }
    </script>
</body>
</html>