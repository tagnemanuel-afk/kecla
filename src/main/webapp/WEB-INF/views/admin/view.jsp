<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map, model.Admin, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Administrator - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>

        .detail-container {
            max-width: 900px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
        }

        .detail-header {
            padding: 40px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            color: white;
            display: flex;
            align-items: center;
            gap: 24px;
        }

        .detail-avatar {
            width: 80px;
            height: 80px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 36px;
            font-weight: 700;
            backdrop-filter: blur(10px);
        }

        .detail-header-info h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .detail-header-info p {
            opacity: 0.9;
            font-size: 16px;
        }

        .detail-body {
            padding: 40px;
        }

        .detail-section {
            margin-bottom: 32px;
        }

        .detail-section:last-child {
            margin-bottom: 0;
        }

        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 20px;
            padding-bottom: 12px;
            border-bottom: 2px solid var(--border);
        }

        .detail-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 24px;
        }

        .detail-item {
            padding: 20px;
            background: rgba(44, 95, 93, 0.02);
            border-radius: 12px;
            border: 1px solid var(--border);
        }

        .detail-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }

        .detail-value {
            font-size: 16px;
            font-weight: 500;
            color: var(--text);
        }

        .badge {
            display: inline-block;
            padding: 8px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .badge-active {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }

        .badge-inactive {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .badge-role {
            background: rgba(212, 165, 116, 0.15);
            color: var(--secondary);
            font-size: 15px;
            padding: 10px 18px;
        }

        .detail-actions {
            display: flex;
            gap: 12px;
            padding-top: 32px;
            border-top: 1px solid var(--border);
        }

        @media (max-width: 768px) {
            .detail-grid {
                grid-template-columns: 1fr;
            }

            .detail-header {
                flex-direction: column;
                text-align: center;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>

        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>

            <div class="page-title" style="margin-bottom: 32px;">
                <h1>Administrator Details</h1>
                <p>View complete administrator information</p>
            </div>

            <%
                Map<String, Object> adminDetails = (Map<String, Object>) request.getAttribute("adminDetails");
                Admin admin = (Admin) adminDetails.get("admin");
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMMM dd, yyyy 'at' HH:mm");
            %>

            <div class="detail-container">
                <div class="detail-header">
                    <div class="detail-avatar">
                        <%= admin.getName().substring(0, 1).toUpperCase() %>
                    </div>
                    <div class="detail-header-info">
                        <h2><%= admin.getName() %></h2>
                        <p><%= admin.getUserID() %> • <%= admin.getEmail() %></p>
                    </div>
                </div>

                <div class="detail-body">
                    <!-- Basic Information -->
                    <div class="detail-section">
                        <h3 class="section-title">Basic Information</h3>
                        <div class="detail-grid">
                            <div class="detail-item">
                                <div class="detail-label">Administrator ID</div>
                                <div class="detail-value">#<%= admin.getAdminID() %></div>
                            </div>

                            <div class="detail-item">
                                <div class="detail-label">User ID</div>
                                <div class="detail-value"><%= admin.getUserID() %></div>
                            </div>

                            <div class="detail-item">
                                <div class="detail-label">Full Name</div>
                                <div class="detail-value"><%= admin.getName() %></div>
                            </div>

                            <div class="detail-item">
                                <div class="detail-label">Email Address</div>
                                <div class="detail-value"><%= admin.getEmail() %></div>
                            </div>

                            <div class="detail-item">
                                <div class="detail-label">Role</div>
                                <div class="detail-value">
                                    <span class="badge badge-role"><%= admin.getRole() %></span>
                                </div>
                            </div>

                            <div class="detail-item">
                                <div class="detail-label">Account Status</div>
                                <div class="detail-value">
                                    <% if (admin.isActive()) { %>
                                        <span class="badge badge-active">Active</span>
                                    <% } else { %>
                                        <span class="badge badge-inactive">Inactive</span>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Activity Information -->
                    <div class="detail-section">
                        <h3 class="section-title">Activity Information</h3>
                        <div class="detail-grid">
                            <div class="detail-item">
                                <div class="detail-label">Account Created</div>
                                <div class="detail-value">
                                    <%= admin.getCreatedDate() != null ? 
                                        dateFormat.format(admin.getCreatedDate()) : "N/A" %>
                                </div>
                            </div>

                            <div class="detail-item">
                                <div class="detail-label">Last Login</div>
                                <div class="detail-value">
                                    <%= admin.getLastLogin() != null ? 
                                        dateFormat.format(admin.getLastLogin()) : "Never" %>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Actions -->
                    <div class="detail-actions">
                        <a href="${pageContext.request.contextPath}/admin/manage?action=edit&id=<%= admin.getAdminID() %>" 
                           class="btn btn-primary">
                            <span>✎</span>
                            <span>Edit Administrator</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/manage" class="btn btn-secondary">
                            <span>←</span>
                            <span>Back to List</span>
                        </a>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
