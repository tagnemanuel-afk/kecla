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
    double atRiskValue = expirationSummary != null ? (Double) expirationSummary.get("atRiskStockValue") : 0.0;
    
    // Calculate health metrics
    int healthyBatches = Math.max(0, totalBatches - expiredCount - expiring90DaysCount);
    int healthPercentage = totalBatches > 0 ? (int)((healthyBatches * 100.0) / totalBatches) : 0;
    int riskPercentage = totalBatches > 0 ? (int)(((expiring90DaysCount + expiredCount) * 100.0) / totalBatches) : 0;
    
    String healthStatus = "";
    String healthColor = "";
    if (healthPercentage >= 85) {
        healthStatus = "Excellent";
        healthColor = "var(--success)";
    } else if (healthPercentage >= 70) {
        healthStatus = "Good";
        healthColor = "var(--success)";
    } else if (healthPercentage >= 50) {
        healthStatus = "Fair";
        healthColor = "var(--warning)";
    } else if (healthPercentage >= 30) {
        healthStatus = "Concerning";
        healthColor = "var(--warning)";
    } else {
        healthStatus = "Critical";
        healthColor = "var(--error)";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Batch Analytics - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1400px;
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
            grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 24px;
            position: relative;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08);
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
        }
        
        .stat-total::before { background: var(--primary); }
        .stat-critical::before { background: var(--error); }
        .stat-warning::before { background: var(--warning); }
        .stat-attention::before { background: #EAB308; }
        .stat-expired::before { background: var(--error); }
        .stat-value-card::before { background: var(--text-muted); }
        
        .stat-icon {
            margin-bottom: 12px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            background: rgba(44, 95, 93, 0.08);
            border-radius: 10px;
        }
        
        .stat-value {
            font-size: 32px;
            font-weight: 700;
            line-height: 1;
            margin-bottom: 4px;
        }
        
        .stat-label {
            font-size: 13px;
            color: var(--text-muted);
            margin-bottom: 4px;
        }
        
        .stat-change {
            font-size: 12px;
            font-weight: 500;
        }
        
        .stat-change.positive { color: var(--success); }
        .stat-change.negative { color: var(--error); }
        
        .alert {
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 12px;
            border: 1px solid transparent;
        }
        
        .alert:before {
            content: '';
            display: block;
            width: 20px;
            height: 20px;
            background-size: contain;
            background-repeat: no-repeat;
            flex-shrink: 0;
        }
        
        .alert-warning {
            background: rgba(245, 158, 11, 0.05);
            color: var(--warning);
            border-color: rgba(245, 158, 11, 0.2);
        }
        
        .alert-warning:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23F59E0B"><path fill-rule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.05);
            color: var(--error);
            border-color: rgba(220, 38, 38, 0.2);
        }
        
        .alert-error:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23DC2626"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>');
        }
        
        .chart-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 24px;
            margin-bottom: 32px;
        }
        
        .chart-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }
        
        .chart-header {
            margin-bottom: 24px;
        }
        
        .chart-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .chart-subtitle {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .chart-bar-group {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .chart-bar {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        
        .chart-bar-label {
            width: 120px;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .chart-bar-container {
            flex: 1;
            height: 32px;
            background: rgba(0, 0, 0, 0.04);
            border-radius: 8px;
            overflow: hidden;
            position: relative;
        }
        
        .chart-bar-fill {
            height: 100%;
            min-width: 32px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            padding: 0 12px;
            color: white;
            font-size: 13px;
            font-weight: 600;
            transition: width 1s ease-out;
        }
        
        .chart-bar-value {
            width: 60px;
            text-align: right;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .health-card {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
        }
        
        .health-score {
            font-size: 48px;
            font-weight: 700;
            line-height: 1;
            margin-bottom: 8px;
        }
        
        .health-status {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 16px;
        }
        
        .health-metrics {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
            width: 100%;
        }
        
        .health-metric {
            background: rgba(44, 95, 93, 0.04);
            border-radius: 10px;
            padding: 12px;
            text-align: center;
        }
        
        .health-metric-value {
            font-size: 20px;
            font-weight: 700;
            margin-bottom: 4px;
        }
        
        .health-metric-label {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .action-buttons {
            display: grid;
            grid-template-columns: 1fr;
            gap: 12px;
            margin-top: 24px;
            width: 100%;
        }
        
        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 12px 16px;
            font-size: 14px;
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
        
        .btn-danger {
            background: linear-gradient(135deg, var(--error) 0%, #ef4444 100%);
            color: white;
        }
        
        .btn-danger:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 12px rgba(220, 38, 38, 0.15);
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        .insights-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            margin-bottom: 32px;
        }
        
        .insights-header {
            margin-bottom: 24px;
        }
        
        .insights-title {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .insights-subtitle {
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .insights-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 24px;
        }
        
        .insight-section {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
        }
        
        .insight-section-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 16px;
            padding-bottom: 8px;
            border-bottom: 1px solid var(--border);
        }
        
        .insight-list {
            list-style: none;
            margin: 0;
            padding: 0;
        }
        
        .insight-list li {
            padding: 8px 0;
            border-bottom: 1px solid rgba(0, 0, 0, 0.04);
            font-size: 14px;
            color: var(--text);
        }
        
        .insight-list li:last-child {
            border-bottom: none;
        }
        
        .insight-list li.urgent {
            color: var(--error);
            font-weight: 600;
        }
        
        .insight-list li.warning {
            color: var(--warning);
            font-weight: 600;
        }
        
        .insight-list li.success {
            color: var(--success);
            font-weight: 600;
        }
        
        .insight-metric {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 8px;
        }
        
        .insight-metric-value {
            font-size: 24px;
            font-weight: 700;
            min-width: 60px;
        }
        
        .insight-metric-label {
            font-size: 13px;
            color: var(--text-muted);
        }
        
        @media (max-width: 1200px) {
            .chart-grid {
                grid-template-columns: 1fr;
            }
        }
        
        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: 1fr 1fr;
            }
            
            .chart-grid {
                gap: 16px;
            }
            
            .chart-card {
                padding: 20px;
            }
            
            .chart-bar {
                flex-direction: column;
                align-items: stretch;
                gap: 8px;
            }
            
            .chart-bar-label {
                width: 100%;
            }
            
            .chart-bar-value {
                width: 100%;
                text-align: left;
            }
            
            .insights-grid {
                grid-template-columns: 1fr;
            }
            
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
        }
        
        @media (max-width: 480px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Batch Analytics</h1>
                        <p>Monitor expiration trends and inventory health metrics</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Batches
                    </a>
                </div>
                
                <% if (expiredCount > 0 || expiring7DaysCount > 0) { %>
<div class="alert ${expiredCount > 0 ? 'alert-error' : 'alert-warning'}">
                        <span>
                            <strong>Attention Required:</strong> 
                            <% if (expiredCount > 0) { %>
                                <%= expiredCount %> batch(es) have expired requiring immediate disposal.
                            <% } %>
                            <% if (expiring7DaysCount > 0) { %>
                                <%= expiredCount > 0 ? " Additionally, " : "" %><%= expiring7DaysCount %> batch(es) are expiring within 7 days.
                            <% } %>
                        </span>
                    </div>
                <% } %>
                
                <div class="stats-grid">
                    <div class="stat-card stat-total">
                        <div class="stat-icon">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                            </svg>
                        </div>
                        <div class="stat-value"><%= totalBatches %></div>
                        <div class="stat-label">Total Batches</div>
                        <div class="stat-change positive">Active inventory</div>
                    </div>
                    
                    <div class="stat-card stat-critical">
                        <div class="stat-icon">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L4.732 16.5c-.77.833.192 2.5 1.732 2.5z"/>
                            </svg>
                        </div>
                        <div class="stat-value" style="color: var(--error);"><%= expiring7DaysCount %></div>
                        <div class="stat-label">Critical (7 Days)</div>
                        <div class="stat-change negative">Immediate action needed</div>
                    </div>
                    
                    <div class="stat-card stat-warning">
                        <div class="stat-icon">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="stat-value" style="color: var(--warning);"><%= expiring30DaysCount %></div>
                        <div class="stat-label">Warning (30 Days)</div>
                        <div class="stat-change">Monitor closely</div>
                    </div>
                    
                    <div class="stat-card stat-attention">
                        <div class="stat-icon">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="stat-value" style="color: #EAB308;"><%= expiring90DaysCount %></div>
                        <div class="stat-label">Attention (90 Days)</div>
                        <div class="stat-change">Plan ahead</div>
                    </div>
                    
                    <div class="stat-card stat-expired">
                        <div class="stat-icon">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                            </svg>
                        </div>
                        <div class="stat-value" style="color: var(--error);"><%= expiredCount %></div>
                        <div class="stat-label">Expired</div>
                        <div class="stat-change negative">Dispose immediately</div>
                    </div>
                    
                    <div class="stat-card stat-value-card">
                        <div class="stat-icon">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>
                        <div class="stat-value" style="font-size: 24px; color: var(--error);">$<%= String.format("%.2f", expiredValue) %></div>
                        <div class="stat-label">Expired Stock Value</div>
                        <div class="stat-change negative">Total loss</div>
                    </div>
                </div>
                
                <div class="chart-grid">
                    <div class="chart-card">
                        <div class="chart-header">
                            <h3 class="chart-title">Expiration Timeline Distribution</h3>
                            <p class="chart-subtitle">Visual overview of batch expiration status across inventory</p>
                        </div>
                        
                        <div class="chart-bar-group">
                            <div class="chart-bar">
                                <div class="chart-bar-label" style="color: var(--error);">Expired</div>
                                <div class="chart-bar-container">
                                    <div class="chart-bar-fill" 
                                         id="expiredBar"
                                         style="background: var(--error);">
                                    </div>
                                </div>
                                <div class="chart-bar-value"><%= expiredCount %></div>
                            </div>
                            
                            <div class="chart-bar">
                                <div class="chart-bar-label" style="color: var(--error);">Critical (7 Days)</div>
                                <div class="chart-bar-container">
                                    <div class="chart-bar-fill" 
                                         id="criticalBar"
                                         style="background: var(--error);">
                                    </div>
                                </div>
                                <div class="chart-bar-value"><%= expiring7DaysCount %></div>
                            </div>
                            
                            <div class="chart-bar">
                                <div class="chart-bar-label" style="color: var(--warning);">Warning (30 Days)</div>
                                <div class="chart-bar-container">
                                    <div class="chart-bar-fill" 
                                         id="warningBar"
                                         style="background: var(--warning);">
                                    </div>
                                </div>
                                <div class="chart-bar-value"><%= expiring30DaysCount %></div>
                            </div>
                            
                            <div class="chart-bar">
                                <div class="chart-bar-label" style="color: #EAB308;">Attention (90 Days)</div>
                                <div class="chart-bar-container">
                                    <div class="chart-bar-fill" 
                                         id="attentionBar"
                                         style="background: #EAB308;">
                                    </div>
                                </div>
                                <div class="chart-bar-value"><%= expiring90DaysCount %></div>
                            </div>
                            
                            <div class="chart-bar">
                                <div class="chart-bar-label" style="color: var(--success);">Healthy (>90 Days)</div>
                                <div class="chart-bar-container">
                                    <div class="chart-bar-fill" 
                                         id="healthyBar"
                                         style="background: var(--success);">
                                    </div>
                                </div>
                                <div class="chart-bar-value"><%= healthyBatches %></div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="chart-card health-card">
                        <div class="chart-header">
                            <h3 class="chart-title">Inventory Health</h3>
                            <p class="chart-subtitle">Overall batch health assessment</p>
                        </div>
                        
                        <div class="health-score" style="color: <%= healthColor %>;">
                            <%= healthPercentage %>%
                        </div>
                        
                        <div class="health-status" style="color: <%= healthColor %>;">
                            <%= healthStatus %> Status
                        </div>
                        
                        <div class="health-metrics">
                            <div class="health-metric">
                                <div class="health-metric-value" style="color: var(--success);"><%= healthyBatches %></div>
                                <div class="health-metric-label">Healthy</div>
                            </div>
                            <div class="health-metric">
                                <div class="health-metric-value" style="color: var(--error);"><%= expiredCount + expiring90DaysCount %></div>
                                <div class="health-metric-label">At Risk</div>
                            </div>
                        </div>
                        
                        <div class="action-buttons">
                            <a href="${pageContext.request.contextPath}/batches/expiring?days=7" class="btn btn-danger">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L4.732 16.5c-.77.833.192 2.5 1.732 2.5z"/>
                                    </svg>
                                </span>
                                View Critical Batches
                            </a>
                            <a href="${pageContext.request.contextPath}/batches/expired" class="btn btn-danger">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                                    </svg>
                                </span>
                                View Expired Batches
                            </a>
                        </div>
                    </div>
                </div>
                
                <div class="insights-card">
                    <div class="insights-header">
                        <h3 class="insights-title">Inventory Insights & Recommendations</h3>
                        <p class="insights-subtitle">Actionable insights based on current batch status</p>
                    </div>
                    
                    <div class="insights-grid">
                        <div class="insight-section">
                            <h4 class="insight-section-title">Current Status Summary</h4>
                            <ul class="insight-list">
                                <li class="insight-metric">
                                    <div class="insight-metric-value"><%= totalBatches %></div>
                                    <div class="insight-metric-label">Total Active Batches</div>
                                </li>
                                <li class="insight-metric">
<div class="insight-metric-value"
     style="color: ${expiring90DaysCount + expiredCount > 0 ? 'var(--error)' : 'var(--success)'};">
                                        <%= expiring90DaysCount + expiredCount %>
                                    </div>
                                    <div class="insight-metric-label">Batches Requiring Attention</div>
                                </li>
                                <li class="insight-metric">
                                    <div class="insight-metric-value" style="color: <%= healthColor %>;"><%= healthPercentage %>%</div>
                                    <div class="insight-metric-label">Inventory Health Score</div>
                                </li>
                                <li class="insight-metric">
                                    <div class="insight-metric-value" style="color: var(--error);">$<%= String.format("%.2f", expiredValue) %></div>
                                    <div class="insight-metric-label">Potential Loss (Expired)</div>
                                </li>
                            </ul>
                        </div>
                        
                        <div class="insight-section">
                            <h4 class="insight-section-title">Priority Actions</h4>
                            <ul class="insight-list">
                                <% if (expiredCount > 0) { %>
                                    <li class="urgent">
                                        <strong>URGENT:</strong> Process <%= expiredCount %> expired batch(es) for disposal immediately
                                    </li>
                                <% } %>
                                <% if (expiring7DaysCount > 0) { %>
                                    <li class="urgent">
                                        <strong>HIGH PRIORITY:</strong> Plan for <%= expiring7DaysCount %> batch(es) expiring within 7 days
                                    </li>
                                <% } %>
                                <% if (expiring30DaysCount > 5) { %>
                                    <li class="warning">
                                        Review ordering patterns - <%= expiring30DaysCount %> batches expiring in 30 days
                                    </li>
                                <% } %>
                                <% if (expiring90DaysCount > 10) { %>
                                    <li class="warning">
                                        Consider bulk discounts - <%= expiring90DaysCount %> batches expiring in 90 days
                                    </li>
                                <% } %>
                                <% if (healthPercentage < 70) { %>
                                    <li class="warning">
                                        Implement FEFO (First Expire, First Out) rotation system
                                    </li>
                                <% } %>
                                <% if (healthPercentage >= 85) { %>
                                    <li class="success">
                                        ✓ Excellent inventory management - maintain current practices
                                    </li>
                                <% } %>
                                <li>Conduct weekly expiration audits</li>
                                <li>Set up automated alerts for approaching expirations</li>
                            </ul>
                        </div>
                        
                        <div class="insight-section">
                            <h4 class="insight-section-title">Strategic Recommendations</h4>
                            <ul class="insight-list">
                                <% if (expiredValue > 1000) { %>
                                    <li class="warning">
                                        Significant financial loss detected: $<%= String.format("%.2f", expiredValue) %> in expired stock
                                    </li>
                                <% } %>
                                <% if (expiring7DaysCount > 0) { %>
                                    <li>Prioritize sales of <%= expiring7DaysCount %> critical batches</li>
                                <% } %>
                                <% if (expiring30DaysCount > 0) { %>
                                    <li>Create promotional offers for <%= expiring30DaysCount %> batches expiring in 30 days</li>
                                <% } %>
                                <li>Adjust procurement quantities based on expiry patterns</li>
                                <li>Train staff on proper stock rotation procedures</li>
                                <li>Implement regular quality control checks</li>
                                <li>Review supplier relationships for better shelf life</li>
                            </ul>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Animate the chart bars on page load
        window.addEventListener('DOMContentLoaded', function() {
            const totalBatches = <%= totalBatches %>;
            const expiredCount = <%= expiredCount %>;
            const expiring7DaysCount = <%= expiring7DaysCount %>;
            const expiring30DaysCount = <%= expiring30DaysCount %>;
            const expiring90DaysCount = <%= expiring90DaysCount %>;
            const healthyBatches = <%= healthyBatches %>;
            
            function calculatePercentage(count) {
                return totalBatches > 0 ? (count * 100 / totalBatches) : 0;
            }
            
            // Set initial widths to 0 for animation
            const bars = {
                expiredBar: calculatePercentage(expiredCount),
                criticalBar: calculatePercentage(expiring7DaysCount),
                warningBar: calculatePercentage(expiring30DaysCount),
                attentionBar: calculatePercentage(expiring90DaysCount),
                healthyBar: calculatePercentage(healthyBatches)
            };
            
            // Animate each bar
            Object.keys(bars).forEach(barId => {
                const bar = document.getElementById(barId);
                if (bar) {
                    const percentage = bars[barId];
                    // Start animation after a delay for each bar
                    setTimeout(() => {
                        bar.style.width = `${percentage}%`;
                        if (percentage > 0) {
                            const count = barId === 'expiredBar' ? expiredCount :
                                         barId === 'criticalBar' ? expiring7DaysCount :
                                         barId === 'warningBar' ? expiring30DaysCount :
                                         barId === 'attentionBar' ? expiring90DaysCount :
                                         healthyBatches;
                            bar.textContent = count;
                        }
                    }, 300 * Object.keys(bars).indexOf(barId));
                }
            });
            
            // Add hover effects to stat cards
            document.querySelectorAll('.stat-card').forEach(card => {
                card.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateY(-4px)';
                });
                
                card.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateY(0)';
                });
            });
            
            // Add click handlers for priority items
            document.querySelectorAll('.insight-list li.urgent').forEach(item => {
                item.style.cursor = 'pointer';
                item.addEventListener('click', function() {
                    alert('This item requires immediate attention. Consider taking action now.');
                });
            });
        });
        
        // Auto-refresh analytics every 5 minutes (optional)
        setInterval(() => {
            if (document.visibilityState === 'visible') {
                window.location.reload();
            }
        }, 300000); // 5 minutes
    </script>
</body>
</html>