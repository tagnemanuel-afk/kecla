<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Adjustments - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../../common/styles.css" %>
        
        .content {
            padding: 32px 40px;
        }
        
        .breadcrumb {
            color: var(--text-muted);
            font-size: 14px;
            margin-bottom: 24px;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
        }
        
        .breadcrumb a:hover {
            text-decoration: underline;
        }
        
        .breadcrumb span {
            color: var(--text-muted);
        }
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 32px;
        }
        
        .page-header h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 36px;
            font-weight: 600;
            color: var(--text);
        }
        
        .section-header {
            font-family: 'Crimson Pro', serif;
            font-size: 24px;
            font-weight: 600;
            color: var(--text);
            margin: 32px 0 20px;
            padding-bottom: 12px;
            border-bottom: 1px solid var(--border);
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
        
        .alert-info {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
            border: 1px solid rgba(44, 95, 93, 0.2);
        }
        
        .table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 32px;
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
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-approved {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-completed {
            background: rgba(59, 130, 246, 0.1);
            color: var(--info);
        }
        
        .adjustment-badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            font-family: 'DM Sans', monospace;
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
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-state h3 {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 8px;
            color: var(--text-muted);
        }
        
        .empty-state p {
            font-size: 14px;
            max-width: 400px;
            margin: 0 auto;
            line-height: 1.5;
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
        
        .btn-approve {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .btn-approve:hover {
            background: var(--success);
            color: white;
        }
        
        .filter-options {
            display: flex;
            gap: 16px;
            margin-bottom: 24px;
            flex-wrap: wrap;
        }
        
        .filter-btn {
            padding: 10px 20px;
            border: 2px solid var(--border);
            background: white;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            color: var(--text-muted);
        }
        
        .filter-btn.active {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
        }
        
        .filter-btn:hover:not(.active) {
            border-color: var(--primary);
            color: var(--primary);
        }
        
        @media (max-width: 768px) {
            .content {
                padding: 20px;
            }
            
            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 16px;
            }
            
            .filter-options {
                flex-direction: column;
            }
            
            .filter-btn {
                width: 100%;
                text-align: center;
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
                    <div>
                        <h1>Stock Adjustments</h1>
                        <p style="color: var(--text-muted); font-size: 15px; margin-top: 8px;">
                            Manage manual stock corrections and inventory adjustments
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/stock/adjustments/add" class="btn btn-primary">
                        New Adjustment
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        <span>
                            <% if ("created".equals(request.getParameter("success"))) { %>
                                Stock adjustment created successfully. Pending approval.
                            <% } else if ("approved".equals(request.getParameter("success"))) { %>
                                Stock adjustment approved and applied successfully.
                            <% } %>
                        </span>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        <%= request.getParameter("error") %>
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
                <h2 class="section-header">Pending Approvals</h2>
                
                <% if (pendingAdjustments != null && pendingAdjustments.size() > 0) { %>
                    <div class="alert alert-info">
                        There are <%= pendingAdjustments.size() %> adjustments waiting for approval
                        <% if (!canApprove) { %>
                            (requires ADMIN or SUPER_ADMIN role)
                        <% } %>
                    </div>
                <% } %>
                
                <div class="table-container">
                    <div class="table-header">
                        <h2 class="table-title">Adjustments Awaiting Approval</h2>
                        <span style="font-size: 14px; color: var(--text-muted);">
                            <%= pendingAdjustments != null ? pendingAdjustments.size() : 0 %> pending
                        </span>
                    </div>
                    
                    <table>
                        <thead>
                            <tr>
                                <th>Adjustment ID</th>
                                <th>Date Created</th>
                                <th>Item</th>
                                <th>Batch</th>
                                <th>Location</th>
                                <th>Quantity</th>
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
                                    <td>
                                        <div style="font-weight: 600;"><%= item != null ? item.getItemName() : "Unknown" %></div>
                                        <% if (item != null) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                ID: <%= item.getItemID() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= batch != null ? batch.getBatchNumber() : "Unknown" %>
                                        <% if (batch != null && batch.getExpirationDate() != null) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                Exp: <%= new SimpleDateFormat("MMM dd, yyyy").format(batch.getExpirationDate()) %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= location != null ? location.getLocationName() : "Unknown" %>
                                        <% if (location != null) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                <%= location.getLocationType() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <span class="adjustment-badge adjustment-<%= isIncrease ? "increase" : "decrease" %>">
                                            <%= isIncrease ? "+" : "" %><%= adj.getQuantityChange() %>
                                        </span>
                                    </td>
                                    <td><%= adj.getAdjustmentType() %></td>
                                    <td style="max-width: 200px; word-break: break-word;">
                                        <%= adj.getReason() %>
                                    </td>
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
                                                <button type="submit" class="btn-small btn-approve">Approve</button>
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
                                            <h3>No Pending Adjustments</h3>
                                            <p>All adjustments have been processed and approved</p>
                                        </div>
                                    </td>
                                </tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
                
                <!-- All Adjustments Section -->
                <h2 class="section-header">Adjustment History</h2>
                
                <div class="table-container">
                    <div class="table-header">
                        <h2 class="table-title">All Adjustments</h2>
                        <span style="font-size: 14px; color: var(--text-muted);">
                            <%= allAdjustments != null ? allAdjustments.size() : 0 %> total
                        </span>
                    </div>
                    
                    <table>
                        <thead>
                            <tr>
                                <th>Adjustment ID</th>
                                <th>Date</th>
                                <th>Item</th>
                                <th>Batch</th>
                                <th>Location</th>
                                <th>Quantity</th>
                                <th>Type</th>
                                <th>Created By</th>
                                <th>Status</th>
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
                                    <td>
                                        <div style="font-weight: 600;"><%= item != null ? item.getItemName() : "Unknown" %></div>
                                        <% if (item != null) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                ID: <%= item.getItemID() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= batch != null ? batch.getBatchNumber() : "Unknown" %>
                                        <% if (batch != null && batch.getExpirationDate() != null) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                Exp: <%= new SimpleDateFormat("MMM dd, yyyy").format(batch.getExpirationDate()) %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= location != null ? location.getLocationName() : "Unknown" %>
                                        <% if (location != null) { %>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                <%= location.getLocationType() %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <span class="adjustment-badge adjustment-<%= isIncrease ? "increase" : "decrease" %>">
                                            <%= isIncrease ? "+" : "" %><%= adj.getQuantityChange() %>
                                        </span>
                                    </td>
                                    <td><%= adj.getAdjustmentType() %></td>
                                    <td><%= adj.getAdjustedBy() %></td>
                                    <td>
                                        <%
                                            String statusClass = "status-pending";
                                            String statusText = adj.getStatus();
                                            if ("Approved".equals(adj.getStatus())) {
                                                statusClass = "status-approved";
                                            } else if ("Completed".equals(adj.getStatus())) {
                                                statusClass = "status-completed";
                                            }
                                        %>
                                        <span class="status-badge <%= statusClass %>"><%= statusText %></span>
                                    </td>
                                </tr>
                            <%
                                    }
                                } else {
                            %>
                                <tr>
                                    <td colspan="9">
                                        <div class="empty-state">
                                            <h3>No Adjustments Found</h3>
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
        </main>
    </div>
</body>
</html>