<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Compare Locations - Stock Management System</title>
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
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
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
        }
        
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
            margin-bottom: 32px;
            overflow: hidden;
        }
        
        .card-header {
            padding: 24px 32px;
            border-bottom: 1px solid var(--border);
        }
        
        .card-header h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }
        
        .card-body {
            padding: 0;
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        .data-table th {
            text-align: left;
            padding: 16px 24px;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            background: rgba(44, 95, 93, 0.03);
            border-bottom: 2px solid var(--border);
            white-space: nowrap;
        }
        
        .data-table td {
            padding: 16px 24px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }
        
        .data-table tbody tr:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .data-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .location-type-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .type-warehouse {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .type-store {
            background: rgba(212, 165, 116, 0.1);
            color: var(--secondary);
        }
        
        .type-pharmacy {
            background: rgba(232, 149, 111, 0.1);
            color: var(--accent);
        }
        
        .ranking-badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 28px;
            height: 28px;
            border-radius: 50%;
            font-weight: 600;
            font-size: 13px;
        }
        
        .rank-1 {
            background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%);
            color: white;
        }
        
        .rank-2 {
            background: linear-gradient(135deg, #C0C0C0 0%, #808080 100%);
            color: white;
        }
        
        .rank-3 {
            background: linear-gradient(135deg, #CD7F32 0%, #8B4513 100%);
            color: white;
        }
        
        .rank-other {
            background: var(--border);
            color: var(--text-muted);
        }
        
        .value-bar-container {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .value-bar {
            flex: 1;
            height: 8px;
            background: var(--border);
            border-radius: 4px;
            overflow: hidden;
        }
        
        .value-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--primary) 0%, var(--primary-light) 100%);
            transition: width 0.8s ease;
        }
        
        .chart-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 24px;
            margin-top: 32px;
        }
        
        .chart-card {
            padding: 24px;
        }
        
        .chart-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 20px;
        }
        
        .bar-chart {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .bar-item {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .bar-label {
            width: 180px;
            font-size: 14px;
            font-weight: 500;
            color: var(--text);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .bar-track {
            flex: 1;
            height: 32px;
            background: var(--border);
            border-radius: 8px;
            position: relative;
            overflow: hidden;
        }
        
        .bar-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--primary) 0%, var(--primary-light) 100%);
            display: flex;
            align-items: center;
            padding: 0 16px;
            color: white;
            font-size: 13px;
            font-weight: 600;
            transition: width 1s ease;
        }
        
        .bar-fill-secondary {
            background: linear-gradient(90deg, var(--secondary) 0%, var(--accent) 100%);
        }
        
        .empty-state {
            text-align: center;
            padding: 64px 32px;
        }
        
        .empty-state-icon {
            width: 64px;
            height: 64px;
            margin: 0 auto 20px;
            background: rgba(44, 95, 93, 0.05);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .empty-state h3 {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .empty-state p {
            color: var(--text-muted);
            margin-bottom: 24px;
            max-width: 400px;
            margin-left: auto;
            margin-right: auto;
        }
        
        .comparison-filters {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 32px;
        }
        
        .filters-header {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 20px;
        }
        
        .filter-options {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
        }
        
        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        
        .filter-label {
            font-size: 14px;
            font-weight: 500;
            color: var(--text);
        }
        
        .filter-select {
            padding: 10px 14px;
            border: 2px solid var(--border);
            border-radius: 10px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: var(--surface);
            color: var(--text);
            outline: none;
            transition: all 0.3s ease;
        }
        
        .filter-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .chart-grid {
                grid-template-columns: 1fr;
            }
            
            .bar-item {
                flex-direction: column;
                align-items: flex-start;
                gap: 8px;
            }
            
            .bar-label {
                width: 100%;
            }
            
            .bar-track {
                width: 100%;
            }
            
            .data-table th,
            .data-table td {
                padding: 12px 16px;
            }
        }
    </style>
</head>
<body>
    <%
        List<Map<String, Object>> comparison = (List<Map<String, Object>>) request.getAttribute("comparison");
        List<String> locationTypes = (List<String>) request.getAttribute("locationTypes");
        String selectedType = (String) request.getAttribute("selectedType");
        DecimalFormat df = new DecimalFormat("#,##0.00");
        
        // Calculate totals
        int totalLocations = comparison != null ? comparison.size() : 0;
        int totalItems = 0;
        int totalUnits = 0;
        double totalValue = 0;
        double maxValue = 0;
        int maxItems = 0;
        
        if (comparison != null && !comparison.isEmpty()) {
            for (Map<String, Object> loc : comparison) {
                totalItems += (Integer) loc.get("uniqueItems");
                totalUnits += (Integer) loc.get("totalUnits");
                double value = (Double) loc.get("totalValue");
                totalValue += value;
                if (value > maxValue) maxValue = value;
                
                int items = (Integer) loc.get("uniqueItems");
                if (items > maxItems) maxItems = items;
            }
        }
    %>
    
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Location Comparison</h1>
                        <p>Compare inventory across different locations</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/locations" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Locations
                    </a>
                </div>
                
                <div class="comparison-filters">
                    <div class="filters-header">Filter Locations</div>
                    <form method="get" action="${pageContext.request.contextPath}/locations/compare" class="filter-options">
                        <div class="filter-group">
                            <label class="filter-label">Location Type</label>
                            <select name="type" class="filter-select" onchange="this.form.submit()">
                                <option value="">All Types</option>
                                <% if (locationTypes != null) {
                                    for (String type : locationTypes) { %>
                                        <option value="<%= type %>" <%= type.equals(selectedType) ? "selected" : "" %>>
                                            <%= type.replace("_", " ") %>
                                        </option>
                                    <% }
                                } %>
                            </select>
                        </div>
                    </form>
                </div>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value"><%= totalLocations %></div>
                        <div class="stat-label">Active Locations</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= totalItems %></div>
                        <div class="stat-label">Total Items</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= totalUnits %></div>
                        <div class="stat-label">Total Units</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value">$<%= df.format(totalValue) %></div>
                        <div class="stat-label">Total Inventory Value</div>
                    </div>
                </div>
                
                <% if (comparison != null && !comparison.isEmpty()) { %>
                    <!-- Detailed Comparison Table -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Location Comparison Details</h2>
                        </div>
                        <div class="card-body">
                            <div class="table-container">
                                <table class="data-table">
                                    <thead>
                                        <tr>
                                            <th>Rank</th>
                                            <th>Location</th>
                                            <th>Type</th>
                                            <th>Unique Items</th>
                                            <th>Total Units</th>
                                            <th>Inventory Value</th>
                                            <th>Avg. Value per Item</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% 
                                        int rank = 1;
                                        for (Map<String, Object> loc : comparison) {
                                            String locationName = (String) loc.get("locationName");
                                            String locationType = (String) loc.get("locationType");
                                            String typeClass = "";
                                            
                                            switch (locationType.toUpperCase()) {
                                                case "WAREHOUSE": typeClass = "type-warehouse"; break;
                                                case "STORE": typeClass = "type-store"; break;
                                                case "PHARMACY": typeClass = "type-pharmacy"; break;
                                                default: typeClass = "type-warehouse";
                                            }
                                            
                                            int uniqueItems = (Integer) loc.get("uniqueItems");
                                            int units = (Integer) loc.get("totalUnits");
                                            double value = (Double) loc.get("totalValue");
                                            double avgValue = uniqueItems > 0 ? value / uniqueItems : 0;
                                            double percentage = maxValue > 0 ? (value / maxValue * 100) : 0;
                                            
                                            String rankClass = "";
                                            if (rank == 1) rankClass = "rank-1";
                                            else if (rank == 2) rankClass = "rank-2";
                                            else if (rank == 3) rankClass = "rank-3";
                                            else rankClass = "rank-other";
                                        %>
                                        <tr>
                                            <td>
                                                <span class="ranking-badge <%= rankClass %>"><%= rank %></span>
                                            </td>
                                            <td>
                                                <div style="margin-bottom: 8px;">
                                                    <strong><%= locationName %></strong>
                                                </div>
                                                <div class="value-bar-container">
                                                    <div style="font-size: 12px; color: var(--text-muted); min-width: 40px;">
                                                        <%= Math.round(percentage) %>%
                                                    </div>
                                                    <div class="value-bar">
                                                        <div class="value-fill" style="width: <%= percentage %>%"></div>
                                                    </div>
                                                </div>
                                            </td>
                                            <td>
                                                <span class="location-type-badge <%= typeClass %>">
                                                    <%= locationType.replace("_", " ") %>
                                                </span>
                                            </td>
                                            <td><strong><%= uniqueItems %></strong></td>
                                            <td><strong><%= units %></strong></td>
                                            <td>
                                                <div style="font-weight: 600; color: var(--primary);">
                                                    $<%= df.format(value) %>
                                                </div>
                                            </td>
                                            <td>
                                                <div style="color: var(--text-muted);">
                                                    $<%= df.format(avgValue) %>
                                                </div>
                                            </td>
                                        </tr>
                                        <% 
                                            rank++;
                                        } 
                                        %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Visualization Charts -->
                    <div class="chart-grid">
                        <!-- Inventory Value Chart -->
                        <div class="card">
                            <div class="chart-card">
                                <div class="chart-title">Inventory Value by Location</div>
                                <div class="bar-chart">
                                    <% for (Map<String, Object> loc : comparison) {
                                        String locationName = (String) loc.get("locationName");
                                        double value = (Double) loc.get("totalValue");
                                        double percentage = maxValue > 0 ? (value / maxValue * 100) : 0;
                                    %>
                                    <div class="bar-item">
                                        <div class="bar-label"><%= locationName %></div>
                                        <div class="bar-track">
                                            <div class="bar-fill" style="width: <%= percentage %>%">
                                                $<%= df.format(value) %>
                                            </div>
                                        </div>
                                    </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Items Distribution Chart -->
                        <div class="card">
                            <div class="chart-card">
                                <div class="chart-title">Items Distribution by Location</div>
                                <div class="bar-chart">
                                    <% for (Map<String, Object> loc : comparison) {
                                        String locationName = (String) loc.get("locationName");
                                        int items = (Integer) loc.get("uniqueItems");
                                        double percentage = maxItems > 0 ? (items / (double) maxItems * 100) : 0;
                                    %>
                                    <div class="bar-item">
                                        <div class="bar-label"><%= locationName %></div>
                                        <div class="bar-track">
                                            <div class="bar-fill bar-fill-secondary" style="width: <%= percentage %>%">
                                                <%= items %> items
                                            </div>
                                        </div>
                                    </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                <% } else { %>
                    <!-- Empty State -->
                    <div class="card">
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M9 19c-5 1.5-5-2.5-7-3m14 6v-3.87a3.37 3.37 0 00-.94-2.61c3.14-.35 6.44-1.54 6.44-7A5.44 5.44 0 0020 4.77 5.07 5.07 0 0019.91 1S18.73.65 16 2.48a13.38 13.38 0 00-7 0C6.27.65 5.09 1 5.09 1A5.07 5.07 0 005 4.77a5.44 5.44 0 00-1.5 3.78c0 5.42 3.3 6.61 6.44 7A3.37 3.37 0 009 18.13V22"/>
                                </svg>
                            </div>
                            <h3>No Data to Compare</h3>
                            <p>
                                <% if (selectedType != null && !selectedType.isEmpty()) { %>
                                    No locations of type "<%= selectedType.replace("_", " ") %>" found with stock data.
                                <% } else { %>
                                    There are no active locations with stock data to compare. Please add inventory to locations first.
                                <% } %>
                            </p>
                            <a href="${pageContext.request.contextPath}/locations" class="btn btn-primary" style="text-decoration: none;">
                                <span>View Locations</span>
                            </a>
                        </div>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Animate bars on page load
        document.addEventListener('DOMContentLoaded', function() {
            const bars = document.querySelectorAll('.value-fill, .bar-fill');
            bars.forEach(bar => {
                const originalWidth = bar.style.width;
                bar.style.width = '0%';
                
                setTimeout(() => {
                    bar.style.width = originalWidth;
                }, 100);
            });
            
            // Sort functionality
            const sortTable = (columnIndex, isNumeric) => {
                const table = document.querySelector('.data-table');
                const tbody = table.querySelector('tbody');
                const rows = Array.from(tbody.querySelectorAll('tr'));
                const isAscending = table.dataset.sortDirection !== 'asc';
                
                rows.sort((a, b) => {
                    const aVal = a.cells[columnIndex].textContent.trim();
                    const bVal = b.cells[columnIndex].textContent.trim();
                    
                    let comparison = 0;
                    if (isNumeric) {
                        const aNum = parseFloat(aVal.replace(/[^0-9.-]+/g, ''));
                        const bNum = parseFloat(bVal.replace(/[^0-9.-]+/g, ''));
                        comparison = isAscending ? aNum - bNum : bNum - aNum;
                    } else {
                        comparison = isAscending 
                            ? aVal.localeCompare(bVal)
                            : bVal.localeCompare(aVal);
                    }
                    
                    return comparison;
                });
                
                // Reorder rows
                rows.forEach(row => tbody.appendChild(row));
                table.dataset.sortDirection = isAscending ? 'asc' : 'desc';
                
                // Update rank badges
                updateRankBadges();
            };
            
            // Update rank badges based on current sort
            function updateRankBadges() {
                const rows = document.querySelectorAll('.data-table tbody tr');
                rows.forEach((row, index) => {
                    const rankBadge = row.querySelector('.ranking-badge');
                    const rank = index + 1;
                    
                    // Update rank number
                    rankBadge.textContent = rank;
                    
                    // Update rank class
                    rankBadge.className = 'ranking-badge';
                    if (rank === 1) rankBadge.classList.add('rank-1');
                    else if (rank === 2) rankBadge.classList.add('rank-2');
                    else if (rank === 3) rankBadge.classList.add('rank-3');
                    else rankBadge.classList.add('rank-other');
                });
            }
            
            // Make table headers clickable for sorting
            const headers = document.querySelectorAll('.data-table th');
            headers.forEach((header, index) => {
                header.style.cursor = 'pointer';
                header.addEventListener('click', () => {
                    const isNumeric = index >= 3; // Columns 3+ are numeric
                    sortTable(index, isNumeric);
                });
            });
        });
        
        // Export functionality
        function exportToCSV() {
            const rows = document.querySelectorAll('.data-table tr');
            const csv = [];
            
            rows.forEach(row => {
                const rowData = [];
                const cells = row.querySelectorAll('th, td');
                
                cells.forEach(cell => {
                    // Get text content, removing any icons or badges
                    let text = cell.textContent.trim();
                    
                    // Remove percentage from location name cell
                    if (cell.querySelector('.value-bar-container')) {
                        text = cell.querySelector('strong').textContent.trim();
                    }
                    
                    rowData.push(`"${text}"`);
                });
                
                csv.push(rowData.join(','));
            });
            
            const csvContent = csv.join('\n');
            const blob = new Blob([csvContent], { type: 'text/csv' });
            const url = window.URL.createObjectURL(blob);
            const a = document.createElement('a');
            
            a.href = url;
            a.download = 'location-comparison.csv';
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
            window.URL.revokeObjectURL(url);
        }
        
        // Add export button to page
        document.addEventListener('DOMContentLoaded', function() {
            const header = document.querySelector('.card-header');
            if (header) {
                const exportBtn = document.createElement('button');
                exportBtn.className = 'btn btn-primary';
                exportBtn.style.marginLeft = 'auto';
                exportBtn.style.marginTop = '16px';
                exportBtn.innerHTML = `
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4M7 10l5 5 5-5M12 15V3"/>
                    </svg>
                    <span>Export CSV</span>
                `;
                exportBtn.onclick = exportToCSV;
                
                const headerContent = document.createElement('div');
                headerContent.style.display = 'flex';
                headerContent.style.alignItems = 'center';
                headerContent.style.justifyContent = 'space-between';
                headerContent.style.flexWrap = 'wrap';
                headerContent.style.gap = '16px';
                
                const title = header.querySelector('h2');
                headerContent.appendChild(title.cloneNode(true));
                headerContent.appendChild(exportBtn);
                
                header.innerHTML = '';
                header.appendChild(headerContent);
            }
        });
    </script>
</body>
</html>