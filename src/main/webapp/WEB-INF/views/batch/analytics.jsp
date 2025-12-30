<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> expirationSummary = (Map<String, Object>) request.getAttribute("expirationSummary");
    Map<String, Object> expiring7Days = (Map<String, Object>) request.getAttribute("expiring7Days");
    Map<String, Object> expiring30Days = (Map<String, Object>) request.getAttribute("expiring30Days");
    Map<String, Object> expiring90Days = (Map<String, Object>) request.getAttribute("expiring90Days");
    Map<String, Object> expired = (Map<String, Object>) request.getAttribute("expired");
    
    int totalBatches = expirationSummary != null ? (Integer) expirationSummary.get("totalBatches") : 0;
    int expiredCount = expirationSummary != null ? (Integer) expirationSummary.get("expired") : 0;
    int expiring7DaysCount = expirationSummary != null ? (Integer) expirationSummary.get("expiring7Days") : 0;
    int expiring30DaysCount = expirationSummary != null ? (Integer) expirationSummary.get("expiring30Days") : 0;
    int expiring90DaysCount = expirationSummary != null ? (Integer) expirationSummary.get("expiring90Days") : 0;
    double expiredValue = expirationSummary != null ? (Double) expirationSummary.get("expiredStockValue") : 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Batch Analytics - PharmStock</title>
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

        .content-wrapper {
            padding: 2rem;
            max-width: 1400px;
            margin: 0 auto;
        }

        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 0.5rem;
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

        .page-title {
            font-family: 'Literata', serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
        }

        .page-subtitle {
            color: var(--text-muted);
            margin-top: 0.25rem;
        }

        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            cursor: pointer;
            border: none;
            transition: all 0.2s ease;
            font-size: 0.875rem;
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

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
        }

        .stat-card.total::before {
            background: var(--primary);
        }

        .stat-card.critical::before {
            background: var(--error);
        }

        .stat-card.warning::before {
            background: var(--warning);
        }

        .stat-card.attention::before {
            background: #EAB308;
        }

        .stat-card.expired::before {
            background: var(--error);
        }

        .stat-icon {
            font-size: 2rem;
            margin-bottom: 0.5rem;
        }

        .stat-value {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--primary-dark);
        }

        .stat-label {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-top: 0.25rem;
        }

        .chart-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .chart-card {
            background: var(--surface);
            padding: 2rem;
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        .chart-title {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 1.5rem;
        }

        .chart-bar {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1rem;
            padding: 1rem;
            background: var(--background);
            border-radius: 8px;
        }

        .chart-label {
            min-width: 120px;
            font-weight: 600;
            font-size: 0.875rem;
        }

        .chart-bar-container {
            flex: 1;
            height: 30px;
            background: var(--border);
            border-radius: 4px;
            position: relative;
            overflow: hidden;
        }

        .chart-bar-fill {
            height: 100%;
            border-radius: 4px;
            transition: width 0.5s ease;
            display: flex;
            align-items: center;
            padding-left: 0.5rem;
            color: white;
            font-weight: 600;
            font-size: 0.875rem;
        }

        .chart-value {
            min-width: 60px;
            text-align: right;
            font-weight: 600;
        }

        .alert {
            padding: 1rem 1.5rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            border-left: 4px solid var(--warning);
            color: var(--warning);
        }

        .info-card {
            background: var(--surface);
            padding: 2rem;
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        .info-section {
            margin-bottom: 1.5rem;
        }

        .info-section:last-child {
            margin-bottom: 0;
        }

        .section-title {
            font-size: 1rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.75rem;
        }

        .info-list {
            list-style: none;
            padding: 0;
        }

        .info-list li {
            padding: 0.5rem 0;
            border-bottom: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
        }

        .info-list li:last-child {
            border-bottom: none;
        }

        @media (max-width: 968px) {
            .chart-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }

            .content-wrapper {
                padding: 1rem;
            }

            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .chart-bar {
                flex-direction: column;
                align-items: stretch;
            }

            .chart-label {
                min-width: unset;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content-wrapper">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>/</span>
                    <a href="${pageContext.request.contextPath}/batches">Batches</a>
                    <span>/</span>
                    <span>Analytics</span>
                </div>

                <div class="page-header">
                    <div>
                        <h1 class="page-title">Batch Expiration Analytics</h1>
                        <p class="page-subtitle">Monitor expiration trends and inventory health</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                        ← Back to Batches
                    </a>
                </div>

                <% if (expiredCount > 0 || expiring7DaysCount > 0) { %>
                    <div class="alert alert-warning">
                        <span>⚠️</span>
                        <span>
                            <% if (expiredCount > 0) { %>
                                <strong>Alert:</strong> <%= expiredCount %> expired batch(es) requiring immediate disposal.
                            <% } %>
                            <% if (expiring7DaysCount > 0) { %>
                                <%= expiredCount > 0 ? " Additionally, " : "" %><strong><%= expiring7DaysCount %></strong> batch(es) expiring in the next 7 days.
                            <% } %>
                        </span>
                    </div>
                <% } %>

                <div class="stats-grid">
                    <div class="stat-card total">
                        <div class="stat-icon">📦</div>
                        <div class="stat-value"><%= totalBatches %></div>
                        <div class="stat-label">Total Batches</div>
                    </div>

                    <div class="stat-card critical">
                        <div class="stat-icon">🚨</div>
                        <div class="stat-value" style="color: var(--error);"><%= expiring7DaysCount %></div>
                        <div class="stat-label">Critical (7 Days)</div>
                    </div>

                    <div class="stat-card warning">
                        <div class="stat-icon">⚠️</div>
                        <div class="stat-value" style="color: var(--warning);"><%= expiring30DaysCount %></div>
                        <div class="stat-label">Warning (30 Days)</div>
                    </div>

                    <div class="stat-card attention">
                        <div class="stat-icon">⏰</div>
                        <div class="stat-value" style="color: #EAB308;"><%= expiring90DaysCount %></div>
                        <div class="stat-label">Attention (90 Days)</div>
                    </div>

                    <div class="stat-card expired">
                        <div class="stat-icon">🗑️</div>
                        <div class="stat-value" style="color: var(--error);"><%= expiredCount %></div>
                        <div class="stat-label">Expired Batches</div>
                    </div>

                    <div class="stat-card">
                        <div class="stat-icon">💰</div>
                        <div class="stat-value" style="font-size: 1.75rem; color: var(--error);">$<%= String.format("%.2f", expiredValue) %></div>
                        <div class="stat-label">Expired Stock Value</div>
                    </div>
                </div>

                <div class="chart-grid">
                    <div class="chart-card">
                        <h3 class="chart-title">Expiration Timeline</h3>
                        
                        <div class="chart-bar">
                            <div class="chart-label" style="color: var(--error);">Expired</div>
                            <div class="chart-bar-container">
                                <div class="chart-bar-fill" 
                                     style="width: <%= totalBatches > 0 ? (expiredCount * 100.0 / totalBatches) : 0 %>%; background: var(--error);">
                                    <% if (expiredCount > 0) { %><%= expiredCount %><% } %>
                                </div>
                            </div>
                            <div class="chart-value"><%= expiredCount %></div>
                        </div>

                        <div class="chart-bar">
                            <div class="chart-label" style="color: var(--error);">Next 7 Days</div>
                            <div class="chart-bar-container">
                                <div class="chart-bar-fill" 
                                     style="width: <%= totalBatches > 0 ? (expiring7DaysCount * 100.0 / totalBatches) : 0 %>%; background: var(--error);">
                                    <% if (expiring7DaysCount > 0) { %><%= expiring7DaysCount %><% } %>
                                </div>
                            </div>
                            <div class="chart-value"><%= expiring7DaysCount %></div>
                        </div>

                        <div class="chart-bar">
                            <div class="chart-label" style="color: var(--warning);">Next 30 Days</div>
                            <div class="chart-bar-container">
                                <div class="chart-bar-fill" 
                                     style="width: <%= totalBatches > 0 ? (expiring30DaysCount * 100.0 / totalBatches) : 0 %>%; background: var(--warning);">
                                    <% if (expiring30DaysCount > 0) { %><%= expiring30DaysCount %><% } %>
                                </div>
                            </div>
                            <div class="chart-value"><%= expiring30DaysCount %></div>
                        </div>

                        <div class="chart-bar">
                            <div class="chart-label" style="color: #EAB308;">Next 90 Days</div>
                            <div class="chart-bar-container">
                                <div class="chart-bar-fill" 
                                     style="width: <%= totalBatches > 0 ? (expiring90DaysCount * 100.0 / totalBatches) : 0 %>%; background: #EAB308;">
                                    <% if (expiring90DaysCount > 0) { %><%= expiring90DaysCount %><% } %>
                                </div>
                            </div>
                            <div class="chart-value"><%= expiring90DaysCount %></div>
                        </div>

                        <div class="chart-bar">
                            <div class="chart-label" style="color: var(--success);">Good (>90 Days)</div>
                            <div class="chart-bar-container">
                                <div class="chart-bar-fill" 
                                     style="width: <%= totalBatches > 0 ? ((totalBatches - expiredCount - expiring90DaysCount) * 100.0 / totalBatches) : 0 %>%; background: var(--success);">
                                    <% int goodBatches = totalBatches - expiredCount - expiring90DaysCount; %>
                                    <% if (goodBatches > 0) { %><%= goodBatches %><% } %>
                                </div>
                            </div>
                            <div class="chart-value"><%= totalBatches - expiredCount - expiring90DaysCount %></div>
                        </div>
                    </div>

                    <div class="chart-card">
                        <h3 class="chart-title">Batch Health Summary</h3>
                        
                        <div style="margin-bottom: 2rem;">
                            <%
                            int healthyBatches = totalBatches - expiredCount - expiring90DaysCount;
                            int healthPercentage = totalBatches > 0 ? (int)((healthyBatches * 100.0) / totalBatches) : 0;
                            int riskPercentage = totalBatches > 0 ? (int)(((expiring90DaysCount + expiredCount) * 100.0) / totalBatches) : 0;
                            
                            String healthStatus = "";
                            String healthColor = "";
                            if (healthPercentage >= 80) {
                                healthStatus = "Excellent";
                                healthColor = "var(--success)";
                            } else if (healthPercentage >= 60) {
                                healthStatus = "Good";
                                healthColor = "#EAB308";
                            } else if (healthPercentage >= 40) {
                                healthStatus = "Fair";
                                healthColor = "var(--warning)";
                            } else {
                                healthStatus = "Poor";
                                healthColor = "var(--error)";
                            }
                            %>
                            
                            <div style="text-align: center; margin-bottom: 1rem;">
                                <div style="font-size: 3rem; font-weight: 700; color: <%= healthColor %>;">
                                    <%= healthPercentage %>%
                                </div>
                                <div style="font-size: 1.25rem; font-weight: 600; color: var(--text-muted);">
                                    <%= healthStatus %> Health
                                </div>
                            </div>

                            <div style="background: var(--background); padding: 1rem; border-radius: 8px;">
                                <div style="display: flex; justify-content: space-between; margin-bottom: 0.5rem;">
                                    <span style="color: var(--success); font-weight: 600;">✓ Healthy</span>
                                    <span style="font-weight: 600;"><%= healthyBatches %> batches (<%= healthPercentage %>%)</span>
                                </div>
                                <div style="display: flex; justify-content: space-between;">
                                    <span style="color: var(--error); font-weight: 600;">⚠ At Risk</span>
                                    <span style="font-weight: 600;"><%= expiring90DaysCount + expiredCount %> batches (<%= riskPercentage %>%)</span>
                                </div>
                            </div>
                        </div>

                        <div class="info-section">
                            <div class="section-title">Quick Actions</div>
                            <div style="display: flex; flex-direction: column; gap: 0.75rem;">
                                <a href="${pageContext.request.contextPath}/batches/expiring?days=7" 
                                   class="btn btn-primary" style="justify-content: center;">
                                    View Critical Batches
                                </a>
                                <a href="${pageContext.request.contextPath}/batches/expired" 
                                   class="btn btn-primary" style="background: var(--error); justify-content: center;">
                                    View Expired Batches
                                </a>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="info-card">
                    <h3 class="chart-title">Key Insights & Recommendations</h3>
                    
                    <div class="info-section">
                        <div class="section-title">📊 Current Status</div>
                        <ul class="info-list">
                            <li>
                                <span>Total Active Batches</span>
                                <strong><%= totalBatches %></strong>
                            </li>
                            <li>
                                <span>Batches Requiring Attention</span>
                                <strong style="color: <%= (expiring90DaysCount + expiredCount) > 0 ? "var(--error)" : "var(--success)" %>;">
                                    <%= expiring90DaysCount + expiredCount %>
                                </strong>
                            </li>
                            <li>
                                <span>Inventory Health Score</span>
                                <strong style="color: <%= healthColor %>;"><%= healthPercentage %>%</strong>
                            </li>
                        </ul>
                    </div>

                    <div class="info-section">
                        <div class="section-title">💡 Recommendations</div>
                        <ul style="line-height: 1.8; color: var(--text-muted); margin-left: 1.5rem;">
                            <% if (expiredCount > 0) { %>
                                <li style="color: var(--error); font-weight: 600;">
                                    <strong>URGENT:</strong> Process <%= expiredCount %> expired batch(es) for disposal immediately
                                </li>
                            <% } %>
                            <% if (expiring7DaysCount > 0) { %>
                                <li style="color: var(--error); font-weight: 600;">
                                    Plan for <%= expiring7DaysCount %> batch(es) expiring within 7 days
                                </li>
                            <% } %>
                            <% if (expiring30DaysCount > 5) { %>
                                <li style="color: var(--warning);">
                                    Review ordering patterns - <%= expiring30DaysCount %> batches expiring in 30 days
                                </li>
                            <% } %>
                            <% if (healthPercentage < 70) { %>
                                <li style="color: var(--warning);">
                                    Inventory health below optimal - implement FEFO (First Expire, First Out) system
                                </li>
                            <% } %>
                            <% if (healthPercentage >= 80) { %>
                                <li style="color: var(--success);">
                                    ✓ Excellent inventory management - maintain current practices
                                </li>
                            <% } %>
                            <li>Conduct regular expiration audits weekly</li>
                            <li>Train staff on proper stock rotation procedures</li>
                            <li>Set up automated alerts for batches approaching expiration</li>
                        </ul>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
