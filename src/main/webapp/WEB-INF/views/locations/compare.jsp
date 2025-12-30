<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, java.text.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Compare Locations - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2C5F5D;
            --primary-light: #3A7B78;
            --secondary: #D4A574;
            --accent: #E8956F;
            --background: #F8F6F3;
            --surface: #FFFFFF;
            --text: #1A1A1A;
            --text-muted: #6B7280;
            --border: #E5E7EB;
            --success: #059669;
            --warning: #F59E0B;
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
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--text-muted);
            font-size: 0.9rem;
            margin-bottom: 1.5rem;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }
        
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }
        
        .header h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            color: var(--primary);
            font-weight: 700;
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 12px;
            font-family: 'Manrope', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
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
        
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-bottom: 2rem;
        }
        
        .summary-card {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
        }
        
        .summary-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
            font-family: 'Literata', serif;
        }
        
        .summary-label {
            color: var(--text-muted);
            font-size: 0.9rem;
            margin-top: 0.25rem;
        }
        
        .card {
            background: var(--surface);
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            overflow: hidden;
            margin-bottom: 2rem;
        }
        
        .card-header {
            padding: 1.5rem 2rem;
            border-bottom: 1px solid var(--border);
        }
        
        .card-header h2 {
            font-family: 'Literata', serif;
            color: var(--primary);
            font-size: 1.5rem;
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        thead {
            background: var(--background);
        }
        
        th {
            padding: 1rem 1.5rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary);
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        td {
            padding: 1rem 1.5rem;
            border-bottom: 1px solid var(--border);
        }
        
        tbody tr:hover {
            background: var(--background);
        }
        
        .location-type {
            display: inline-block;
            padding: 0.35rem 0.75rem;
            border-radius: 8px;
            font-size: 0.85rem;
            font-weight: 600;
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
            width: 32px;
            height: 32px;
            border-radius: 50%;
            font-weight: 700;
            font-size: 0.9rem;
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
        
        .value-bar {
            height: 8px;
            background: var(--border);
            border-radius: 4px;
            overflow: hidden;
            margin-top: 0.5rem;
        }
        
        .value-fill {
            height: 100%;
            background: var(--primary);
            transition: width 1s ease;
        }
        
        .chart-container {
            padding: 2rem;
        }
        
        .bar-chart {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }
        
        .bar-item {
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .bar-label {
            min-width: 150px;
            font-weight: 600;
        }
        
        .bar-track {
            flex: 1;
            height: 40px;
            background: var(--border);
            border-radius: 8px;
            position: relative;
            overflow: hidden;
        }
        
        .bar-fill {
            height: 100%;
            background: var(--primary);
            display: flex;
            align-items: center;
            padding: 0 1rem;
            color: white;
            font-weight: 600;
            transition: width 1s ease;
        }
        
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
        }
        
        .empty-state-icon {
            font-size: 4rem;
            margin-bottom: 1rem;
        }
        
        .empty-state h3 {
            font-family: 'Literata', serif;
            color: var(--primary);
            margin-bottom: 0.5rem;
        }
        
        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }
            
            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .summary-grid {
                grid-template-columns: 1fr;
            }
            
            .bar-item {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .bar-label {
                min-width: auto;
            }
            
            .bar-track {
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <%
        List<Map<String, Object>> comparison = (List<Map<String, Object>>) request.getAttribute("comparison");
        DecimalFormat df = new DecimalFormat("#,##0.00");
        
        // Calculate totals
        int totalLocations = comparison != null ? comparison.size() : 0;
        int totalItems = 0;
        int totalUnits = 0;
        double totalValue = 0;
        double maxValue = 0;
        
        if (comparison != null) {
            for (Map<String, Object> loc : comparison) {
                totalItems += (Integer) loc.get("uniqueItems");
                totalUnits += (Integer) loc.get("totalUnits");
                double value = (Double) loc.get("totalValue");
                totalValue += value;
                if (value > maxValue) maxValue = value;
            }
        }
    %>
    
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>›</span>
                    <a href="${pageContext.request.contextPath}/locations">Locations</a>
                    <span>›</span>
                    <span>Compare</span>
                </div>
                
                <div class="header">
                    <h1>📊 Compare Locations</h1>
                    <a href="${pageContext.request.contextPath}/locations" class="btn btn-primary">
                        ← Back to Locations
                    </a>
                </div>
                
                <div class="summary-grid">
                    <div class="summary-card">
                        <div class="summary-value"><%= totalLocations %></div>
                        <div class="summary-label">Active Locations</div>
                    </div>
                    <div class="summary-card">
                        <div class="summary-value"><%= totalItems %></div>
                        <div class="summary-label">Total Items</div>
                    </div>
                    <div class="summary-card">
                        <div class="summary-value"><%= totalUnits %></div>
                        <div class="summary-label">Total Units</div>
                    </div>
                    <div class="summary-card">
                        <div class="summary-value">$<%= df.format(totalValue) %></div>
                        <div class="summary-label">Total Value</div>
                    </div>
                </div>
                
                <% if (comparison != null && !comparison.isEmpty()) { %>
                    <!-- Detailed Comparison Table -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Detailed Comparison</h2>
                        </div>
                        <div class="table-container">
                            <table>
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
                                            <strong><%= loc.get("locationName") %></strong>
                                            <div class="value-bar">
                                                <div class="value-fill" style="width: <%= maxValue > 0 ? (value / maxValue * 100) : 0 %>%"></div>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="location-type <%= typeClass %>">
                                                <%= locationType.replace("_", " ") %>
                                            </span>
                                        </td>
                                        <td><%= uniqueItems %></td>
                                        <td><%= units %></td>
                                        <td><strong>$<%= df.format(value) %></strong></td>
                                        <td>$<%= df.format(avgValue) %></td>
                                    </tr>
                                    <% 
                                        rank++;
                                    } 
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                    
                    <!-- Visual Bar Chart -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Inventory Value by Location</h2>
                        </div>
                        <div class="chart-container">
                            <div class="bar-chart">
                                <% for (Map<String, Object> loc : comparison) {
                                    double value = (Double) loc.get("totalValue");
                                    double percentage = maxValue > 0 ? (value / maxValue * 100) : 0;
                                %>
                                <div class="bar-item">
                                    <div class="bar-label"><%= loc.get("locationName") %></div>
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
                    
                    <!-- Items Distribution -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Items Distribution</h2>
                        </div>
                        <div class="chart-container">
                            <div class="bar-chart">
                                <% 
                                int maxItems = 0;
                                for (Map<String, Object> loc : comparison) {
                                    int items = (Integer) loc.get("uniqueItems");
                                    if (items > maxItems) maxItems = items;
                                }
                                
                                for (Map<String, Object> loc : comparison) {
                                    int items = (Integer) loc.get("uniqueItems");
                                    double percentage = maxItems > 0 ? (items / (double) maxItems * 100) : 0;
                                %>
                                <div class="bar-item">
                                    <div class="bar-label"><%= loc.get("locationName") %></div>
                                    <div class="bar-track">
                                        <div class="bar-fill" style="width: <%= percentage %>%; background: var(--secondary);">
                                            <%= items %> items
                                        </div>
                                    </div>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                <% } else { %>
                    <div class="card">
                        <div class="empty-state">
                            <div class="empty-state-icon">📊</div>
                            <h3>No Data to Compare</h3>
                            <p>There are no active locations with stock to compare.</p>
                        </div>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Animate bars on load
        window.addEventListener('load', function() {
            const fills = document.querySelectorAll('.bar-fill, .value-fill');
            fills.forEach(fill => {
                const width = fill.style.width;
                fill.style.width = '0%';
                setTimeout(() => {
                    fill.style.width = width;
                }, 100);
            });
        });
    </script>
</body>
</html>
