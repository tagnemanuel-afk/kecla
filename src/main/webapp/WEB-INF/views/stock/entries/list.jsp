<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Entries - KeclaSARL</title>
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
            padding: 24px;
            margin-bottom: 24px;
        }
        
        .filter-form {
            display: flex;
            gap: 16px;
            align-items: flex-end;
            flex-wrap: wrap;
        }
        
        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
            min-width: 200px;
        }
        
        .filter-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .filter-input {
            padding: 12px 16px;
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
        
        .stats-cards {
            display: flex;
            gap: 16px;
        }
        
        .stat-card {
            background: rgba(44, 95, 93, 0.05);
            border-radius: 8px;
            padding: 12px 16px;
            text-align: center;
            min-width: 120px;
        }
        
        .stat-value {
            font-size: 20px;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 4px;
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-label {
            font-size: 11px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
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
        
        .entry-id {
            font-weight: 600;
            color: var(--primary);
        }
        
        .item-name {
            font-weight: 600;
        }
        
        .batch-number {
            font-family: 'DM Sans', monospace;
            font-size: 13px;
            color: var(--text-muted);
        }
        
        .quantity-cell {
            font-weight: 600;
            text-align: right;
        }
        
        .price-cell {
            font-family: 'DM Sans', monospace;
            font-weight: 500;
        }
        
        .total-cell {
            font-family: 'DM Sans', monospace;
            font-weight: 700;
            color: var(--success);
        }
        
        .received-by {
            font-size: 13px;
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
            color: var(--text);
        }
        
        .empty-state p {
            font-size: 14px;
            max-width: 400px;
            margin: 0 auto;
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
        
        .date-filter {
            display: flex;
            gap: 12px;
            align-items: center;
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
                align-items: stretch;
            }
            
            .filter-group {
                min-width: 100%;
            }
            
            .stats-cards {
                flex-direction: column;
                width: 100%;
            }
            
            .stat-card {
                min-width: 0;
            }
            
            .table-wrapper {
                overflow-x: auto;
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
                    <span>Stock Entries</span>
                </div>
                
                <div class="page-header">
                    <div class="page-title">
                        <h1>Stock Entries</h1>
                        <p style="margin-top: 8px; color: var(--text-muted); font-size: 15px;">
                            Track incoming stock from suppliers and purchase orders
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/stock/entries/add" class="btn btn-primary">
                        New Entry
                    </a>
                </div>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success">
                        <%
                            if ("created".equals(request.getParameter("success"))) {
                                out.print("Stock entry created successfully");
                                if (request.getParameter("amount") != null) {
                                    out.print(" - Total amount: $" + request.getParameter("amount"));
                                }
                            }
                        %>
                    </div>
                <% } %>
                
                <!-- Filter Section -->
                <div class="filter-container">
                    <form method="get" action="${pageContext.request.contextPath}/stock/entries" class="filter-form">
                        <div class="filter-group">
                            <label class="filter-label">Start Date</label>
                            <input type="date" class="filter-input" name="startDate" value="${param.startDate}">
                        </div>
                        
                        <div class="filter-group">
                            <label class="filter-label">End Date</label>
                            <input type="date" class="filter-input" name="endDate" value="${param.endDate}">
                        </div>
                        
                        <button type="submit" class="btn btn-primary">Apply Filter</button>
                        <a href="${pageContext.request.contextPath}/stock/entries" class="btn btn-secondary">Clear</a>
                    </form>
                </div>
                
                <!-- Entries Table -->
                <div class="table-container">
                    <div class="table-header">
                        <h2 class="table-title">Stock Entries</h2>
                        
                        <%
                            List<StockEntry> entries = (List<StockEntry>) request.getAttribute("entries");
                            int totalEntries = entries != null ? entries.size() : 0;
                            double totalValue = 0;
                            int totalQuantity = 0;
                            
                            if (entries != null) {
                                for (StockEntry entry : entries) {
                                    totalValue += entry.getTotalAmount();
                                    totalQuantity += entry.getQuantity();
                                }
                            }
                        %>
                        
                        <div class="stats-cards">
                            <div class="stat-card">
                                <div class="stat-value"><%= totalEntries %></div>
                                <div class="stat-label">Entries</div>
                            </div>
                            <div class="stat-card">
                                <div class="stat-value"><%= totalQuantity %></div>
                                <div class="stat-label">Total Qty</div>
                            </div>
                            <div class="stat-card">
                                <div class="stat-value">$<%= String.format("%.2f", totalValue) %></div>
                                <div class="stat-label">Total Value</div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="table-wrapper">
                        <table>
                            <thead>
                                <tr>
                                    <th>Entry ID</th>
                                    <th>Date</th>
                                    <th>Item</th>
                                    <th>Batch Number</th>
                                    <th>Location</th>
                                    <th>Quantity</th>
                                    <th>Unit Price</th>
                                    <th>Total Amount</th>
                                    <th>Received By</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance(new Locale("en", "US"));
                                    
                                    if (entries != null && entries.size() > 0) {
                                        for (StockEntry entry : entries) {
                                            Item item = Item.findById(Utils.DatabaseConnection.getConnection(), entry.getItemID());
                                            Batch batch = Batch.findById(Utils.DatabaseConnection.getConnection(), entry.getBatchID());
                                            Location location = Location.findById(Utils.DatabaseConnection.getConnection(), entry.getLocationID());
                                %>
                                    <tr>
                                        <td><span class="entry-id">#<%= entry.getEntryID() %></span></td>
                                        <td><%= dateFormat.format(entry.getEntryDate()) %></td>
                                        <td>
                                            <div class="item-name"><%= item != null ? item.getItemName() : "Unknown" %></div>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                ID: <%= entry.getItemID() %>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="batch-number"><%= batch != null ? batch.getBatchNumber() : "Unknown" %></div>
                                            <% if (batch != null && batch.getExpirationDate() != null) { %>
                                                <div style="font-size: 11px; color: var(--text-muted); margin-top: 2px;">
                                                    Exp: <%= new SimpleDateFormat("yyyy-MM-dd").format(batch.getExpirationDate()) %>
                                                </div>
                                            <% } %>
                                        </td>
                                        <td>
                                            <%= location != null ? location.getLocationName() : "Unknown" %>
                                            <% if (location != null && location.getLocationType() != null) { %>
                                                <div style="font-size: 12px; color: var(--text-muted);">
                                                    <%= location.getLocationType() %>
                                                </div>
                                            <% } %>
                                        </td>
                                        <td class="quantity-cell"><%= entry.getQuantity() %></td>
                                        <td class="price-cell"><%= currencyFormat.format(entry.getUnitPrice()) %></td>
                                        <td class="total-cell"><%= currencyFormat.format(entry.getTotalAmount()) %></td>
                                        <td class="received-by"><%= entry.getReceivedBy() %></td>
                                    </tr>
                                <%
                                        }
                                    } else {
                                %>
                                    <tr>
                                        <td colspan="9">
                                            <div class="empty-state">
                                                <h3>No Stock Entries Found</h3>
                                                <p>Try adjusting your date range or create a new stock entry</p>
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