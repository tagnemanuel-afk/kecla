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
        <%@ include file="add.jsp" %> <!-- Reuse same styles -->
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>

        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>

            <div class="page-title" style="margin-bottom: 32px;">
                <h1>Edit Administrator</h1>
                <p>Update administrator information</p>
            </div>

            <%
                Map<String, Object> adminDetails = (Map<String, Object>) request.getAttribute("adminDetails");
                Admin admin = (Admin) adminDetails.get("admin");
            %>

            <div class="form-container">
                <div class="form-header">
                    <h2>Administrator Details</h2>
                    <p>Modify the information below (password cannot be changed here)</p>
                </div>

                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error">
                        <span>⚠</span>
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>

                <form method="post" action="${pageContext.request.contextPath}/admin/manage">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="adminID" value="<%= admin.getAdminID() %>">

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
                                value="<%= admin.getUserID() %>"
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
                                value="<%= admin.getName() %>"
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
                                value="<%= admin.getEmail() %>"
                                required
                            >
                        </div>

                        <div class="form-group">
                            <label for="role" class="form-label">
                                Role <span class="required">*</span>
                            </label>
                            <select id="role" name="role" class="form-select" required>
                                <%
                                    Set<String> validRoles = (Set<String>) request.getAttribute("validRoles");
                                    if (validRoles != null) {
                                        for (String role : validRoles) {
                                            boolean selected = role.equals(admin.getRole());
                                %>
                                    <option value="<%= role %>" <%= selected ? "selected" : "" %>>
                                        <%= role %>
                                    </option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                        </div>
                    </div>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">
                            <span>✓</span>
                            <span>Update Administrator</span>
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
</body>
</html>
