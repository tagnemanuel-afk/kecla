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
        
        /* Profile specific styles */
        .profile-container {
            max-width: 900px;
            margin: 0 auto;
        }
        
        .page-title {
            margin-bottom: 32px;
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
        
        .profile-header {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 32px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .profile-avatar-large {
            width: 96px;
            height: 96px;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 36px;
            font-weight: 700;
            color: white;
            flex-shrink: 0;
        }
        
        .profile-info {
            flex: 1;
        }
        
        .profile-info h2 {
            font-family: 'Crimson Pro', serif;
            font-size: 28px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .profile-info .user-id {
            font-size: 15px;
            color: var(--text-muted);
            margin-bottom: 12px;
        }
        
        .profile-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            margin-top: 16px;
        }
        
        .profile-meta-item {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            color: var(--text-muted);
        }
        
        .profile-meta-item svg {
            width: 16px;
            height: 16px;
            color: var(--primary);
        }
        
        .badge {
            display: inline-flex;
            align-items: center;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .badge-role {
            background: rgba(212, 165, 116, 0.15);
            color: var(--secondary);
        }
        
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .card-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 2px solid var(--border);
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        
        .card-title-action {
            font-size: 14px;
            font-weight: 500;
            color: var(--primary);
            text-decoration: none;
            transition: all 0.3s ease;
        }
        
        .card-title-action:hover {
            text-decoration: underline;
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
        
        .alert-success {
            background: rgba(5, 150, 105, 0.05);
            color: var(--success);
            border-color: rgba(5, 150, 105, 0.2);
        }
        
        .alert-success:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23059669"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/></svg>');
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.05);
            color: var(--error);
            border-color: rgba(220, 38, 38, 0.2);
        }
        
        .alert-error:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org2000/svg" viewBox="0 0 20 20" fill="%23DC2626"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"/></svg>');
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }
        
        .info-item {
            padding: 20px;
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
        }
        
        .info-label {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        
        .info-value {
            font-size: 15px;
            font-weight: 500;
            color: var(--text);
            line-height: 1.4;
        }
        
        .info-value.null {
            color: var(--text-muted);
            font-style: italic;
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
        }
        
        .form-label .required {
            color: var(--error);
            margin-left: 2px;
        }
        
        .form-input {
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
        
        .form-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .password-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 24px;
        }
        
        .requirements-box {
            grid-column: 1 / -1;
            margin-top: 16px;
            padding: 20px;
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
        }
        
        .requirements-box h4 {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 12px;
        }
        
        .requirements-list {
            margin: 0;
            padding-left: 20px;
            color: var(--text-muted);
            font-size: 13px;
        }
        
        .requirements-list li {
            margin-bottom: 6px;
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
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
        }
        
        .password-strength {
            margin-top: 8px;
            height: 4px;
            border-radius: 2px;
            background: var(--border);
            overflow: hidden;
        }
        
        .password-strength-bar {
            height: 100%;
            width: 0%;
            background: var(--error);
            transition: width 0.3s ease, background 0.3s ease;
        }
        
        .password-strength-bar.weak { width: 25%; background: var(--error); }
        .password-strength-bar.fair { width: 50%; background: var(--warning); }
        .password-strength-bar.good { width: 75%; background: #F59E0B; }
        .password-strength-bar.strong { width: 100%; background: var(--success); }
        
        @media (max-width: 768px) {
            .profile-header {
                flex-direction: column;
                text-align: center;
                gap: 20px;
            }
            
            .profile-meta {
                justify-content: center;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .password-grid {
                grid-template-columns: 1fr;
            }
            
            .card {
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
            
            <div class="profile-container">
                <div class="page-title">
                    <h1>My Profile</h1>
                    <p>Manage your account settings and security preferences</p>
                </div>
                
                <%
                    Map<String, Object> adminDetails = (Map<String, Object>) request.getAttribute("adminDetails");
                    Admin admin = (Admin) adminDetails.get("admin");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMMM dd, yyyy 'at' HH:mm");
                %>
                
                <!-- Profile Header -->
                <div class="profile-header">
                    <div class="profile-avatar-large">
                        <%= admin.getName() != null ? admin.getName().substring(0, 1).toUpperCase() : "A" %>
                    </div>
                    <div class="profile-info">
                        <h2><%= admin.getName() != null ? admin.getName() : "Administrator" %></h2>
                        <div class="user-id"><%= admin.getUserID() != null ? admin.getUserID() : "N/A" %></div>
                        <div class="profile-meta">
                            <div class="profile-meta-item">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/>
                                    <polyline points="22,6 12,13 2,6"/>
                                </svg>
                                <span><%= admin.getEmail() != null ? admin.getEmail() : "No email" %></span>
                            </div>
                            <div class="profile-meta-item">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                                </svg>
                                <span class="badge badge-role"><%= admin.getRole() != null ? admin.getRole() : "Administrator" %></span>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Account Information -->
                <div class="card">
                    <h3 class="card-title">
                        <span>Account Information</span>
                        <a href="${pageContext.request.contextPath}/admin/manage?action=edit&adminID=<%= admin.getAdminID() %>" class="card-title-action">
                            Edit Profile
                        </a>
                    </h3>
                    <div class="info-grid">
                        <div class="info-item">
                            <div class="info-label">Account ID</div>
                            <div class="info-value">#<%= admin.getAdminID() %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Username</div>
                            <div class="info-value"><%= admin.getUserID() != null ? admin.getUserID() : "N/A" %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Email Address</div>
                            <div class="info-value"><%= admin.getEmail() != null ? admin.getEmail() : "N/A" %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Role</div>
                            <div class="info-value"><%= admin.getRole() != null ? admin.getRole() : "Administrator" %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Account Created</div>
                            <div class="info-value <%= admin.getCreatedDate() == null ? "null" : "" %>">
                                <%= admin.getCreatedDate() != null ? 
                                    dateFormat.format(admin.getCreatedDate()) : "Not available" %>
                            </div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Last Login</div>
                            <div class="info-value <%= admin.getLastLogin() == null ? "null" : "" %>">
                                <%= admin.getLastLogin() != null ? 
                                    dateFormat.format(admin.getLastLogin()) : "Never logged in" %>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Change Password -->
                <div class="card">
                    <h3 class="card-title">Change Password</h3>
                    
                    <% if (request.getAttribute("success") != null) { %>
                        <div class="alert alert-success">
                            <span><%= request.getAttribute("success") %></span>
                        </div>
                    <% } %>
                    
                    <% if (request.getAttribute("error") != null) { %>
                        <div class="alert alert-error">
                            <span><%= request.getAttribute("error") %></span>
                        </div>
                    <% } %>
                    
                    <form method="post" action="${pageContext.request.contextPath}/admin/profile" id="passwordForm">
                        <input type="hidden" name="action" value="changePassword">
                        
                        <div class="password-grid">
                            <div class="form-group">
                                <label for="currentPassword" class="form-label">
                                    Current Password
                                    <span class="required">*</span>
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
                                    New Password
                                    <span class="required">*</span>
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
                                <div class="password-strength">
                                    <div class="password-strength-bar" id="strengthBar"></div>
                                </div>
                            </div>
                            
                            <div class="form-group">
                                <label for="confirmPassword" class="form-label">
                                    Confirm New Password
                                    <span class="required">*</span>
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
                            
                            <div class="requirements-box">
                                <h4>Password Requirements</h4>
                                <ul class="requirements-list" id="requirementsList">
                                    <li data-requirement="length">Minimum 8 characters in length</li>
                                    <li data-requirement="digit">At least one digit (0-9)</li>
                                    <li data-requirement="lowercase">At least one lowercase letter (a-z)</li>
                                    <li data-requirement="uppercase">At least one uppercase letter (A-Z)</li>
                                    <li data-requirement="special">At least one special character (@#$%^&+=!)</li>
                                </ul>
                            </div>
                        </div>
                        
                        <button type="submit" class="btn btn-primary">
                            <span class="btn-icon">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M19 21H5a2 2 0 01-2-2V5a2 2 0 012-2h11l5 5v11a2 2 0 01-2 2z"/>
                                    <polyline points="17 21 17 13 7 13 7 21"/>
                                    <polyline points="7 3 7 8 15 8"/>
                                </svg>
                            </span>
                            <span>Update Password</span>
                        </button>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Password strength checker
        document.getElementById('newPassword').addEventListener('input', function() {
            const password = this.value;
            const strengthBar = document.getElementById('strengthBar');
            const requirements = {
                length: password.length >= 8,
                digit: /\d/.test(password),
                lowercase: /[a-z]/.test(password),
                uppercase: /[A-Z]/.test(password),
                special: /[@#$%^&+=!]/.test(password)
            };
            
            // Calculate strength
            const metCount = Object.values(requirements).filter(Boolean).length;
            let strength = 'weak';
            
            if (metCount === 5) strength = 'strong';
            else if (metCount >= 3) strength = 'good';
            else if (metCount >= 2) strength = 'fair';
            
            // Update strength bar
            strengthBar.className = 'password-strength-bar ' + strength;
            
            // Update requirement list
            Object.keys(requirements).forEach(key => {
                const item = document.querySelector(`[data-requirement="${key}"]`);
                if (item) {
                    item.style.color = requirements[key] ? 'var(--success)' : 'var(--text-muted)';
                    item.style.fontWeight = requirements[key] ? '600' : '400';
                }
            });
        });
        
        // Password confirmation validation
        document.getElementById('confirmPassword').addEventListener('input', function() {
            const newPassword = document.getElementById('newPassword').value;
            const confirmPassword = this.value;
            
            if (confirmPassword && newPassword !== confirmPassword) {
                this.style.borderColor = 'var(--error)';
                this.style.boxShadow = '0 0 0 3px rgba(220, 38, 38, 0.1)';
            } else {
                this.style.borderColor = '';
                this.style.boxShadow = '';
            }
        });
        
        // Form validation
        document.getElementById('passwordForm').addEventListener('submit', function(e) {
            const currentPassword = document.getElementById('currentPassword').value;
            const newPassword = document.getElementById('newPassword').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            
            // Check if new password is same as current
            if (newPassword === currentPassword) {
                e.preventDefault();
                alert('Error: New password must be different from current password.');
                document.getElementById('newPassword').focus();
                return false;
            }
            
            // Check if passwords match
            if (newPassword !== confirmPassword) {
                e.preventDefault();
                alert('Error: New passwords do not match.');
                document.getElementById('confirmPassword').focus();
                return false;
            }
            
            // Check password strength
            const passwordRegex = /^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=!]).{8,}$/;
            if (!passwordRegex.test(newPassword)) {
                e.preventDefault();
                alert('Error: New password does not meet all requirements.');
                document.getElementById('newPassword').focus();
                return false;
            }
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<span>Updating...</span>';
            
            // Revert after 5 seconds if still disabled
            setTimeout(() => {
                if (submitBtn.disabled) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = originalText;
                }
            }, 5000);
        });
        
        // Auto-hide success messages after 5 seconds
        const successAlert = document.querySelector('.alert-success');
        if (successAlert) {
            setTimeout(() => {
                successAlert.style.opacity = '0';
                setTimeout(() => successAlert.remove(), 300);
            }, 5000);
        }
    </script>
</body>
</html>