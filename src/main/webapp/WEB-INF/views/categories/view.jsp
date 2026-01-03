<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Category, model.Item, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title> - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--text-muted);
            font-size: 14px;
            margin-bottom: 24px;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
            transition: color 0.3s ease;
        }
        
        .breadcrumb a:hover {
            color: var(--primary-light);
        }
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 32px;
            flex-wrap: wrap;
            gap: 20px;
        }
        
        .page-title h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .page-title p {
            color: var(--text-muted);
            font-size: 15px;
            max-width: 600px;
            line-height: 1.5;
        }
        
        .header-actions {
            display: flex;
            gap: 12px;
        }
        
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        .card-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .card-subtitle {
            font-size: 14px;
            color: var(--text-muted);
            margin-top: 4px;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 24px;
        }
        
        .info-item {
            padding: 12px 0;
        }
        
        .info-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .info-value {
            font-size: 16px;
            font-weight: 500;
            color: var(--text);
            line-height: 1.5;
        }
        
        .info-value-lg {
            font-size: 20px;
            font-weight: 600;
        }
        
        .status-badge {
            display: inline-flex;
            align-items: center;
            padding: 6px 12px;
            border-radius: 20px;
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
            background: rgba(107, 114, 128, 0.1);
            color: var(--text-muted);
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }
        
        .stat-card {
            background: linear-gradient(135deg, rgba(44, 95, 93, 0.02) 0%, rgba(58, 123, 120, 0.02) 100%);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            text-align: center;
            transition: transform 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-2px);
        }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--primary);
            font-family: 'Crimson Pro', serif;
            margin-bottom: 8px;
            line-height: 1;
        }
        
        .stat-label {
            font-size: 13px;
            color: var(--text-muted);
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .items-table-container {
            overflow-x: auto;
            margin-top: 20px;
        }
        
        .items-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }
        
        .items-table thead {
            background: rgba(44, 95, 93, 0.03);
        }
        
        .items-table th {
            padding: 16px 20px;
            text-align: left;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--border);
            white-space: nowrap;
        }
        
        .items-table td {
            padding: 16px 20px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
            color: var(--text);
        }
        
        .items-table tbody tr {
            transition: background-color 0.3s ease;
        }
        
        .items-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .items-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .item-name {
            font-weight: 600;
            color: var(--text);
        }
        
        .item-price {
            font-weight: 600;
            color: var(--primary);
        }
        
        .item-unit {
            background: rgba(44, 95, 93, 0.08);
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
            color: var(--primary);
            display: inline-block;
        }
        
        .item-low-stock {
            color: var(--warning);
            font-weight: 600;
        }
        
        .item-out-of-stock {
            color: var(--error);
            font-weight: 600;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-state-icon {
            font-size: 48px;
            margin-bottom: 16px;
            opacity: 0.3;
        }
        
        .empty-state-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 8px;
        }
        
        .empty-state-text {
            font-size: 14px;
            margin-bottom: 24px;
        }
        
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 24px;
            font-size: 15px;
            font-weight: 600;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.3s ease;
            font-family: 'DM Sans', sans-serif;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(44, 95, 93, 0.15);
        }
        
        .btn-secondary {
            background: var(--surface);
            color: var(--text);
            border: 2px solid var(--border);
        }
        
        .btn-secondary:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        .btn-text {
            white-space: nowrap;
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .header-actions {
                width: 100%;
                justify-content: flex-start;
            }
            
            .card {
                padding: 24px;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
        }
        
        @media (max-width: 480px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .items-table {
                min-width: 600px;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <%
                Map<String, Object> categoryDetails = (Map<String, Object>) request.getAttribute("categoryDetails");
                Map<String, Object> statistics = (Map<String, Object>) request.getAttribute("statistics");
                List<Item> items = (List<Item>) request.getAttribute("items");
                Category category = (Category) categoryDetails.get("category");
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                DecimalFormat df = new DecimalFormat("#,##0.00");
            %>
            
            <div class="content-container">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M9 18l6-6-6-6"/>
                    </svg>
                    <a href="${pageContext.request.contextPath}/categories">Categories</a>
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M9 18l6-6-6-6"/>
                    </svg>
                    <span><%= category.getCategoryName() %></span>
                </div>
                
                <div class="page-header">
                    <div class="page-title">
                        <h1><%= category.getCategoryName() %></h1>
                        <p>
                            <%= category.getDescription() != null && !category.getDescription().isEmpty() 
                                ? category.getDescription() 
                                : "Category contains various inventory items." %>
                        </p>
                    </div>
                    
                    <div class="header-actions">
                        <a href="${pageContext.request.contextPath}/categories/edit?id=<%= category.getCategoryID() %>" class="btn btn-primary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                    <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                                </svg>
                            </span>
                            <span class="btn-text">Edit Category</span>
                        </a>
                        
                        <a href="${pageContext.request.contextPath}/categories" class="btn btn-secondary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M19 12H5M12 19l-7-7 7-7"/>
                                </svg>
                            </span>
                            <span class="btn-text">Back to List</span>
                        </a>
                    </div>
                </div>
                
                <div class="card">
                    <div class="card-header">
                        <div>
                            <h2 class="card-title">Category Details</h2>
                            <p class="card-subtitle">Basic information about this category</p>
                        </div>
                    </div>
                    
                    <div class="info-grid">
                        <div class="info-item">
                            <div class="info-label">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/>
                                    <circle cx="12" cy="7" r="4"/>
                                </svg>
                                Category ID
                            </div>
                            <div class="info-value">#<%= category.getCategoryID() %></div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="12" cy="12" r="10"/>
                                    <path d="M12 8v4M12 16h.01"/>
                                </svg>
                                Status
                            </div>
                            <div class="info-value">
                                <span class="status-badge <%= category.isActive() ? "status-active" : "status-inactive" %>">
                                    <%= category.isActive() ? "Active" : "Inactive" %>
                                </span>
                            </div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <rect x="3" y="4" width="18" height="18" rx="2" ry="2"/>
                                    <line x1="16" y1="2" x2="16" y2="6"/>
                                    <line x1="8" y1="2" x2="8" y2="6"/>
                                    <line x1="3" y1="10" x2="21" y2="10"/>
                                </svg>
                                Created Date
                            </div>
                            <div class="info-value">
                                <%= category.getCreatedDate() != null ? dateFormat.format(category.getCreatedDate()) : "Not specified" %>
                            </div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 6L9 17l-5-5"/>
                                </svg>
                                Total Items
                            </div>
                            <div class="info-value info-value-lg">
                                <%= categoryDetails.get("itemCount") %> items
                            </div>
                        </div>
                    </div>
                </div>
                
                <% if (statistics != null && (boolean) statistics.get("success")) { %>
                <div class="card">
                    <div class="card-header">
                        <div>
                            <h2 class="card-title">Category Statistics</h2>
                            <p class="card-subtitle">Performance metrics for this category</p>
                        </div>
                    </div>
                    
                    <div class="stats-grid">
                        <div class="stat-card">
                            <div class="stat-value"><%= statistics.get("itemCount") %></div>
                            <div class="stat-label">Total Items</div>
                        </div>
                        
                        <div class="stat-card">
                            <div class="stat-value">$<%= df.format(statistics.get("averagePrice")) %></div>
                            <div class="stat-label">Average Price</div>
                        </div>
                        
                        <div class="stat-card">
                            <div class="stat-value"><%= statistics.get("totalStock") %></div>
                            <div class="stat-label">Total Stock</div>
                        </div>
                        
                <div class="stat-card">
    <div class="stat-value">
        ${statistics.totalStock * statistics.averagePrice}
    </div>
    <div class="stat-label">Total Value</div>
</div>

                    </div>
                </div>
                <% } %>
                
                <div class="card">
                    <div class="card-header">
                        <div>
                            <h2 class="card-title">Items in Category</h2>
                            <p class="card-subtitle">
                                <%= items != null ? items.size() : 0 %> 
                                <%= (items != null && items.size() == 1) ? "item" : "items" %> 
                                found
                            </p>
                        </div>
                    </div>
                    
                    <% if (items != null && !items.isEmpty()) { %>
                        <div class="items-table-container">
                            <table class="items-table">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Item Name</th>
                                        <th>Unit Price</th>
                                        <th>Unit</th>
                                        <th>Reorder Level</th>
                                        <th>Current Stock</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        for (Item item : items) { 
                                            String stockClass = "";
                                           
                                    %>
                                        <tr>
                                            <td>#<%= item.getItemID() %></td>
                                            <td>
                                                <div class="item-name">
                                                    <a href="${pageContext.request.contextPath}/items/view?id=<%= item.getItemID() %>" 
                                                       style="color: inherit; text-decoration: none;">
                                                        <%= item.getItemName() %>
                                                    </a>
                                                </div>
                                            </td>
                                            <td class="item-price">$<%= df.format(item.getUnitPrice()) %></td>
                                            <td>
                                                <span class="item-unit"><%= item.getUnit() %></span>
                                            </td>
                                            <td><%= item.getReorderLevel() %></td>
                                         
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1">
                                    <path d="M20 6H9l-7 7 7 7h11a2 2 0 002-2V8a2 2 0 00-2-2z"/>
                                    <line x1="12" y1="9" x2="12" y2="15"/>
                                    <line x1="9" y1="12" x2="15" y2="12"/>
                                </svg>
                            </div>
                            <div class="empty-state-title">No Items Found</div>
                            <div class="empty-state-text">
                                This category doesn't contain any items yet. Add items to this category to see them here.
                            </div>
                            <a href="${pageContext.request.contextPath}/items/add" class="btn btn-primary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <line x1="12" y1="5" x2="12" y2="19"/>
                                        <line x1="5" y1="12" x2="19" y2="12"/>
                                    </svg>
                                </span>
                                <span class="btn-text">Add New Item</span>
                            </a>
                        </div>
                    <% } %>
                </div>
                
                <div style="display: flex; gap: 12px; margin-top: 32px;">
                    <a href="${pageContext.request.contextPath}/categories" class="btn btn-secondary">
                        <span class="btn-icon">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M19 12H5M12 19l-7-7 7-7"/>
                            </svg>
                        </span>
                        <span class="btn-text">Back to Categories</span>
                    </a>
                </div>
            </div>
        </main>
    </div>
</body>
</html>