<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.util.Map, java.util.List, java.text.NumberFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Top Suppliers - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .top-suppliers-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 32px;
        }
        
        .date-filter {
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
        }
        
        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        
        .filter-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .filter-input, .filter-select {
            padding: 10px 14px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: white;
        }
        
        .summary-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .summary-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            text-align: center;
        }
        
        .summary-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 8px;
            font-family: 'Crimson Pro', serif;
        }
        
        .summary-label {
            font-size: 14px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-weight: 600;
        }
        
        .leaderboard {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 24px;
        }
        
        .leaderboard-header {
            padding: 24px 28px;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .leaderboard-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
        }
        
        .leaderboard-list {
            padding: 0;
        }
        
        .leaderboard-item {
            display: flex;
            align-items: center;
            padding: 24px 28px;
            border-bottom: 1px solid var(--border);
        }
        
        .leaderboard-item:last-child {
            border-bottom: none;
        }
        
        .leaderboard-item:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .rank {
            font-size: 24px;
            font-weight: 700;
            color: var(--primary);
            min-width: 60px;
            font-family: 'Crimson Pro', serif;
        }
        
        .rank-1 { color: #FFD700; }
        .rank-2 { color: #C0C0C0; }
        .rank-3 { color: #CD7F32; }
        
        .supplier-info {
            flex-grow: 1;
        }
        
        .supplier-name {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .supplier-contact {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .supplier-stats {
            display: flex;
            gap: 32px;
            align-items: center;
        }
        
        .stat {
            text-align: center;
        }
        
        .stat-value {
            font-size: 18px;
            font-weight: 700;
            color: var(--text);
        }
        
        .stat-label {
            font-size: 12px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        
        .rating-display {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .rating-stars {
            color: var(--warning);
        }
        
        .rating-value {
            font-weight: 600;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .action-buttons {
            display: flex;
            gap: 8px;
            margin-top: 16px;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="top-suppliers-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Top Suppliers</h1>
                        <p>Leading suppliers by purchase volume and performance</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-secondary">
                        Back to Suppliers
                    </a>
                </div>
                
                <div class="date-filter">
                    <form method="get" action="${pageContext.request.contextPath}/suppliers/top-suppliers" class="filter-form">
                        <div class="filter-group">
                            <label class="filter-label">Start Date</label>
                            <input type="date" name="startDate" class="filter-input" 
                                   value="${param.startDate}">
                        </div>
                        
                        <div class="filter-group">
                            <label class="filter-label">End Date</label>
                            <input type="date" name="endDate" class="filter-input" 
                                   value="${param.endDate}">
                        </div>
                      <div class="filter-group">
    <label class="filter-label">Top N</label>
    <select name="limit" class="filter-select">
        <c:forEach var="option" items="5,10,15,20">
            <option value="${option}" 
                <c:if test="${param.limit == option or (param.limit == null and option == '10')}">
                    selected
                </c:if>
            >Top ${option}</option>
        </c:forEach>
    </select>
</div>
                        
                        <button type="submit" class="btn btn-primary">Apply Filters</button>
                        <a href="${pageContext.request.contextPath}/suppliers/top-suppliers" class="btn btn-secondary">
                            Reset
                        </a>
                    </form>
                </div>
                
                <%
                    Map<String, Object> topSuppliersData = (Map<String, Object>) request.getAttribute("topSuppliersData");
                    List<Map<String, Object>> topSuppliers = null;
                    int limit = request.getParameter("limit") != null ? Integer.parseInt(request.getParameter("limit")) : 10;
                    
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    NumberFormat numberFormat = NumberFormat.getInstance();
                    numberFormat.setMaximumFractionDigits(1);
                    
                    if (topSuppliersData != null && (Boolean) topSuppliersData.get("success")) {
                        topSuppliers = (List<Map<String, Object>>) topSuppliersData.get("topSuppliers");
                    }
                    
                    double totalRevenue = 0;
                    double avgRating = 0;
                    
                    if (topSuppliers != null && !topSuppliers.isEmpty()) {
                        for (Map<String, Object> supplier : topSuppliers) {
                            totalRevenue += (Double) supplier.get("totalPurchase");
                            avgRating += (Double) supplier.get("rating");
                        }
                        avgRating /= topSuppliers.size();
                    }
                %>
                
                <div class="summary-cards">
                    <div class="summary-card">
                        <div class="summary-value"><%= topSuppliers != null ? topSuppliers.size() : 0 %></div>
                        <div class="summary-label">Suppliers Ranked</div>
                    </div>
                    
                    <div class="summary-card">
                        <div class="summary-value"><%= currencyFormat.format(totalRevenue) %></div>
                        <div class="summary-label">Total Purchase Amount</div>
                    </div>
                    
                    <div class="summary-card">
                        <div class="summary-value"><%= numberFormat.format(avgRating) %>/5.0</div>
                        <div class="summary-label">Average Rating</div>
                    </div>
                    
                    <div class="summary-card">
                        <div class="summary-value">
                            <%= topSuppliers != null && topSuppliers.size() > 0 ? 
                                currencyFormat.format((Double) topSuppliers.get(0).get("totalPurchase")) : "$0.00" %>
                        </div>
                        <div class="summary-label">Top Supplier Value</div>
                    </div>
                </div>
                
                <div class="leaderboard">
                    <div class="leaderboard-header">
                        <h2 class="leaderboard-title">Supplier Leaderboard</h2>
                        <div style="font-size: 13px; color: var(--text-muted);">
                            Ranked by total purchase amount
                        </div>
                    </div>
                    
                    <% if (topSuppliers != null && !topSuppliers.isEmpty()) { %>
                        <div class="leaderboard-list">
                            <% for (int i = 0; i < topSuppliers.size(); i++) { 
                                Map<String, Object> supplier = topSuppliers.get(i);
                                double rating = (Double) supplier.get("rating");
                                
                                String stars = "";
                                for (int j = 1; j <= 5; j++) {
                                    if (j <= Math.floor(rating)) {
                                        stars += "★";
                                    } else if (j == Math.ceil(rating) && rating % 1 >= 0.5) {
                                        stars += "½";
                                    } else {
                                        stars += "☆";
                                    }
                                }
                                
                                String rankClass = "";
                                if (i == 0) rankClass = "rank-1";
                                else if (i == 1) rankClass = "rank-2";
                                else if (i == 2) rankClass = "rank-3";
                            %>
                                <div class="leaderboard-item">
                                    <div class="rank <%= rankClass %>"><%= i + 1 %></div>
                                    <div class="supplier-info">
                                        <div class="supplier-name"><%= supplier.get("supplierName") %></div>
                                        <div class="supplier-contact"><%= supplier.get("contactPerson") %></div>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/suppliers/view?id=<%= supplier.get("supplierID") %>" 
                                               class="btn-small btn-view">View Details</a>
                                        </div>
                                    </div>
                                    <div class="supplier-stats">
                                        <div class="stat">
                                            <div class="stat-value"><%= supplier.get("orderCount") %></div>
                                            <div class="stat-label">Orders</div>
                                        </div>
                                        <div class="stat">
                                            <div class="stat-value"><%= currencyFormat.format((Double) supplier.get("totalPurchase")) %></div>
                                            <div class="stat-label">Total</div>
                                        </div>
                                        <div class="rating-display">
                                            <div class="rating-stars"><%= stars %></div>
                                            <div class="rating-value"><%= numberFormat.format(rating) %></div>
                                        </div>
                                    </div>
                                </div>
                            <% } %>
                        </div>
                    <% } else { %>
                        <div class="empty-state">
                            <h3>No Supplier Data Available</h3>
                            <p>No supplier data found for the selected date range. Try adjusting your filters.</p>
                        </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
</body>
</html>