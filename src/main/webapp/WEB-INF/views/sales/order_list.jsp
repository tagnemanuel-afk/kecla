<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Orders - Stock Management System</title>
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
        
        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid var(--border);
        }
        
        .page-title {
            font-family: 'Literata', serif;
            font-size: 32px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .actions {
            display: flex;
            gap: 12px;
        }
        
        .btn {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            font-family: 'Manrope', sans-serif;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            text-decoration: none;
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
        
        .btn-outline {
            background: transparent;
            border: 2px solid var(--primary);
            color: var(--primary);
        }
        
        .btn-outline:hover {
            background: var(--primary);
            color: white;
        }
        
        /* Filters Section */
        .filters-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 24px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
        }
        
        .filters-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 16px;
            color: var(--primary);
        }
        
        .filter-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            align-items: end;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        .form-label {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 8px;
            color: var(--text);
        }
        
        .form-select, .form-input {
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'Manrope', sans-serif;
            transition: all 0.2s;
        }
        
        .form-select:focus, .form-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.1);
        }
        
        /* Orders Table */
        .orders-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        .orders-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .orders-table th {
            background: rgba(44, 95, 93, 0.05);
            padding: 16px;
            text-align: left;
            font-weight: 600;
            color: var(--primary);
            border-bottom: 2px solid var(--border);
            font-size: 14px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .orders-table td {
            padding: 16px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
        }
        
        .orders-table tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .status-badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-approved {
            background: rgba(59, 130, 246, 0.1);
            color: var(--info);
        }
        
        .status-completed {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .amount {
            font-weight: 700;
            color: var(--primary);
        }
        
        .actions-cell {
            display: flex;
            gap: 8px;
        }
        
        .action-btn {
            padding: 8px 12px;
            border: none;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            text-decoration: none;
        }
        
        .action-view {
            background: rgba(59, 130, 246, 0.1);
            color: var(--info);
        }
        
        .action-view:hover {
            background: var(--info);
            color: white;
        }
        
        .action-edit {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .action-edit:hover {
            background: var(--warning);
            color: white;
        }
        
        /* Alerts */
        .alert {
            padding: 16px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            animation: slideDown 0.3s ease;
        }
        
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            border: 2px solid var(--success);
            color: var(--success);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            border: 2px solid var(--error);
            color: var(--error);
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-icon {
            font-size: 64px;
            margin-bottom: 16px;
            opacity: 0.3;
        }
        
        /* Responsive */
        @media (max-width: 768px) {
            .header {
                flex-direction: column;
                gap: 16px;
                align-items: stretch;
            }
            
            .actions {
                justify-content: center;
            }
            
            .filter-form {
                grid-template-columns: 1fr;
            }
            
            .orders-table th, 
            .orders-table td {
                padding: 12px 8px;
                font-size: 12px;
            }
            
            .action-btn {
                padding: 6px 8px;
                font-size: 11px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <h1 class="page-title">Sales Orders</h1>
            <div class="actions">
                <a href="${pageContext.request.contextPath}/sales" class="btn btn-primary">
                    <span>🛒</span> New Sale
                </a>
                <a href="${pageContext.request.contextPath}/sales" class="btn btn-outline">
                    <span>←</span> Back to POS
                </a>
            </div>
        </div>
        
        <!-- Success/Error Messages -->
        <c:if test="${not empty sessionScope.success}">
            <div class="alert alert-success">
                <span style="font-size: 20px;">✓</span>
                <span>${sessionScope.success}</span>
            </div>
            <c:remove var="success" scope="session"/>
        </c:if>
        
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-error">
                <span style="font-size: 20px;">✕</span>
                <span>${sessionScope.error}</span>
            </div>
            <c:remove var="error" scope="session"/>
        </c:if>
        
        <c:if test="${not empty error}">
            <div class="alert alert-error">
                <span style="font-size: 20px;">✕</span>
                <span>${error}</span>
            </div>
        </c:if>
        
        <!-- Filters -->
        <div class="filters-card">
            <h2 class="filters-title">Filter Orders</h2>
            <form class="filter-form" method="get" action="${pageContext.request.contextPath}/sales/list">
                <div class="form-group">
                    <label class="form-label" for="status">Status</label>
                    <select class="form-select" id="status" name="status">
                        <option value="">All Statuses</option>
                        <option value="Pending" ${param.status == 'Pending' ? 'selected' : ''}>Pending</option>
                        <option value="Approved" ${param.status == 'Approved' ? 'selected' : ''}>Approved</option>
                        <option value="Completed" ${param.status == 'Completed' ? 'selected' : ''}>Completed</option>
                        <option value="Cancelled" ${param.status == 'Cancelled' ? 'selected' : ''}>Cancelled</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label class="form-label" for="customerId">Customer</label>
                    <select class="form-select" id="customerId" name="customerId">
                        <option value="">All Customers</option>
                        <c:forEach var="customer" items="${customers}">
                            <option value="${customer.customerID}" ${param.customerId == customer.customerID.toString() ? 'selected' : ''}>
                                ${customer.customerName}
                            </option>
                        </c:forEach>
                    </select>
                </div>
                
                <div class="form-group">
                    <label class="form-label" for="startDate">Start Date</label>
                    <input type="date" class="form-input" id="startDate" name="startDate" value="${param.startDate}">
                </div>
                
                <div class="form-group">
                    <label class="form-label" for="endDate">End Date</label>
                    <input type="date" class="form-input" id="endDate" name="endDate" value="${param.endDate}">
                </div>
                
                <div class="form-group">
                    <button type="submit" class="btn btn-primary" style="margin-top: 8px;">
                        <span>🔍</span> Apply Filters
                    </button>
                </div>
            </form>
        </div>
        
        <!-- Orders Table -->
        <div class="orders-card">
            <div class="table-container">
                <c:choose>
                    <c:when test="${not empty orders and orders.size() > 0}">
                        <table class="orders-table">
                            <thead>
                                <tr>
                                    <th>Order #</th>
                                    <th>Date</th>
                                    <th>Customer</th>
                                    <th>Status</th>
                                    <th>Items</th>
                                    <th>Amount</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="order" items="${orders}">
                                    <tr>
                                        <td>
                                            <strong>#${order.salesOrderID}</strong>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                ${order.createdBy}
                                            </div>
                                        </td>
                                        <td>
                                            <c:if test="${not empty order.orderDate}">
                                                ${order.orderDate.toString().substring(0, 10)}
                                            </c:if>
                                        </td>
                                        <td>
                                            Customer #${order.customerID}
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${order.status == 'Pending'}">
                                                    <span class="status-badge status-pending">Pending</span>
                                                </c:when>
                                                <c:when test="${order.status == 'Approved'}">
                                                    <span class="status-badge status-approved">Approved</span>
                                                </c:when>
                                                <c:when test="${order.status == 'Completed'}">
                                                    <span class="status-badge status-completed">Completed</span>
                                                </c:when>
                                                <c:when test="${order.status == 'Cancelled'}">
                                                    <span class="status-badge status-cancelled">Cancelled</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="status-badge">${order.status}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:set var="itemCount" value="${itemCounts[order.salesOrderID]}" />
                                            ${itemCount != null ? itemCount : 0} items
                                        </td>
                                        <td class="amount">
                                            $${order.totalAmount}
                                        </td>
                                        <td>
                                            <div class="actions-cell">
                                                <a href="${pageContext.request.contextPath}/sales/order/view?id=${order.salesOrderID}" 
                                                   class="action-btn action-view">
                                                    👁 View
                                                </a>
                                                <a href="${pageContext.request.contextPath}/sales/receipt?orderId=${order.salesOrderID}" 
                                                   target="_blank"
                                                   class="action-btn action-edit">
                                                    🖨 Print
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                        
                        <!-- Summary -->
                        <div style="margin-top: 24px; padding-top: 16px; border-top: 2px solid var(--border);">
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <div style="color: var(--text-muted);">
                                    Showing ${orders.size()} orders
                                </div>
                                <div style="font-weight: 600; color: var(--primary);">
                                    <c:set var="totalRevenue" value="0" />
                                    <c:forEach var="order" items="${orders}">
                                        <c:set var="totalRevenue" value="${totalRevenue + order.totalAmount}" />
                                    </c:forEach>
                                    Total Revenue: $<fmt:formatNumber value="${totalRevenue}" pattern="#,##0.00"/>
                                </div>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="empty-state">
                            <div class="empty-icon">📋</div>
                            <h3 style="margin-bottom: 8px;">No Orders Found</h3>
                            <p>No sales orders found in the system. Create your first sale to get started.</p>
                            <div style="margin-top: 20px;">
                                <a href="${pageContext.request.contextPath}/sales" class="btn btn-primary">
                                    🛒 Create First Sale
                                </a>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
    
    <script>
        // Set default dates for filter
        document.addEventListener('DOMContentLoaded', function() {
            const today = new Date().toISOString().split('T')[0];
            const oneMonthAgo = new Date();
            oneMonthAgo.setMonth(oneMonthAgo.getMonth() - 1);
            const oneMonthAgoStr = oneMonthAgo.toISOString().split('T')[0];
            
            // Only set defaults if not already set by user
            if (!document.getElementById('startDate').value) {
                document.getElementById('startDate').value = oneMonthAgoStr;
            }
            if (!document.getElementById('endDate').value) {
                document.getElementById('endDate').value = today;
            }
            
            // Ensure end date is not before start date
            document.getElementById('startDate').addEventListener('change', function() {
                document.getElementById('endDate').min = this.value;
            });
            
            document.getElementById('endDate').addEventListener('change', function() {
                document.getElementById('startDate').max = this.value;
            });
        });
    </script>
</body>
</html>