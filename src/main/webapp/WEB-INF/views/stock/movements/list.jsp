<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Movements - Pharmacy Management System</title>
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
        
        .btn-danger {
            background: var(--error);
            color: white;
            padding: 0.5rem 1rem;
            font-size: 0.85rem;
        }
        
        .btn-danger:hover {
            background: #B91C1C;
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
        
        .table-card {
            background: var(--surface);
            border-radius: 12px;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
            overflow: hidden;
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
        
        .status-completed {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .movement-arrow {
            color: var(--info);
            font-size: 1.5rem;
            font-weight: bold;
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
                    <span>Stock Movements</span>
                </div>
                
                <div class="page-header">
                    <h1>🔄 Stock Movements</h1>
                    <a href="${pageContext.request.contextPath}/stock/movements/add" class="btn btn-primary">
                        ➕ New Movement
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        ✅ 
                        <span>
                            <% if ("moved".equals(request.getParameter("success"))) { %>
                                Stock moved successfully!
                            <% } else if ("cancelled".equals(request.getParameter("success"))) { %>
                                Stock movement cancelled successfully!
                            <% } %>
                        </span>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        ❌ <%= request.getParameter("error") %>
                    </div>
                <% } %>
                
                <!-- Movements Table -->
                <div class="table-card">
                    <div class="table-wrapper">
                        <table>
                            <thead>
                                <tr>
                                    <th>Movement ID</th>
                                    <th>Date</th>
                                    <th>Item</th>
                                    <th>Batch</th>
                                    <th>From Location</th>
                                    <th></th>
                                    <th>To Location</th>
                                    <th>Quantity</th>
                                    <th>Moved By</th>
                                    <th>Reason</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    List<StockMovement> movements = (List<StockMovement>) request.getAttribute("movements");
                                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                                    
                                    if (movements != null && movements.size() > 0) {
                                        for (StockMovement movement : movements) {
                                            Item item = Item.findById(Utils.DatabaseConnection.getConnection(), movement.getItemID());
                                            Batch batch = Batch.findById(Utils.DatabaseConnection.getConnection(), movement.getBatchID());
                                            Location fromLocation = Location.findById(Utils.DatabaseConnection.getConnection(), movement.getFromLocationID());
                                            Location toLocation = Location.findById(Utils.DatabaseConnection.getConnection(), movement.getToLocationID());
                                %>
                                    <tr>
                                        <td><strong>#<%= movement.getMovementID() %></strong></td>
                                        <td><%= dateFormat.format(movement.getMovementDate()) %></td>
                                        <td><%= item != null ? item.getItemName() : "Unknown" %></td>
                                        <td><%= batch != null ? batch.getBatchNumber() : "Unknown" %></td>
                                        <td><strong><%= fromLocation != null ? fromLocation.getLocationName() : "Unknown" %></strong></td>
                                        <td class="movement-arrow">→</td>
                                        <td><strong><%= toLocation != null ? toLocation.getLocationName() : "Unknown" %></strong></td>
                                        <td><strong><%= movement.getQuantity() %></strong></td>
                                        <td><%= movement.getMovedBy() %></td>
                                        <td><%= movement.getReason() != null ? movement.getReason() : "-" %></td>
                                        <td>
                                            <span class="status-badge status-<%= movement.getStatus().toLowerCase() %>">
                                                <%= movement.getStatus() %>
                                            </span>
                                        </td>
                                        <td>
                                            <% if ("Completed".equals(movement.getStatus())) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/stock/movements" 
                                                      style="display: inline;"
                                                      onsubmit="return confirm('Cancel this movement? This will reverse the stock transfer.');">
                                                    <input type="hidden" name="action" value="cancelMovement">
                                                    <input type="hidden" name="movementID" value="<%= movement.getMovementID() %>">
                                                    <input type="hidden" name="reason" value="Cancelled by user">
                                                    <button type="submit" class="btn btn-danger">Cancel</button>
                                                </form>
                                            <% } else { %>
                                                <span style="color: var(--text-muted); font-size: 0.875rem;">Cancelled</span>
                                            <% } %>
                                        </td>
                                    </tr>
                                <%
                                        }
                                    } else {
                                %>
                                    <tr>
                                        <td colspan="12">
                                            <div class="empty-state">
                                                <div class="empty-icon">🔄</div>
                                                <div class="empty-message">No stock movements found</div>
                                                <p>Create a new movement to transfer stock between locations</p>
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
