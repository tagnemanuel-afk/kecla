<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Set" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Administrator - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>

        .form-container {
            max-width: 800px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 40px;
        }

        .form-header {
            margin-bottom: 32px;
            padding-bottom: 24px;
            border-bottom: 1px solid var(--border);
        }

        .form-header h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 28px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }

        .form-header p {
            color: var(--text-muted);
            font-size: 15px;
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

        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 24px;
        }

        .form-group {
            margin-bottom: 24px;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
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

        .form-input,
        .form-select {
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

        .form-input:focus,
        .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.08);
        }

        .form-help {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 6px;
        }

        .password-requirements {
            margin-top: 12px;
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

        .form-actions {
            display: flex;
            gap: 12px;
            margin-top: 32px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
        }

        @media (max-width: 768px) {
            .form-row {
                grid-template-columns: 1fr;
            }

            .form-container {
                padding: 24px;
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
                <h1>Add New Administrator</h1>
                <p>Create a new administrator account</p>
            </div>

            <div class="form-container">
                <div class="form-header">
                    <h2>Administrator Details</h2>
                    <p>Fill in the information below to create a new administrator account</p>
                </div>

                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error">
                        <span>⚠</span>
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>

                <form method="post" action="${pageContext.request.contextPath}/admin/manage">
                    <input type="hidden" name="action" value="create">

                    <div class="form-row">
                        <div class="form-group">
                            <label for="userID" class="form-label">
                                User ID <span class="required">*</span>
                            </label>
                            <input 
                                type="text" 
                                id="userID" 
                                name="userID" 
                                class="form-input"
                                placeholder="e.g., admin_john"
                                required
                                pattern="[a-zA-Z0-9_]{3,50}"
                                title="3-50 alphanumeric characters or underscore"
                            >
                            <div class="form-help">3-50 alphanumeric characters or underscore</div>
                        </div>

                        <div class="form-group">
                            <label for="name" class="form-label">
                                Full Name <span class="required">*</span>
                            </label>
                            <input 
                                type="text" 
                                id="name" 
                                name="name" 
                                class="form-input"
                                placeholder="e.g., John Doe"
                                required
                                minlength="2"
                                maxlength="100"
                            >
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="email" class="form-label">
                                Email Address <span class="required">*</span>
                            </label>
                            <input 
                                type="email" 
                                id="email" 
                                name="email" 
                                class="form-input"
                                placeholder="e.g., john.doe@example.com"
                                required
                            >
                        </div>

                        <div class="form-group">
                            <label for="role" class="form-label">
                                Role <span class="required">*</span>
                            </label>
                            <select id="role" name="role" class="form-select" required>
                                <option value="">Select a role</option>
                                <%
                                    Set<String> validRoles = (Set<String>) request.getAttribute("validRoles");
                                    if (validRoles != null) {
                                        for (String role : validRoles) {
                                %>
                                    <option value="<%= role %>"><%= role %></option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="password" class="form-label">
                                Password <span class="required">*</span>
                            </label>
                            <input 
                                type="password" 
                                id="password" 
                                name="password" 
                                class="form-input"
                                placeholder="Enter secure password"
                                required
                                minlength="8"
                            >
                        </div>

                        <div class="form-group">
                            <label for="confirmPassword" class="form-label">
                                Confirm Password <span class="required">*</span>
                            </label>
                            <input 
                                type="password" 
                                id="confirmPassword" 
                                name="confirmPassword" 
                                class="form-input"
                                placeholder="Re-enter password"
                                required
                                minlength="8"
                            >
                        </div>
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

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">
                            <span>✓</span>
                            <span>Create Administrator</span>
                        </button>
                        <a href="${pageContext.request.contextPath}/admin/manage" class="btn btn-secondary">
                            <span>←</span>
                            <span>Cancel</span>
                        </a>
                    </div>
                </form>
            </div>
        </main>
    </div>

    <script>
        // Password confirmation validation
        document.querySelector('form').addEventListener('submit', function(e) {
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;

            if (password !== confirmPassword) {
                e.preventDefault();
                alert('Passwords do not match!');
                document.getElementById('confirmPassword').focus();
            }
        });
    </script>
</body>
</html>
