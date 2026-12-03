<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Item, model.Category, java.util.Map, java.text.DecimalFormat, java.text.SimpleDateFormat, java.util.Date" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Détails Produit - KeclaSARL Yaoundé Jouvence</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-header {
            margin-bottom: 32px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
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
        }
        
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
            font-size: 14px;
            padding: 8px 16px;
            border-radius: 8px;
            transition: all 0.3s ease;
        }
        
        .back-link:hover {
            background: rgba(44, 95, 93, 0.06);
        }
        
        .header-actions {
            display: flex;
            gap: 12px;
        }
        
        /* Badge styles */
        .badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .badge-active {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .badge-inactive {
            background: rgba(107, 114, 128, 0.1);
            color: var(--text-muted);
        }
        
        /* Card styles */
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
            margin-bottom: 24px;
        }
        
        .card-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        /* Information grid */
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 24px;
        }
        
        .info-item {
            min-width: 0;
        }
        
        .info-label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        
        .info-value {
            font-size: 16px;
            font-weight: 500;
            color: var(--text);
            line-height: 1.5;
        }
        
        .info-value-sub {
            font-size: 14px;
            color: var(--text-muted);
            margin-top: 4px;
        }
        
        /* Stats grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 2px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            text-align: center;
            transition: all 0.3s ease;
            position: relative;
        }
        
        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08);
        }
        
        .stat-card.alert {
            border-color: var(--warning);
            background: rgba(245, 158, 11, 0.03);
        }
        
        .stat-card.danger {
            border-color: var(--error);
            background: rgba(220, 38, 38, 0.03);
        }
        
        .stat-card.success {
            border-color: var(--success);
            background: rgba(5, 150, 105, 0.03);
        }
        
        .stat-value {
            font-family: 'Crimson Pro', serif;
            font-size: 36px;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 8px;
            line-height: 1;
        }
        
        .stat-card.alert .stat-value {
            color: var(--warning);
        }
        
        .stat-card.danger .stat-value {
            color: var(--error);
        }
        
        .stat-card.success .stat-value {
            color: var(--success);
        }
        
        .stat-label {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        
        .stat-note {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 8px;
            font-weight: 500;
        }
        
        .stat-warning {
            font-size: 13px;
            font-weight: 600;
            color: var(--error);
            margin-top: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
        }
        
        .stat-warning.warning {
            color: var(--warning);
        }
        
        /* Description card */
        .description-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
        }
        
        .description-content {
            line-height: 1.8;
            color: var(--text);
            font-size: 15px;
        }
        
        /* Quick actions */
        .quick-actions {
            display: flex;
            gap: 12px;
            margin-top: 32px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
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
        
        .btn-warning {
            background: linear-gradient(135deg, var(--warning) 0%, #fbbf24 100%);
            color: white;
        }
        
        .btn-warning:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(245, 158, 11, 0.15);
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        @media (max-width: 768px) {
            .content-container {
                padding: 0 16px;
            }
            
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .header-actions {
                width: 100%;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .quick-actions {
                flex-direction: column;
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
                Map<String, Object> itemDetails = (Map<String, Object>) request.getAttribute("itemDetails");
                Item item = (Item) itemDetails.get("item");
                Category category = (Category) itemDetails.get("category");
                int currentStock = (int) itemDetails.get("currentStock");
                int reorderLevel = (int) itemDetails.get("reorderLevel");
                boolean isBelowReorder = (boolean) itemDetails.get("isBelowReorderLevel");
                DecimalFormat df = new DecimalFormat("#,##0.00");
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMMM dd, yyyy");
                SimpleDateFormat timeFormat = new SimpleDateFormat("hh:mm a");
            %>
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1><%= item.getItemName() %></h1>
                        <p>Item ID: #<%= item.getItemID() %> • <%= category != null ? category.getCategoryName() : "Uncategorized" %></p>
                    </div>
                    <div class="header-actions">
                        <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" class="btn btn-primary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                    <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                                </svg>
                            </span>
                            <span>Edit Item</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/batches/add?itemID=<%= item.getItemID() %>" class="btn btn-warning">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 6v6m0 0v6m0-6h6m-6 0H6"/>
                                </svg>
                            </span>
                            <span>Add Batch</span>
                        </a>
                    </div>
                </div>
                
                <div class="back-link">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <a href="${pageContext.request.contextPath}/items">Back to Items</a>
                </div>
                
                <!-- Stock Status Card -->
                <div class="card">
                    <h2 class="card-title">Stock Status</h2>
                    <div class="stats-grid">
                        <div class="stat-card <%= currentStock == 0 ? "danger" : (isBelowReorder ? "alert" : "success") %>">
                            <div class="stat-value"><%= currentStock %></div>
                            <div class="stat-label">Current Stock</div>
                            <div class="stat-note">in <%= item.getUnit() %></div>
                            <% if (currentStock == 0) { %>
                                <div class="stat-warning">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/>
                                        <path d="M12 9v4m0 4h.01"/>
                                    </svg>
                                    Out of Stock
                                </div>
                            <% } else if (isBelowReorder) { %>
                                <div class="stat-warning warning">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/>
                                        <path d="M12 9v4m0 4h.01"/>
                                    </svg>
                                    Below Reorder Level
                                </div>
                            <% } else { %>
                                <div class="stat-note">Stock level is sufficient</div>
                            <% } %>
                        </div>
                        
                        <div class="stat-card">
                            <div class="stat-value"><%= reorderLevel %></div>
                            <div class="stat-label">Reorder Level</div>
                            <div class="stat-note">Minimum stock required</div>
                        </div>
                        
                        <div class="stat-card">
                            <div class="stat-value"><%= df.format(currentStock * item.getUnitPrice()) %> FCFA</div>
                            <div class="stat-label">Total Value</div>
                            <div class="stat-note">Current stock value</div>
                        </div>
                        
                        <div class="stat-card">
                            <div class="stat-value">
                                <% if (currentStock == 0) { %>
                                    0%
                                <% } else if (reorderLevel == 0) { %>
                                    100%
                                <% } else { %>
                                    <%= (int)((currentStock / (double)reorderLevel) * 100) %>%
                                <% } %>
                            </div>
                            <div class="stat-label">Stock Ratio</div>
                            <div class="stat-note">
                                <% if (currentStock == 0) { %>
                                    Reorder immediately
                                <% } else if (isBelowReorder) { %>
                                    Consider reordering
                                <% } else { %>
                                    Within safe limits
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Item Information Card -->
                <div class="card">
                    <h2 class="card-title">Item Details</h2>
                    <div class="info-grid">
                        <div class="info-item">
                            <div class="info-label">Item ID</div>
                            <div class="info-value">#<%= item.getItemID() %></div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Category</div>
                            <div class="info-value"><%= category != null ? category.getCategoryName() : "Uncategorized" %></div>
                            <% if (category != null && category.getDescription() != null && !category.getDescription().isEmpty()) { %>
                                <div class="info-value-sub"><%= category.getDescription() %></div>
                            <% } %>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Barcode / SKU</div>
                            <div class="info-value"><%= item.getBarcode() != null && !item.getBarcode().isEmpty() ? item.getBarcode() : "Not assigned" %></div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Unit of Measure</div>
                            <div class="info-value"><%= item.getUnit() %></div>
                            <div class="info-value-sub">Base measurement unit</div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Unit Price</div>
                            <div class="info-value"><%= df.format(item.getUnitPrice()) %> FCFA</div>
                            <div class="info-value-sub">Price per <%= item.getUnit() %></div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Status</div>
                            <div class="info-value">
                                <span class="badge <%= item.isActive() ? "badge-active" : "badge-inactive" %>">
                                    <%= item.isActive() ? "Active" : "Inactive" %>
                                </span>
                            </div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Created Date</div>
                            <div class="info-value">
                                <%= item.getCreatedDate() != null ? dateFormat.format(item.getCreatedDate()) : "N/A" %>
                                <% if (item.getCreatedDate() != null) { %>
                                    <div class="info-value-sub"><%= timeFormat.format(item.getCreatedDate()) %></div>
                                <% } %>
                            </div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Last Updated</div>
                            <div class="info-value">
                                <%
                                    // This would normally come from your database
                                    // For now, showing the created date if no lastUpdated field exists
                                    String lastUpdated = item.getCreatedDate() != null ? 
                                        dateFormat.format(item.getCreatedDate()) : "N/A";
                                %>
                                <%= lastUpdated %>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Description Card -->
                <% if (item.getDescription() != null && !item.getDescription().trim().isEmpty()) { %>
                    <div class="description-card">
                        <h2 class="card-title">Description</h2>
                        <div class="description-content">
                            <%= item.getDescription().replace("\n", "<br>") %>
                        </div>
                    </div>
                <% } %>
                
                <!-- Quick Actions -->
                <div class="quick-actions">
                    <a href="${pageContext.request.contextPath}/items" class="btn btn-secondary">
                        <span class="btn-icon">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M19 12H5M12 19l-7-7 7-7"/>
                            </svg>
                        </span>
                        <span>Back to Items</span>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/batches/by-items?itemID=<%= item.getItemID() %>" class="btn btn-secondary">
                        <span class="btn-icon">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/>
                            </svg>
                        </span>
                        <span>View Batches</span>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/stock/movements/add?itemID=<%= item.getItemID() %>" class="btn btn-secondary">
                        <span class="btn-icon">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M8 7h12m0 0l-4-4m4 4l-4 4m0 6H4m0 0l4 4m-4-4l4-4"/>
                            </svg>
                        </span>
                        <span>Record Movement</span>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/items/edit?id=<%= item.getItemID() %>" class="btn btn-primary">
                        <span class="btn-icon">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                            </svg>
                        </span>
                        <span>Edit Item</span>
                    </a>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Add stock level indicator animation
        document.addEventListener('DOMContentLoaded', function() {
            const stockCards = document.querySelectorAll('.stat-card');
            stockCards.forEach(card => {
                card.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateY(-4px)';
                    this.style.boxShadow = '0 12px 32px rgba(0, 0, 0, 0.12)';
                });
                
                card.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateY(0)';
                    this.style.boxShadow = '';
                });
            });
            
            // Stock level progress indicator (visual enhancement)
            const stockRatio = <%= currentStock == 0 ? 0 : (reorderLevel == 0 ? 100 : (currentStock / (double)reorderLevel) * 100) %>;
            const ratioCard = document.querySelector('.stat-card:last-child .stat-value');
            
            if (ratioCard) {
                let color;
                if (stockRatio === 0) {
                    color = 'var(--error)';
                } else if (stockRatio < 100) {
                    color = 'var(--warning)';
                } else {
                    color = 'var(--success)';
                }
                ratioCard.style.color = color;
            }
        });
        
        // Print functionality
        function printItemDetails() {
            const printContent = document.querySelector('.content-container').innerHTML;
            const originalContent = document.body.innerHTML;
            const currentDate = new Date();
            const currentDateString = currentDate.toLocaleDateString();
            const currentTimeString = currentDate.toLocaleTimeString();
            
            document.body.innerHTML = `
                <!DOCTYPE html>
                <html>
                <head>
                    <title>Item Details - <%= item.getItemName() %></title>
                    <style>
                        body { font-family: 'DM Sans', sans-serif; padding: 20px; }
                        .print-header { text-align: center; margin-bottom: 30px; border-bottom: 2px solid #333; padding-bottom: 20px; }
                        .print-header h1 { margin: 0; font-size: 24px; }
                        .print-section { margin-bottom: 20px; }
                        .print-section h2 { font-size: 18px; border-bottom: 1px solid #ccc; padding-bottom: 10px; }
                        .info-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; margin-top: 15px; }
                        .info-item { margin-bottom: 10px; }
                        .info-label { font-weight: bold; font-size: 12px; color: #666; }
                        .info-value { font-size: 14px; }
                        .no-print { display: none; }
                        @media print {
                            body { padding: 0; margin: 0; }
                            .no-print { display: none !important; }
                        }
                    </style>
                </head>
                <body>
                    <div class="print-header">
                        <h1><%= item.getItemName() %></h1>
                        <p>Printed on ${currentDateString} at ${currentTimeString}</p>
                    </div>
                    <div class="print-content">
                        ${printContent}
                    </div>
                    <div class="no-print" style="margin-top: 20px; text-align: center;">
                        <button onclick="window.print()" style="padding: 10px 20px; background: #2C5F5D; color: white; border: none; border-radius: 5px; cursor: pointer;">Print</button>
                        <button onclick="window.close()" style="padding: 10px 20px; background: #666; color: white; border: none; border-radius: 5px; cursor: pointer; margin-left: 10px;">Close</button>
                    </div>
                </body>
                </html>
            `;
            
            // Wait for the content to be rendered before printing
            setTimeout(function() {
                window.print();
                // After printing, restore original content
                document.body.innerHTML = originalContent;
                window.location.reload();
            }, 100);
        }
    </script>
</body>
</html>