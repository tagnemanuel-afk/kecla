<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Adjustments - Pharmacy Management System</title>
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
        
        .layout {
            display: flex;
            min-height: 100vh;
        }
        
        .main-content {
            flex: 1;
            margin-left: 280px;
            transition: margin-left 0.3s ease;
        }
        
        .content {
            padding: 2rem;
        }
        
        .breadcrumb {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 1.5rem;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }
        
        .page-header h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            font-size: 0.95rem;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
            box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2);
        }
        
        .btn-primary:hover {
            background: var(--primary-light);
            transform: translateY(-2px);
        }
        
        .btn-success {
            background: var(--success);
            color: white;
            padding: 0.5rem 1rem;
            font-size: 0.85rem;
        }
        
        .btn-success:hover {
            background: #047857;
        }
        
        .alert {
            padding: 1rem 1.5rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            animation: slideIn 0.3s ease;
        }
        
        @keyframes slideIn {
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
            color: var(--success);
            border-left: 4px solid var(--success);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border-left: 4px solid var(--error);
        }
        
        .alert-info {
            background: rgba(59, 130, 246, 0.1);
            color: var(--info);
            border-left: 4px solid var(--info);
        }
        
        .section-header {
            font-family: 'Literata', serif;
            font-size: 1.5rem;
            font-weight: 600;
            color: var(--primary-dark);
            margin: 2rem 0 1rem;
            padding-bottom: 0.5rem;
            border-bottom: 2px solid var(--border);
        }
        
        .table-card {
            background: var(--surface);
            border-radius: 12px;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
            overflow: hidden;
            margin-bottom: 2rem;
        }
        
        .table-wrapper {
            overflow-x: auto;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        thead {
            background: var(--primary);
            color: white;
        }
        
        th {
            padding: 1rem;
            text-align: left;
            font-weight: 600;
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        td {
            padding: 1rem;
            border-bottom: 1px solid var(--border);
        }
        
        tbody tr:hover {
            background: var(--background);
        }
        
        tbody tr:last-child td {
            border-bottom: none;
        }
        
        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 12px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-approved {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .adjustment-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 12px;
            font-size: 0.75rem;
            font-weight: 600;
        }
        
        .adjustment-increase {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .adjustment-decrease {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            color: var(--text-muted);
        }
        
        .empty-icon {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }
        
        .empty-message {
            font-size: 1.125rem;
            margin-bottom: 0.5rem;
        }
        
        @media (max-width: 1024px) {
            .main-content {
                margin-left: 200px;
            }
        }
        
        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }
            
            .content {
                padding: 1rem;
            }
            
            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/stock">Stock</a> / 
                    <span>Stock Adjustments</span>
                </div>
                
                <div class="page-header">
                    <h1>⚙️ Stock Adjustments</h1>
                    <a href="${pageContext.request.contextPath}/stock/adjustments/add" class="btn btn-primary">
                        ➕ New Adjustment
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        ✅ 
                        <span>
                            <% if ("created".equals(request.getParameter("success"))) { %>
                                Stock adjustment created successfully! Pending approval.
                            <% } else if ("approved".equals(request.getParameter("success"))) { %>
                                Stock adjustment approved and applied successfully!
                            <% } %>
                        </span>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        ❌ <%= request.getParameter("error") %>
                    </div>
                <% } %>
                
                <%
                    List<StockAdjustment> pendingAdjustments = (List<StockAdjustment>) request.getAttribute("pendingAdjustments");
                    List<StockAdjustment> allAdjustments = (List<StockAdjustment>) request.getAttribute("allAdjustments");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                    String userRole = (String) session.getAttribute("role");
                    boolean canApprove = "SUPER_ADMIN".equals(userRole) || "ADMIN".equals(userRole);
                %>
                
                <!-- Pending Adjustments Section -->
                <h2 class="section-header">⏳ Pending Approvals</h2>
                
                <% if (pendingAdjustments != null && pendingAdjustments.size() > 0) { %>
                    <div class="alert alert-info">
                        ℹ️ There are <%= pendingAdjustments.size() %> adjustments waiting for approval
                        <% if (!canApprove) { %>
                            (requires ADMIN or SUPER_ADMIN role)
                        <% } %>
                    </div>
                <% } %>
                
                <div class="table-card">
                    <div class="table-wrapper">
                        <table>
                            <thead>
                                <tr>
                                    <th>Adjustment ID</th>
                                    <th>Date Created</th>
                                    <th>Item</th>
                                    <th>Batch</th>
                                    <th>Location</th>
                                    <th>Quantity Change</th>
                                    <th>Type</th>
                                    <th>Reason</th>
                                    <th>Created By</th>
                                    <th>Status</th>
                                    <% if (canApprove) { %>
                                        <th>Actions</th>
                                    <% } %>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (pendingAdjustments != null && pendingAdjustments.size() > 0) {
                                        for (StockAdjustment adj : pendingAdjustments) {
                                            Item item = Item.findById(Utils.DatabaseConnection.getConnection(), adj.getItemID());
                                            Batch batch = Batch.findById(Utils.DatabaseConnection.getConnection(), adj.getBatchID());
                                            Location location = Location.findById(Utils.DatabaseConnection.getConnection(), adj.getLocationID());
                                            boolean isIncrease = adj.getQuantityChange() > 0;
                                %>
                                    <tr>
                                        <td><strong>#<%= adj.getAdjustmentID() %></strong></td>
                                        <td><%= dateFormat.format(adj.getAdjustmentDate()) %></td>
                                        <td><%= item != null ? item.getItemName() : "Unknown" %></td>
                                        <td><%= batch != null ? batch.getBatchNumber() : "Unknown" %></td>
                                        <td><%= location != null ? location.getLocationName() : "Unknown" %></td>
                                        <td>
                                            <span class="adjustment-badge adjustment-<%= isIncrease ? "increase" : "decrease" %>">
                                                <%= isIncrease ? "+" : "" %><%= adj.getQuantityChange() %>
                                            </span>
                                        </td>
                                        <td><%= adj.getAdjustmentType() %></td>
                                        <td><%= adj.getReason() %></td>
                                        <td><%= adj.getAdjustedBy() %></td>
                                        <td>
                                            <span class="status-badge status-pending">Pending</span>
                                        </td>
                                        <% if (canApprove) { %>
                                            <td>
                                                <form method="post" action="${pageContext.request.contextPath}/stock/adjustments" 
                                                      style="display: inline;"
                                                      onsubmit="return confirm('Approve this adjustment? This will modify stock levels.');">
                                                    <input type="hidden" name="action" value="approveAdjustment">
                                                    <input type="hidden" name="adjustmentID" value="<%= adj.getAdjustmentID() %>">
                                                    <button type="submit" class="btn btn-success">✓ Approve</button>
                                                </form>
                                            </td>
                                        <% } %>
                                    </tr>
                                <%
                                        }
                                    } else {
                                %>
                                    <tr>
                                        <td colspan="<%= canApprove ? "11" : "10" %>">
                                            <div class="empty-state">
                                                <div class="empty-icon">✅</div>
                                                <div class="empty-message">No pending adjustments</div>
                                                <p>All adjustments have been processed</p>
                                            </div>
                                        </td>
                                    </tr>
                                <%
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>
                
                <!-- All Adjustments Section -->
                <h2 class="section-header">📋 All Adjustments History</h2>
                
                <div class="table-card">
                    <div class="table-wrapper">
                        <table>
                            <thead>
                                <tr>
                                    <th>Adjustment ID</th>
                                    <th>Date</th>
                                    <th>Item</th>
                                    <th>Batch</th>
                                    <th>Location</th>
                                    <th>Quantity Change</th>
                                    <th>Type</th>
                                    <th>Reason</th>
                                    <th>Created By</th>
                                    <th>Status</th>
                                    <th>Approved Date</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (allAdjustments != null && allAdjustments.size() > 0) {
                                        for (StockAdjustment adj : allAdjustments) {
                                            Item item = Item.findById(Utils.DatabaseConnection.getConnection(), adj.getItemID());
                                            Batch batch = Batch.findById(Utils.DatabaseConnection.getConnection(), adj.getBatchID());
                                            Location location = Location.findById(Utils.DatabaseConnection.getConnection(), adj.getLocationID());
                                            boolean isIncrease = adj.getQuantityChange() > 0;
                                %>
                                    <tr>
                                        <td><strong>#<%= adj.getAdjustmentID() %></strong></td>
                                        <td><%= dateFormat.format(adj.getAdjustmentDate()) %></td>
                                        <td><%= item != null ? item.getItemName() : "Unknown" %></td>
                                        <td><%= batch != null ? batch.getBatchNumber() : "Unknown" %></td>
                                        <td><%= location != null ? location.getLocationName() : "Unknown" %></td>
                                        <td>
                                            <span class="adjustment-badge adjustment-<%= isIncrease ? "increase" : "decrease" %>">
                                                <%= isIncrease ? "+" : "" %><%= adj.getQuantityChange() %>
                                            </span>
                                        </td>
                                        <td><%= adj.getAdjustmentType() %></td>
                                        <td><%= adj.getReason() %></td>
                                        <td><%= adj.getAdjustedBy() %></td>
                                        <td>
                                            <span class="status-badge status-<%= adj.getStatus().toLowerCase() %>">
                                                <%= adj.getStatus() %>
                                            </span>
                                        </td>
                                        <td>
                                            <%= adj.getAdjustmentDate() != null ? dateFormat.format(adj.getAdjustmentDate()) : "-" %>
                                        </td>
                                    </tr>
                                <%
                                        }
                                    } else {
                                %>
                                    <tr>
                                        <td colspan="11">
                                            <div class="empty-state">
                                                <div class="empty-icon">⚙️</div>
                                                <div class="empty-message">No adjustments found</div>
                                                <p>Create a new adjustment to modify stock levels</p>
                                            </div>
                                        </td>
                                    </tr>
                                <%
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
