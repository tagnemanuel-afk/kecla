<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .dashboard-container {
            max-width: 1400px;
            margin: 0 auto;
        }
        
        .welcome-message {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 20px;
            padding: 40px;
            margin-bottom: 40px;
            color: white;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .welcome-text h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 36px;
            font-weight: 600;
            margin-bottom: 8px;
            color: white;
        }
        
        .welcome-text p {
            font-size: 16px;
            opacity: 0.9;
            margin-bottom: 0;
            color: rgba(255, 255, 255, 0.9);
        }
        
        .welcome-actions {
            display: flex;
            gap: 16px;
        }
        
        .btn-white {
            background: white;
            color: var(--primary);
            padding: 12px 24px;
            border-radius: 10px;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            font-size: 15px;
        }
        
        .btn-white:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(255, 255, 255, 0.2);
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 24px;
            margin-bottom: 40px;
        }
        
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }
        
        .stat-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 12px 24px rgba(44, 95, 93, 0.1);
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
        }
        
        .stat-card.primary::before {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
        }
        
        .stat-card.success::before {
            background: linear-gradient(135deg, var(--success) 0%, #10B981 100%);
        }
        
        .stat-card.warning::before {
            background: linear-gradient(135deg, var(--warning) 0%, #FBBF24 100%);
        }
        
        .stat-card.accent::before {
            background: linear-gradient(135deg, var(--accent) 0%, #FF7E5F 100%);
        }
        
        .stat-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 20px;
        }
        
        .stat-icon {
            width: 56px;
            height: 56px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            font-weight: 600;
        }
        
        .stat-icon.primary {
            background: rgba(44, 95, 93, 0.1);
            color: var(--primary);
        }
        
        .stat-icon.success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .stat-icon.warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .stat-icon.accent {
            background: rgba(232, 149, 111, 0.1);
            color: var(--accent);
        }
        
        .stat-value {
            font-size: 40px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 4px;
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-label {
            font-size: 15px;
            color: var(--text-muted);
            font-weight: 500;
        }
        
        .stat-details {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 12px;
        }
        
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 24px;
            margin-bottom: 40px;
        }
        
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
        }
        
        .card-title {
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 28px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }
        
        .role-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 0;
            border-bottom: 1px solid var(--border);
        }
        
        .role-item:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }
        
        .role-item:first-child {
            padding-top: 0;
        }
        
        .role-name {
            font-size: 15px;
            font-weight: 500;
            color: var(--text);
        }
        
        .role-count {
            font-size: 18px;
            font-weight: 700;
            color: var(--primary);
        }
        
        .quick-actions {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .action-btn {
            display: block;
            padding: 24px;
            background: var(--surface);
            border: 2px solid var(--border);
            border-radius: 12px;
            text-decoration: none;
            color: var(--text);
            transition: all 0.3s ease;
        }
        
        .action-btn:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
            transform: translateX(4px);
        }
        
        .action-btn-title {
            font-size: 16px;
            font-weight: 600;
            margin-bottom: 6px;
            color: var(--primary);
        }
        
        .action-btn-desc {
            font-size: 13px;
            color: var(--text-muted);
            line-height: 1.5;
        }
        
        .recent-activity {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
        }
        
        .activity-list {
            display: flex;
            flex-direction: column;
            gap: 20px;
        }
        
        .activity-item {
            display: flex;
            gap: 16px;
            align-items: flex-start;
        }
        
        .activity-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            background: rgba(44, 95, 93, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            flex-shrink: 0;
        }
        
        .activity-content {
            flex: 1;
        }
        
        .activity-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .activity-time {
            font-size: 12px;
            color: var(--text-muted);
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        .empty-state-icon {
            font-size: 48px;
            margin-bottom: 16px;
            opacity: 0.5;
        }
        
        @media (max-width: 1200px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }
        
        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .welcome-message {
                flex-direction: column;
                text-align: center;
                gap: 24px;
            }
            
            .welcome-actions {
                flex-direction: column;
                width: 100%;
            }
            
            .btn-white {
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="dashboard-container">
                <!-- Welcome Section -->
                <div class="welcome-message">
                    <div class="welcome-text">
                        <h1>Welcome back, <%= session.getAttribute("name") %></h1>
                        <p>Here's what's happening with your inventory management system today.</p>
                    </div>
                    <div class="welcome-actions">
                        <a href="${pageContext.request.contextPath}/admin/manage?action=add" class="btn-white">
                            Add New Administrator
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/profile" class="btn-white">
                            View Profile
                        </a>
                    </div>
                </div>

                <!-- Statistics -->
                <%
                    Map<String, Object> statistics = (Map<String, Object>) request.getAttribute("statistics");
                    boolean hasStats = statistics != null && (boolean) statistics.get("success");
                    int totalAdmins = hasStats ? (int) statistics.get("totalAdmins") : 0;
                    int activeAdmins = hasStats ? (int) statistics.get("activeAdmins") : 0;
                    int inactiveAdmins = hasStats ? (int) statistics.get("inactiveAdmins") : 0;
                    String userRole = (String) session.getAttribute("role");
                %>

                <div class="stats-grid">
                    <div class="stat-card primary">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value"><%= totalAdmins %></div>
                                <div class="stat-label">Total Administrators</div>
                            </div>
                            <div class="stat-icon primary">A</div>
                        </div>
                        <div class="stat-details">
                            Total system users with administrative access
                        </div>
                    </div>

                    <div class="stat-card success">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value"><%= activeAdmins %></div>
                                <div class="stat-label">Active Users</div>
                            </div>
                            <div class="stat-icon success">✓</div>
                        </div>
                        <div class="stat-details">
                            Administrators currently active in the system
                        </div>
                    </div>

                    <div class="stat-card warning">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value"><%= inactiveAdmins %></div>
                                <div class="stat-label">Inactive Users</div>
                            </div>
                            <div class="stat-icon warning">-</div>
                        </div>
                        <div class="stat-details">
                            Deactivated or suspended administrator accounts
                        </div>
                    </div>

                    <div class="stat-card accent">
                        <div class="stat-header">
                            <div>
                                <div class="stat-value"><%= userRole %></div>
                                <div class="stat-label">Your Role</div>
                            </div>
                            <div class="stat-icon accent">R</div>
                        </div>
                        <div class="stat-details">
                            Current access level and permissions
                        </div>
                    </div>
                </div>

                <!-- Content Grid -->
                <div class="content-grid">
                    <!-- Role Distribution -->
                    <div class="card">
                        <h3 class="card-title">Role Distribution</h3>
                        <% 
                            if (hasStats) {
                                Map<String, Integer> roleCount = (Map<String, Integer>) statistics.get("roleCount");
                                if (roleCount != null && !roleCount.isEmpty()) {
                                    for (Map.Entry<String, Integer> entry : roleCount.entrySet()) {
                        %>
                            <div class="role-item">
                                <span class="role-name"><%= entry.getKey() %></span>
                                <span class="role-count"><%= entry.getValue() %></span>
                            </div>
                        <%
                                    }
                                } else {
                        %>
                            <div class="empty-state">
                                <div class="empty-state-icon">—</div>
                                <h3>No Role Data</h3>
                                <p>Role distribution information is not available.</p>
                            </div>
                        <%
                                }
                            } else {
                        %>
                            <div class="empty-state">
                                <div class="empty-state-icon">!</div>
                                <h3>Unable to Load Data</h3>
                                <p>Statistics could not be loaded at this time.</p>
                            </div>
                        <% } %>
                    </div>

                    <!-- Quick Actions -->
                    <div class="card">
                        <h3 class="card-title">Quick Actions</h3>
                        <div class="quick-actions">
                            <a href="${pageContext.request.contextPath}/admin/manage?action=add" class="action-btn">
                                <div class="action-btn-title">Create New Administrator</div>
                                <div class="action-btn-desc">Add a new system administrator with custom permissions</div>
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/manage" class="action-btn">
                                <div class="action-btn-title">Manage Administrators</div>
                                <div class="action-btn-desc">View and manage all system administrator accounts</div>
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/profile" class="action-btn">
                                <div class="action-btn-title">Update Profile</div>
                                <div class="action-btn-desc">Edit your personal information and security settings</div>
                            </a>
                            <a href="${pageContext.request.contextPath}/customers" class="action-btn">
                                <div class="action-btn-title">Customer Management</div>
                                <div class="action-btn-desc">View and manage customer accounts and credit limits</div>
                            </a>
                        </div>
                    </div>
                </div>

                <!-- Recent Activity -->
                <div class="recent-activity">
                    <h3 class="card-title">Recent System Activity</h3>
                    <div class="activity-list">
                        <div class="activity-item">
                            <div class="activity-icon">L</div>
                            <div class="activity-content">
                                <div class="activity-title">You logged into the system</div>
                                <div class="activity-time">Just now</div>
                            </div>
                        </div>
                        <div class="activity-item">
                            <div class="activity-icon">U</div>
                            <div class="activity-content">
                                <div class="activity-title">System maintenance completed</div>
                                <div class="activity-time">Today, 02:00 AM</div>
                            </div>
                        </div>
                        <div class="activity-item">
                            <div class="activity-icon">B</div>
                            <div class="activity-content">
                                <div class="activity-title">Database backup created</div>
                                <div class="activity-time">Yesterday, 11:00 PM</div>
                            </div>
                        </div>
                        <div class="activity-item">
                            <div class="activity-icon">S</div>
                            <div class="activity-content">
                                <div class="activity-title">Security audit performed</div>
                                <div class="activity-time">Yesterday, 09:30 AM</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>