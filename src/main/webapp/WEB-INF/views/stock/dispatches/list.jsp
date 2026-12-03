<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Dispatches - KeclaSARL</title>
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
            align-items: flex-end;
            flex-wrap: wrap;
        }
        
        .filter-group {
            flex: 1;
            min-width: 200px;
        }
        
        .filter-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
            margin-bottom: 6px;
            display: block;
        }
        
        .filter-input {
            width: 100%;
            padding: 10px 14px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: white;
            transition: all 0.3s ease;
        }
        
        .filter-input:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.08);
        }
        
        .filter-button-group {
            display: flex;
            gap: 12px;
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
        
        .status-completed {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .quantity-cell {
            font-family: 'DM Sans', monospace;
            font-weight: 600;
        }
        
        .destination-cell {
            font-weight: 600;
            color: var(--primary);
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-message {
            font-size: 16px;
            font-weight: 600;
            margin-bottom: 8px;
            color: var(--text);
        }
        
        .empty-description {
            font-size: 14px;
            max-width: 400px;
            margin: 0 auto;
            line-height: 1.5;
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
        
        .btn-cancel {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            padding: 8px 14px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-size: 13px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .btn-cancel:hover {
            background: var(--error);
            color: white;
        }
        
        .cancelled-label {
            font-size: 12px;
            color: var(--text-muted);
            font-style: italic;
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
            
            .filter-form {
                flex-direction: column;
            }
            
            .filter-group {
                min-width: 100%;
            }
            
            .filter-button-group {
                width: 100%;
            }
            
            .filter-button-group .btn {
                flex: 1;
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
                    <span>Stock Dispatches</span>
                </div>
                
                <div class="page-header">
                    <div class="page-title">
                        <h1>Stock Dispatches</h1>
                        <p style="color: var(--text-muted); font-size: 15px; margin-top: 8px;">
                            Track stock movements to external locations
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/stock/dispatches/add" class="btn btn-primary">
                        New Dispatch
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        <span>
                            <% if ("dispatched".equals(request.getParameter("success"))) { %>
                                Stock dispatched successfully
                            <% } else if ("cancelled".equals(request.getParameter("success"))) { %>
                                Stock dispatch cancelled successfully
                            <% } %>
                        </span>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error">
                        <%= request.getParameter("error") %>
                    </div>
                <% } %>
                
                <!-- Date Filter -->
                <div class="filter-container">
                    <form method="get" action="${pageContext.request.contextPath}/stock/dispatches" class="filter-form">
                        <div class="filter-group">
                            <label class="filter-label">Start Date</label>
                            <input type="date" id="startDate" name="startDate" class="filter-input" 
                                   value="${param.startDate}">
                        </div>
                        
                        <div class="filter-group">
                            <label class="filter-label">End Date</label>
                            <input type="date" id="endDate" name="endDate" class="filter-input" 
                                   value="${param.endDate}">
                        </div>
                        
                        <div class="filter-button-group">
                            <button type="submit" class="btn btn-primary">Filter</button>
                            <a href="${pageContext.request.contextPath}/stock/dispatches" class="btn btn-secondary">
                                Clear
                            </a>
                        </div>
                    </form>
                </div>
                
                <!-- Dispatches Table -->
                <div class="table-container">
                    <div class="table-header">
                        <h2 class="table-title">Stock Dispatches</h2>
                        <span style="font-size: 14px; color: var(--text-muted);">
                            <%
                                List<StockDispatch> dispatches = (List<StockDispatch>) request.getAttribute("dispatches");
                                if (dispatches != null) {
                                    out.print(dispatches.size() + " records");
                                } else {
                                    out.print("0 records");
                                }
                            %>
                        </span>
                    </div>
                    
                    <div style="overflow-x: auto;">
                        <table>
                            <thead>
                                <tr>
                                    <th>Dispatch ID</th>
                                    <th>Date</th>
                                    <th>Item</th>
                                    <th>Batch</th>
                                    <th>From Location</th>
                                    <th>Destination</th>
                                    <th>Quantity</th>
                                    <th>Dispatched By</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                                    
                                    if (dispatches != null && dispatches.size() > 0) {
                                        for (StockDispatch dispatch : dispatches) {
                                            Item item = Item.findById(Utils.DatabaseConnection.getConnection(), dispatch.getItemID());
                                            Batch batch = Batch.findById(Utils.DatabaseConnection.getConnection(), dispatch.getBatchID());
                                            Location location = Location.findById(Utils.DatabaseConnection.getConnection(), dispatch.getLocationID());
                                %>
                                    <tr>
                                        <td><strong>#<%= dispatch.getDispatchID() %></strong></td>
                                        <td><%= dateFormat.format(dispatch.getDispatchDate()) %></td>
                                        <td>
                                            <%= item != null ? item.getItemName() : "Unknown" %>
                                        </td>
                                        <td>
                                            <%= batch != null ? batch.getBatchNumber() : "Unknown" %>
                                        </td>
                                        <td>
                                            <%= location != null ? location.getLocationName() : "Unknown" %>
                                        </td>
                                        <td class="destination-cell">
                                            <%= dispatch.getDestination() %>
                                        </td>
                                        <td class="quantity-cell">
                                            <%= dispatch.getQuantity() %>
                                        </td>
                                        <td>
                                            <%= dispatch.getDispatchedBy() %>
                                        </td>
                                        <td>
                                            <span class="status-badge status-<%= dispatch.getStatus().toLowerCase() %>">
                                                <%= dispatch.getStatus() %>
                                            </span>
                                        </td>
                                        <td>
                                            <% if ("Completed".equals(dispatch.getStatus())) { %>
                                                <form method="post" action="${pageContext.request.contextPath}/stock/dispatches" 
                                                      style="display: inline;"
                                                      onsubmit="return confirm('Cancel this dispatch? This will return stock to inventory.');">
                                                    <input type="hidden" name="action" value="cancelDispatch">
                                                    <input type="hidden" name="dispatchID" value="<%= dispatch.getDispatchID() %>">
                                                    <input type="hidden" name="reason" value="Cancelled by user">
                                                    <button type="submit" class="btn-cancel">Cancel</button>
                                                </form>
                                            <% } else { %>
                                                <span class="cancelled-label">Cancelled</span>
                                            <% } %>
                                        </td>
                                    </tr>
                                <%
                                        }
                                    } else {
                                %>
                                    <tr>
                                        <td colspan="10">
                                            <div class="empty-state">
                                                <div class="empty-message">No Stock Dispatches Found</div>
                                                <div class="empty-description">
                                                    Try adjusting your date range or create a new dispatch
                                                </div>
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