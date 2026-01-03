<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Stock Summary - Stock Management System</title>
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
        
        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }
        
        .stat-card-primary {
            border-top: 4px solid var(--primary);
        }
        
        .stat-card-secondary {
            border-top: 4px solid var(--secondary);
        }
        
        .stat-card-accent {
            border-top: 4px solid var(--accent);
        }
        
        .stat-card-info {
            border-top: 4px solid var(--info);
        }
        
        .stat-icon {
            width: 48px;
            height: 48px;
            background: rgba(44, 95, 93, 0.08);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 16px;
        }
        
        .stat-value {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
            font-weight: 500;
        }
        
        /* Metrics Grid */
        .metrics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .metric-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 20px;
        }
        
        .metric-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 16px;
        }
        
        .metric-icon {
            width: 36px;
            height: 36px;
            background: rgba(44, 95, 93, 0.08);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        
        .metric-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .metric-value {
            font-family: 'Crimson Pro', serif;
            font-size: 28px;
            font-weight: 600;
            color: var(--primary);
            margin-bottom: 4px;
        }
        
        .metric-subtitle {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        /* Table Styles */
        .data-table-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 32px;
        }
        
        .table-header {
            padding: 24px;
            border-bottom: 1px solid var(--border);
        }
        
        .table-header h3 {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .table-content {
            overflow-x: auto;
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .data-table th {
            padding: 16px 24px;
            text-align: left;
            font-size: 13px;
            font-weight: 600;
            color: var(--text);
            background: rgba(44, 95, 93, 0.03);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            white-space: nowrap;
        }
        
        .data-table td {
            padding: 16px 24px;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
        }
        
        .data-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        /* Progress Bar */
        .progress-container {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .progress-bar {
            flex: 1;
            height: 8px;
            background: var(--border);
            border-radius: 4px;
            overflow: hidden;
        }
        
        .progress-fill {
            height: 100%;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 4px;
        }
        
        .progress-percent {
            font-size: 12px;
            font-weight: 600;
            color: var(--text);
            min-width: 40px;
        }
        
        /* Location Info */
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 24px;
            padding: 24px;
        }
        
        .info-item {
            display: flex;
            flex-direction: column;
        }
        
        .info-label {
            font-size: 13px;
            font-weight: 500;
            color: var(--text-muted);
            margin-bottom: 4px;
        }
        
        .info-value {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
        }
        
        /* Status Badge */
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .status-active {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-inactive {
            background: rgba(107, 114, 128, 0.1);
            color: var(--text-muted);
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 64px 32px;
        }
        
        .empty-state-icon {
            width: 64px;
            height: 64px;
            background: rgba(44, 95, 93, 0.08);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
        }
        
        .empty-state-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .empty-state-text {
            font-size: 14px;
            color: var(--text-muted);
            max-width: 400px;
            margin: 0 auto;
        }
        
        @media (max-width: 768px) {
            .stats-grid,
            .metrics-grid {
                grid-template-columns: 1fr;
            }
            
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .data-table th,
            .data-table td {
                padding: 12px 16px;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
                padding: 16px;
            }
        }
    </style>
</head>
<body>
    <%
        Location location = (Location) request.getAttribute("location");
        Map<String, Object> stockSummary = (Map<String, Object>) request.getAttribute("stockSummary");
        List<Stock> stockList = (List<Stock>) request.getAttribute("stockList");
        
        if (location == null) {
            response.sendRedirect(request.getContextPath() + "/locations");
            return;
        }
        
        DecimalFormat df = new DecimalFormat("#,##0.00");
        DecimalFormat intFormat = new DecimalFormat("#,##0");
        SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
        
        // Extract summary data
        int uniqueItems = 0;
        int totalUnits = 0;
        double totalValue = 0;
        int totalBatches = 0;
        
        if (stockSummary != null && stockSummary.get("success") != null && (Boolean) stockSummary.get("success")) {
            uniqueItems = (Integer) stockSummary.get("uniqueItems");
            totalUnits = (Integer) stockSummary.get("totalUnits");
            totalValue = (Double) stockSummary.get("totalValue");
            totalBatches = (Integer) stockSummary.get("totalBatches");
        }
        
        double avgValuePerItem = uniqueItems > 0 ? totalValue / uniqueItems : 0;
        double avgUnitsPerItem = uniqueItems > 0 ? (double) totalUnits / uniqueItems : 0;
        double batchesPerItem = uniqueItems > 0 ? (double) totalBatches / uniqueItems : 0;
        double unitsPerBatch = totalBatches > 0 ? (double) totalUnits / totalBatches : 0;
    %>
    
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Stock Summary</h1>
                        <p>Detailed inventory analysis for <%= location.getLocationName() %></p>
                    </div>
                    <a href="${pageContext.request.contextPath}/locations/view?id=<%= location.getLocationID() %>" 
                       class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Location
                    </a>
                </div>
                
                <!-- Key Statistics -->
                <div class="stats-grid">
                    <div class="stat-card stat-card-primary">
                        <div class="stat-icon">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= intFormat.format(uniqueItems) %></div>
                        <div class="stat-label">Unique Items</div>
                    </div>
                    
                    <div class="stat-card stat-card-secondary">
                        <div class="stat-icon">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= intFormat.format(totalUnits) %></div>
                        <div class="stat-label">Total Units</div>
                    </div>
                    
                    <div class="stat-card stat-card-accent">
                        <div class="stat-icon">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="stat-value">$<%= df.format(totalValue) %></div>
                        <div class="stat-label">Total Value</div>
                    </div>
                    
                    <div class="stat-card stat-card-info">
                        <div class="stat-icon">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= intFormat.format(totalBatches) %></div>
                        <div class="stat-label">Total Batches</div>
                    </div>
                </div>
                
                <!-- Calculated Metrics -->
                <div class="data-table-container">
                    <div class="table-header">
                        <h3>Calculated Metrics</h3>
                    </div>
                    <div class="metrics-grid" style="padding: 24px;">
                        <div class="metric-card">
                            <div class="metric-header">
                                <div class="metric-icon">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                    </svg>
                                </div>
                                <div class="metric-title">Average Value per Item</div>
                            </div>
                            <div class="metric-value">$<%= df.format(avgValuePerItem) %></div>
                            <div class="metric-subtitle">Total value divided by unique items</div>
                        </div>
                        
                        <div class="metric-card">
                            <div class="metric-header">
                                <div class="metric-icon">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"/>
                                    </svg>
                                </div>
                                <div class="metric-title">Average Units per Item</div>
                            </div>
                            <div class="metric-value"><%= df.format(avgUnitsPerItem) %></div>
                            <div class="metric-subtitle">Total units divided by unique items</div>
                        </div>
                        
                        <div class="metric-card">
                            <div class="metric-header">
                                <div class="metric-icon">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"/>
                                    </svg>
                                </div>
                                <div class="metric-title">Batches per Item</div>
                            </div>
                            <div class="metric-value"><%= df.format(batchesPerItem) %></div>
                            <div class="metric-subtitle">Average batch diversity</div>
                        </div>
                        
                        <div class="metric-card">
                            <div class="metric-header">
                                <div class="metric-icon">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 6V4m0 2a2 2 0 100 4m0-4a2 2 0 110 4m-6 8a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4m6 6v10m6-2a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4"/>
                                    </svg>
                                </div>
                                <div class="metric-title">Units per Batch</div>
                            </div>
                            <div class="metric-value"><%= df.format(unitsPerBatch) %></div>
                            <div class="metric-subtitle">Average batch size</div>
                        </div>
                    </div>
                </div>
                
                <!-- Detailed Stock Breakdown -->
                <div class="data-table-container">
                    <div class="table-header">
                        <h3>Detailed Stock Breakdown</h3>
                    </div>
                    
                    <% if (stockList != null && !stockList.isEmpty()) { %>
                        <div class="table-content">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Stock ID</th>
                                        <th>Item</th>
                                        <th>Batch</th>
                                        <th>Quantity</th>
                                        <th>Percentage</th>
                                        <th>Last Updated</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Stock stock : stockList) { 
                                        double percentOfTotal = totalUnits > 0 ? (stock.getQuantity() / (double) totalUnits * 100) : 0;
                                    %>
                                    <tr>
                                        <td><strong>#<%= stock.getStockID() %></strong></td>
                                        <td>Item #<%= stock.getItemID() %></td>
                                        <td>Batch #<%= stock.getBatchID() %></td>
                                        <td>
                                            <div class="progress-container">
                                                <span><%= stock.getQuantity() %> units</span>
                                                <div class="progress-bar">
                                                    <div class="progress-fill" style="width: <%= Math.min(percentOfTotal, 100) %>%"></div>
                                                </div>
                                                <span class="progress-percent"><%= df.format(percentOfTotal) %>%</span>
                                            </div>
                                        </td>
                                        <td><%= df.format(percentOfTotal) %>%</td>
                                        <td><%= stock.getLastUpdated() != null ? sdf.format(stock.getLastUpdated()) : "N/A" %></td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                                </svg>
                            </div>
                            <div class="empty-state-title">No Stock Data</div>
                            <div class="empty-state-text">This location currently has no stock items.</div>
                        </div>
                    <% } %>
                </div>
                
                <!-- Location Information -->
                <div class="data-table-container">
                    <div class="table-header">
                        <h3>Location Information</h3>
                    </div>
                    <div class="info-grid">
                        <div class="info-item">
                            <div class="info-label">Location Name</div>
                            <div class="info-value"><%= location.getLocationName() %></div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Location Type</div>
                            <div class="info-value">
                                <%= location.getLocationType() != null ? 
                                    location.getLocationType().replace("_", " ") : "Not Specified" %>
                            </div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Status</div>
                            <div class="info-value">
                                <span class="status-badge <%= location.isActive() ? "status-active" : "status-inactive" %>">
                                    <%= location.isActive() ? "Active" : "Inactive" %>
                                </span>
                            </div>
                        </div>
                        
                        <div class="info-item">
                            <div class="info-label">Created Date</div>
                            <div class="info-value">
                                <%= location.getCreatedDate() != null ? sdf.format(location.getCreatedDate()) : "N/A" %>
                            </div>
                        </div>
                        
                        <% if (location.getLocationType() != null && !location.getLocationType().isEmpty()) { %>
                        <div class="info-item" style="grid-column: 1 / -1;">
                            <div class="info-label">Description</div>
                            <div class="info-value"><%= location.getLocationType() %></div>
                        </div>
                        <% } %>
                    </div>
                </div>
                
                <!-- Export Options -->
                <div style="display: flex; justify-content: flex-end; gap: 12px; margin-top: 32px;">
                    <a href="#" class="btn btn-secondary" onclick="window.print()">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M6 9V2h12v7M6 18H4a2 2 0 01-2-2v-5a2 2 0 012-2h16a2 2 0 012 2v5a2 2 0 01-2 2h-2"/>
                            <path d="M6 14h12v8H6z"/>
                        </svg>
                        Print Summary
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/locations/stock-summary/export?id=<%= location.getLocationID() %>" 
                       class="btn btn-primary">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4M7 10l5 5 5-5M12 15V3"/>
                        </svg>
                        Export as PDF
                    </a>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Print functionality
        document.addEventListener('keydown', function(e) {
            if ((e.ctrlKey || e.metaKey) && e.key === 'p') {
                e.preventDefault();
                window.print();
            }
        });
        
        // Data visualization - could be enhanced with charts
        document.addEventListener('DOMContentLoaded', function() {
            // Example: Add interactivity to progress bars
            const progressContainers = document.querySelectorAll('.progress-container');
            progressContainers.forEach(container => {
                container.addEventListener('mouseenter', function() {
                    const progressBar = this.querySelector('.progress-bar');
                    progressBar.style.transform = 'scaleY(1.2)';
                });
                
                container.addEventListener('mouseleave', function() {
                    const progressBar = this.querySelector('.progress-bar');
                    progressBar.style.transform = 'scaleY(1)';
                });
            });
            
            // Add loading animation for progress bars on initial load
            const progressFills = document.querySelectorAll('.progress-fill');
            progressFills.forEach(fill => {
                const originalWidth = fill.style.width;
                fill.style.width = '0%';
                
                setTimeout(() => {
                    fill.style.transition = 'width 1s ease-in-out';
                    fill.style.width = originalWidth;
                }, 100);
            });
        });
        
        // Tooltip functionality for progress bars
        const tooltip = document.createElement('div');
        tooltip.className = 'tooltip';
        tooltip.style.cssText = `
            position: absolute;
            background: var(--text);
            color: var(--surface);
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            pointer-events: none;
            opacity: 0;
            transition: opacity 0.2s;
            z-index: 1000;
        `;
        document.body.appendChild(tooltip);
        
        document.querySelectorAll('.progress-bar').forEach(bar => {
            bar.addEventListener('mousemove', function(e) {
                const rect = this.getBoundingClientRect();
                const percentage = ((e.clientX - rect.left) / rect.width * 100).toFixed(1);
                const quantity = this.closest('tr').querySelector('td:nth-child(4) span').textContent;
                
                tooltip.textContent = `${percentage}% of ${quantity}`;
                tooltip.style.left = (e.clientX + 10) + 'px';
                tooltip.style.top = (e.clientY - 30) + 'px';
                tooltip.style.opacity = '1';
            });
            
            bar.addEventListener('mouseleave', function() {
                tooltip.style.opacity = '0';
            });
        });
    </script>
</body>
</html>