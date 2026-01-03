<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Set, java.util.Map, model.Admin" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Administrator - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 900px;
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
        
        .form-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 40px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .form-header {
            margin-bottom: 32px;
            padding-bottom: 24px;
            border-bottom: 1px solid var(--border);
        }
        
        .form-header h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 24px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .form-header p {
            color: var(--text-muted);
            font-size: 15px;
        }
        
        .admin-info-card {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .admin-info-card h4 {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 12px;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
        }
        
        .info-item {
            font-size: 13px;
        }
        
        .info-label {
            color: var(--text-muted);
            margin-bottom: 4px;
        }
        
        .info-value {
            color: var(--text);
            font-weight: 500;
        }
        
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
        
        .alert-error {
            background: rgba(220, 38, 38, 0.05);
            color: var(--error);
            border-color: rgba(220, 38, 38, 0.2);
        }
        
        .alert-error:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23DC2626"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-info {
            background: rgba(44, 95, 93, 0.05);
            color: var(--primary);
            border-color: rgba(44, 95, 93, 0.2);
        }
        
        .alert-info:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%232C5F5D"><path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd"/></svg>');
        }
        
        .form-row {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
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
        }
        
        .form-label .required {
            color: var(--error);
            margin-left: 2px;
        }
        
        .form-input,
        .form-select {
            width: 100%;
            padding: 12px 16px;
            font-size: 15px;
            font-family: 'DM Sans', sans-serif;
            border: 2px solid var(--border);
            border-radius: 10px;
            background: var(--surface);
            color: var(--text);
            transition: all 0.3s ease;
            outline: none;
        }
        
        .form-input:focus,
        .form-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .form-input:disabled,
        .form-select:disabled {
            background: rgba(0, 0, 0, 0.02);
            cursor: not-allowed;
            opacity: 0.7;
        }
        
        .form-help {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 6px;
        }
        
        .password-note {
            padding: 16px;
            background: rgba(245, 158, 11, 0.05);
            border: 1px solid rgba(245, 158, 11, 0.2);
            border-radius: 10px;
            margin: 20px 0;
            font-size: 14px;
            color: var(--warning);
        }
        
        .form-actions {
            display: flex;
            gap: 12px;
            margin-top: 40px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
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
        
        .btn-secondary {
            background: var(--surface);
            color: var(--text);
            border: 2px solid var(--border);
        }
        
        .btn-secondary:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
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
        
        @media (max-width: 768px) {
            .form-row {
                grid-template-columns: 1fr;
            }
            
            .form-container {
                padding: 24px;
            }
            
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .form-actions {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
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
                        <h1>Edit Administrator</h1>
                        <p>Update administrator account information</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/manage" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Administrators
                    </a>
                </div>
                
                <%
                    Map<String, Object> adminDetails = (Map<String, Object>) request.getAttribute("adminDetails");
                    Admin admin = (Admin) adminDetails.get("admin");
                %>
                
                <div class="form-container">
                    <div class="form-header">
                        <h2>Administrator Details</h2>
                        <p>Update administrator information. Password changes require separate reset process.</p>
                    </div>
                    
                    <div class="admin-info-card">
                        <h4>Administrator Information</h4>
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Administrator ID</div>
                                <div class="info-value"><%= admin.getAdminID() %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Created On</div>
                                <div class="info-value">
                                    <%= adminDetails.containsKey("createdAt") ? adminDetails.get("createdAt") : "N/A" %>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Last Modified</div>
                                <div class="info-value">
                                    <%= adminDetails.containsKey("lastModified") ? adminDetails.get("lastModified") : "N/A" %>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Status</div>
                                <div class="info-value">
                                    <span style="color: var(--success); font-weight: 600;">Active</span>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <% if (request.getAttribute("error") != null) { %>
                        <div class="alert alert-error">
                            <span><%= request.getAttribute("error") %></span>
                        </div>
                    <% } %>
                    
                    <% if (request.getAttribute("success") != null) { %>
                        <div class="alert alert-info">
                            <span><%= request.getAttribute("success") %></span>
                        </div>
                    <% } %>
                    
                    <form method="post" action="${pageContext.request.contextPath}/admin/manage" id="editForm">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="adminID" value="<%= admin.getAdminID() %>">
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="userID" class="form-label">
                                    Username
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="text" 
                                    id="userID" 
                                    name="userID" 
                                    class="form-input"
                                    value="<%= admin.getUserID() != null ? admin.getUserID() : "" %>"
                                    required
                                    pattern="[a-zA-Z0-9_]{3,50}"
                                    title="3-50 alphanumeric characters or underscore"
                                >
                                <div class="form-help">3-50 alphanumeric characters or underscore</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="name" class="form-label">
                                    Full Name
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="text" 
                                    id="name" 
                                    name="name" 
                                    class="form-input"
                                    value="<%= admin.getName() != null ? admin.getName() : "" %>"
                                    required
                                    minlength="2"
                                    maxlength="100"
                                >
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="email" class="form-label">
                                    Email Address
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="email" 
                                    id="email" 
                                    name="email" 
                                    class="form-input"
                                    value="<%= admin.getEmail() != null ? admin.getEmail() : "" %>"
                                    required
                                >
                            </div>
                            
                            <div class="form-group">
                                <label for="role" class="form-label">
                                    Role
                                    <span class="required">*</span>
                                </label>
                                <select id="role" name="role" class="form-select" required>
                                    <%
                                        Set<String> validRoles = (Set<String>) request.getAttribute("validRoles");
                                        if (validRoles != null) {
                                            for (String roless : validRoles) {
                                                boolean selected = roless.equals(admin.getRole());
                                    %>
                                        <option value="<%= roless %>" <%= selected ? "selected" : "" %>>
                                            <%= roless %>
                                        </option>
                                    <%
                                            }
                                        }
                                    %>
                                </select>
                            </div>
                        </div>
                        
                        <div class="password-note">
                            <div style="display: flex; align-items: flex-start; gap: 10px;">
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                                </svg>
                                <div>
                                    <strong>Note:</strong> Password cannot be changed from this page. 
                                    To reset the administrator's password, use the "Reset Password" option 
                                    from the administrators list.
                                </div>
                            </div>
                        </div>
                        
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M5 13l4 4L19 7"/>
                                    </svg>
                                </span>
                                <span>Save Changes</span>
                            </button>
                            
                            <a href="${pageContext.request.contextPath}/admin/manage" class="btn btn-secondary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M6 18L18 6M6 6l12 12"/>
                                    </svg>
                                </span>
                                <span>Cancel</span>
                            </a>
                            
                            <button type="button" class="btn btn-danger" onclick="confirmDelete()">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M3 6h18M19 6v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"/>
                                    </svg>
                                </span>
                                <span>Delete Account</span>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Form validation
        document.getElementById('editForm').addEventListener('submit', function(e) {
            const email = document.getElementById('email').value;
            const name = document.getElementById('name').value;
            
            // Basic validation
            if (name.trim().length < 2) {
                e.preventDefault();
                alert('Error: Name must be at least 2 characters long.');
                document.getElementById('name').focus();
                return false;
            }
            
            if (!email.match(/^[^\s@]+@[^\s@]+\.[^\s@]+$/)) {
                e.preventDefault();
                alert('Error: Please enter a valid email address.');
                document.getElementById('email').focus();
                return false;
            }
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<span>Saving...</span>';
            
            // Revert button text after 5 seconds if still disabled
            setTimeout(() => {
                if (submitBtn.disabled) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = originalText;
                }
            }, 5000);
        });
        
        // Delete confirmation
        function confirmDelete() {
            if (confirm('Are you sure you want to delete this administrator account?\n\nThis action cannot be undone.')) {
                window.location.href = '${pageContext.request.contextPath}/admin/manage?action=delete&adminID=<%= admin.getAdminID() %>';
            }
        }
        
        // Real-time username availability check (simulated)
        document.getElementById('userID').addEventListener('blur', function() {
            const username = this.value;
            const originalUsername = '<%= admin.getUserID() %>';
            
            // Only check if username has changed
            if (username !== originalUsername && username.trim().length >= 3) {
                // Simulate checking username availability
                // In a real application, you would make an AJAX call here
                const usernamePattern = /^[a-zA-Z0-9_]{3,50}$/;
                if (!usernamePattern.test(username)) {
                    this.style.borderColor = 'var(--error)';
                    this.style.boxShadow = '0 0 0 3px rgba(220, 38, 38, 0.1)';
                } else {
                    this.style.borderColor = 'var(--success)';
                    this.style.boxShadow = '0 0 0 3px rgba(5, 150, 105, 0.1)';
                }
            }
        });
        
        // Track form changes
        let formChanged = false;
        const originalFormData = new FormData(document.getElementById('editForm'));
        
        document.querySelectorAll('#editForm input, #editForm select').forEach(element => {
            element.addEventListener('change', () => {
                formChanged = true;
            });
            
            element.addEventListener('input', () => {
                formChanged = true;
            });
        });
        
        // Warn user if they try to leave with unsaved changes
        window.addEventListener('beforeunload', function(e) {
            if (formChanged) {
                e.preventDefault();
                e.returnValue = 'You have unsaved changes. Are you sure you want to leave?';
            }
        });
        
        // Reset formChanged flag when form is submitted
        document.getElementById('editForm').addEventListener('submit', function() {
            formChanged = false;
        });
    </script>
</body>
</html>