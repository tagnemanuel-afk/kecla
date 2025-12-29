<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map, model.Admin, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>

        .profile-container {
            max-width: 900px;
        }

        .profile-header {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 40px;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 32px;
        }

        .profile-avatar-large {
            width: 100px;
            height: 100px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 42px;
            font-weight: 700;
            color: white;
            box-shadow: 0 8px 24px rgba(44, 95, 93, 0.2);
        }

        .profile-info h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }

        .profile-meta {
            display: flex;
            gap: 24px;
            margin-top: 12px;
        }

        .profile-meta-item {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            color: var(--text-muted);
        }

        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
        }

        .card-title {
            font-size: 20px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 2px solid var(--border);
        }

        .alert {
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
            border: 1px solid rgba(5, 150, 105, 0.2);
        }

        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 24px;
        }

        .info-item {
            padding: 20px;
            background: rgba(44, 95, 93, 0.02);
            border-radius: 12px;
            border: 1px solid var(--border);
        }

        .info-label {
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
        }

        .form-group {
            margin-bottom: 24px;
        }

        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
            letter-spacing: 0.2px;
        }

        .form-label .required {
            color: var(--error);
        }

        .form-input {
            width: 100%;
            padding: 14px 16px;
            font-size: 15px;
            font-family: 'DM Sans', sans-serif;
            border: 2px solid var(--border);
            border-radius: 12px;
            background: var(--surface);
            color: var(--text);
            transition: all 0.3s ease;
            outline: none;
        }

        .form-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.08);
        }

        .password-requirements {
            margin-top: 16px;
            padding: 16px;
            background: rgba(44, 95, 93, 0.03);
            border-radius: 10px;
            font-size: 13px;
        }

        .password-requirements ul {
            margin: 8px 0 0 20px;
            color: var(--text-muted);
        }

        .password-requirements li {
            margin-bottom: 4px;
        }

        .badge {
            display: inline-block;
            padding: 8px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
        }

        .badge-role {
            background: rgba(212, 165, 116, 0.15);
            color: var(--secondary);
        }

        @media (max-width: 768px) {
            .profile-header {
                flex-direction: column;
                text-align: center;
            }

            .info-grid {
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

            <div class="page-title" style="margin-bottom: 32px;">
                <h1>My Profile</h1>
                <p>Manage your account settings and security</p>
            </div>

            <%
                Map<String, Object> adminDetails = (Map<String, Object>) request.getAttribute("adminDetails");
                Admin admin = (Admin) adminDetails.get("admin");
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMMM dd, yyyy 'at' HH:mm");
            %>

            <div class="profile-container">
                <!-- Profile Header -->
                <div class="profile-header">
                    <div class="profile-avatar-large">
                        <%= admin.getName().substring(0, 1).toUpperCase() %>
                    </div>
                    <div class="profile-info">
                        <h2><%= admin.getName() %></h2>
                        <div class="profile-meta">
                            <div class="profile-meta-item">
                                <span>👤</span>
                                <span><%= admin.getUserID() %></span>
                            </div>
                            <div class="profile-meta-item">
                                <span>✉</span>
                                <span><%= admin.getEmail() %></span>
                            </div>
                            <div class="profile-meta-item">
                                <span class="badge badge-role"><%= admin.getRole() %></span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Account Information -->
                <div class="card">
                    <h3 class="card-title">Account Information</h3>
                    <div class="info-grid">
                        <div class="info-item">
                            <div class="info-label">Account ID</div>
                            <div class="info-value">#<%= admin.getAdminID() %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">User ID</div>
                            <div class="info-value"><%= admin.getUserID() %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Email Address</div>
                            <div class="info-value"><%= admin.getEmail() %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Role</div>
                            <div class="info-value"><%= admin.getRole() %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Account Created</div>
                            <div class="info-value">
                                <%= admin.getCreatedDate() != null ? 
                                    dateFormat.format(admin.getCreatedDate()) : "N/A" %>
                            </div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Last Login</div>
                            <div class="info-value">
                                <%= admin.getLastLogin() != null ? 
                                    dateFormat.format(admin.getLastLogin()) : "Never" %>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Change Password -->
                <div class="card">
                    <h3 class="card-title">Change Password</h3>

                    <% if (request.getAttribute("success") != null) { %>
                        <div class="alert alert-success">
                            <span>✓</span>
                            <%= request.getAttribute("success") %>
                        </div>
                    <% } %>

                    <% if (request.getAttribute("error") != null) { %>
                        <div class="alert alert-error">
                            <span>⚠</span>
                            <%= request.getAttribute("error") %>
                        </div>
                    <% } %>

                    <form method="post" action="${pageContext.request.contextPath}/admin/profile">
                        <input type="hidden" name="action" value="changePassword">

                        <div class="form-group">
                            <label for="currentPassword" class="form-label">
                                Current Password <span class="required">*</span>
                            </label>
                            <input 
                                type="password" 
                                id="currentPassword" 
                                name="currentPassword" 
                                class="form-input"
                                placeholder="Enter current password"
                                required
                            >
                        </div>

                        <div class="form-group">
                            <label for="newPassword" class="form-label">
                                New Password <span class="required">*</span>
                            </label>
                            <input 
                                type="password" 
                                id="newPassword" 
                                name="newPassword" 
                                class="form-input"
                                placeholder="Enter new password"
                                required
                                minlength="8"
                            >
                        </div>

                        <div class="form-group">
                            <label for="confirmPassword" class="form-label">
                                Confirm New Password <span class="required">*</span>
                            </label>
                            <input 
                                type="password" 
                                id="confirmPassword" 
                                name="confirmPassword" 
                                class="form-input"
                                placeholder="Re-enter new password"
                                required
                                minlength="8"
                            >
                        </div>

                        <div class="password-requirements">
                            <strong>Password Requirements:</strong>
                            <ul>
                                <li>At least 8 characters long</li>
                                <li>Contains at least one digit (0-9)</li>
                                <li>Contains at least one lowercase letter (a-z)</li>
                                <li>Contains at least one uppercase letter (A-Z)</li>
                                <li>Contains at least one special character (@#$%^&+=)</li>
                            </ul>
                        </div>

                        <button type="submit" class="btn btn-primary" style="margin-top: 24px;">
                            <span>🔒</span>
                            <span>Change Password</span>
                        </button>
                    </form>
                </div>
            </div>
        </main>
    </div>

    <script>
        // Password confirmation validation
        document.querySelector('form').addEventListener('submit', function(e) {
            const newPassword = document.getElementById('newPassword').value;
            const confirmPassword = document.getElementById('confirmPassword').value;

            if (newPassword !== confirmPassword) {
                e.preventDefault();
                alert('New passwords do not match!');
                document.getElementById('confirmPassword').focus();
            }
        });
    </script>
</body>
</html>
