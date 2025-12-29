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
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        :root {
            --primary: #2C5F5D;
            --primary-light: #3A7B78;
            --secondary: #D4A574;
            --accent: #E8956F;
            --bg: #F8F6F3;
            --surface: #FFFFFF;
            --text: #1A1A1A;
            --text-muted: #6B7280;
            --border: #E5E7EB;
            --success: #059669;
            --warning: #F59E0B;
            --error: #DC2626;
        }

        body {
            font-family: 'DM Sans', sans-serif;
            background: var(--bg);
            color: var(--text);
            line-height: 1.6;
        }

        .layout {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar */
        .sidebar {
            width: 280px;
            background: var(--surface);
            border-right: 1px solid var(--border);
            padding: 32px 24px;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
        }

        .sidebar-header {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 40px;
            padding-bottom: 24px;
            border-bottom: 1px solid var(--border);
        }

        .sidebar-logo {
            width: 48px;
            height: 48px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            font-weight: 700;
            color: white;
        }

        .sidebar-brand h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
        }

        .sidebar-brand p {
            font-size: 12px;
            color: var(--text-muted);
        }

        .nav-menu {
            list-style: none;
        }

        .nav-item {
            margin-bottom: 6px;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 12px 16px;
            color: var(--text-muted);
            text-decoration: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .nav-link:hover {
            background: rgba(44, 95, 93, 0.06);
            color: var(--primary);
        }

        .nav-link.active {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }

        .nav-icon {
            font-size: 20px;
        }

        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: 280px;
            padding: 32px 40px;
        }

        .top-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 40px;
        }

        .page-title h1 {
            font-family: 'Crimson Pro', serif;
            font-size: 36px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 6px;
        }

        .page-title p {
            color: var(--text-muted);
            font-size: 15px;
        }

        .top-bar-actions {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .user-menu {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 10px 18px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .user-menu:hover {
            border-color: var(--primary);
            box-shadow: 0 4px 12px rgba(44, 95, 93, 0.1);
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            background: linear-gradient(135deg, var(--secondary) 0%, var(--accent) 100%);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            color: white;
        }

        .user-info {
            text-align: left;
        }

        .user-name {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }

        .user-role {
            font-size: 12px;
            color: var(--text-muted);
        }

        /* Stats Grid */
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
            padding: 28px;
            transition: all 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 12px 24px rgba(0, 0, 0, 0.08);
        }

        .stat-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 16px;
        }

        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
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
            font-size: 36px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 4px;
        }

        .stat-label {
            font-size: 14px;
            color: var(--text-muted);
            font-weight: 500;
        }

        .stat-trend {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 13px;
            margin-top: 12px;
        }

        .stat-trend.up {
            color: var(--success);
        }

        .stat-trend.down {
            color: var(--error);
        }

        /* Role Distribution */
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 24px;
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
            margin-bottom: 24px;
        }

        .role-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 16px 0;
            border-bottom: 1px solid var(--border);
        }

        .role-item:last-child {
            border-bottom: none;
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
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(44, 95, 93, 0.2);
        }

        .quick-actions {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .action-btn {
            width: 100%;
            padding: 16px;
            background: var(--surface);
            border: 2px solid var(--border);
            border-radius: 12px;
            text-align: left;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            color: var(--text);
        }

        .action-btn:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }

        .action-btn-title {
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 4px;
        }

        .action-btn-desc {
            font-size: 13px;
            color: var(--text-muted);
        }

        @media (max-width: 1024px) {
            .content-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .sidebar {
                display: none;
            }

            .main-content {
                margin-left: 0;
                padding: 20px;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="sidebar-logo">Rx</div>
                <div class="sidebar-brand">
                    <h2>MediStock</h2>
                    <p>Management System</p>
                </div>
            </div>

            <nav>
                <ul class="nav-menu">
                    <li class="nav-item">
                        <a href="${pageContext.request.contextPath}/dashboard" class="nav-link active">
                            <span class="nav-icon">📊</span>
                            <span>Dashboard</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="${pageContext.request.contextPath}/admin/manage" class="nav-link">
                            <span class="nav-icon">👥</span>
                            <span>Manage Admins</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="${pageContext.request.contextPath}/admin/profile" class="nav-link">
                            <span class="nav-icon">👤</span>
                            <span>My Profile</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#" class="nav-link">
                            <span class="nav-icon">📦</span>
                            <span>Inventory</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#" class="nav-link">
                            <span class="nav-icon">🏪</span>
                            <span>Suppliers</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#" class="nav-link">
                            <span class="nav-icon">📋</span>
                            <span>Reports</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="${pageContext.request.contextPath}/logout" class="nav-link">
                            <span class="nav-icon">🚪</span>
                            <span>Logout</span>
                        </a>
                    </li>
                </ul>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <div class="top-bar">
                <div class="page-title">
                    <h1>Dashboard</h1>
                    <p>Welcome back, <%= session.getAttribute("name") %></p>
                </div>

                <div class="top-bar-actions">
                    <div class="user-menu">
                        <div class="user-avatar">
                            <%= session.getAttribute("name").toString().substring(0, 1).toUpperCase() %>
                        </div>
                        <div class="user-info">
                            <div class="user-name"><%= session.getAttribute("name") %></div>
                            <div class="user-role"><%= session.getAttribute("role") %></div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Statistics -->
            <%
                Map<String, Object> statistics = (Map<String, Object>) request.getAttribute("statistics");
                boolean hasStats = statistics != null && (boolean) statistics.get("success");
                int totalAdmins = hasStats ? (int) statistics.get("totalAdmins") : 0;
                int activeAdmins = hasStats ? (int) statistics.get("activeAdmins") : 0;
                int inactiveAdmins = hasStats ? (int) statistics.get("inactiveAdmins") : 0;
            %>

            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-header">
                        <div>
                            <div class="stat-value"><%= totalAdmins %></div>
                            <div class="stat-label">Total Administrators</div>
                        </div>
                        <div class="stat-icon primary">👥</div>
                    </div>
                    <div class="stat-trend up">
                        <span>↑</span>
                        <span>System users registered</span>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-header">
                        <div>
                            <div class="stat-value"><%= activeAdmins %></div>
                            <div class="stat-label">Active Users</div>
                        </div>
                        <div class="stat-icon success">✓</div>
                    </div>
                    <div class="stat-trend up">
                        <span>↑</span>
                        <span>Currently active</span>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-header">
                        <div>
                            <div class="stat-value"><%= inactiveAdmins %></div>
                            <div class="stat-label">Inactive Users</div>
                        </div>
                        <div class="stat-icon warning">⊘</div>
                    </div>
                    <div class="stat-trend">
                        <span>—</span>
                        <span>Deactivated accounts</span>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-header">
                        <div>
                            <div class="stat-value"><%= session.getAttribute("role") %></div>
                            <div class="stat-label">Your Role</div>
                        </div>
                        <div class="stat-icon accent">★</div>
                    </div>
                    <div class="stat-trend">
                        <span>—</span>
                        <span>Access level</span>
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
                            for (Map.Entry<String, Integer> entry : roleCount.entrySet()) {
                    %>
                        <div class="role-item">
                            <span class="role-name"><%= entry.getKey() %></span>
                            <span class="role-count"><%= entry.getValue() %></span>
                        </div>
                    <%
                            }
                        }
                    %>
                </div>

                <!-- Quick Actions -->
                <div class="card">
                    <h3 class="card-title">Quick Actions</h3>
                    <div class="quick-actions">
                        <a href="${pageContext.request.contextPath}/admin/manage?action=add" class="action-btn">
                            <div class="action-btn-title">➕ Add New Admin</div>
                            <div class="action-btn-desc">Create a new administrator account</div>
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/manage" class="action-btn">
                            <div class="action-btn-title">📋 View All Admins</div>
                            <div class="action-btn-desc">Manage existing administrators</div>
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/profile" class="action-btn">
                            <div class="action-btn-title">🔒 Change Password</div>
                            <div class="action-btn-desc">Update your security credentials</div>
                        </a>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
