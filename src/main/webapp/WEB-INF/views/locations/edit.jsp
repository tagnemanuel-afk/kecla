<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Location" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Location - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2C5F5D;
            --primary-light: #3A7B78;
            --secondary: #D4A574;
            --accent: #E8956F;
            --background: #F8F6F3;
            --surface: #FFFFFF;
            --text: #1A1A1A;
            --text-muted: #6B7280;
            --border: #E5E7EB;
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
        
        .content {
            padding: 2rem;
            max-width: 800px;
        }
        
        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--text-muted);
            font-size: 0.9rem;
            margin-bottom: 1.5rem;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }
        
        .header {
            margin-bottom: 2rem;
        }
        
        .header h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            color: var(--primary);
            font-weight: 700;
            margin-bottom: 0.5rem;
        }
        
        .header p {
            color: var(--text-muted);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            padding: 1rem 1.5rem;
            border-radius: 12px;
            margin-bottom: 1.5rem;
            border-left: 4px solid var(--error);
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .card {
            background: var(--surface);
            border-radius: 16px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            padding: 2rem;
        }
        
        .form-group {
            margin-bottom: 1.5rem;
        }
        
        .form-label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--text);
        }
        
        .required {
            color: var(--error);
        }
        
        .form-input,
        .form-select,
        .form-textarea {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 2px solid var(--border);
            border-radius: 12px;
            font-family: 'Manrope', sans-serif;
            font-size: 1rem;
            transition: all 0.3s ease;
        }
        
        .form-input:focus,
        .form-select:focus,
        .form-textarea:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .form-textarea {
            resize: vertical;
            min-height: 100px;
        }
        
        .form-hint {
            display: block;
            margin-top: 0.5rem;
            font-size: 0.875rem;
            color: var(--text-muted);
        }
        
        .form-actions {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
            padding-top: 2rem;
            border-top: 1px solid var(--border);
        }
        
        .btn {
            padding: 0.75rem 2rem;
            border: none;
            border-radius: 12px;
            font-family: 'Manrope', sans-serif;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
            box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2);
        }
        
        .btn-primary:hover {
            background: var(--primary-light);
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(44, 95, 93, 0.3);
        }
        
        .btn-secondary {
            background: var(--border);
            color: var(--text);
        }
        
        .btn-secondary:hover {
            background: #D1D5DB;
        }
        
        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }
            
            .content {
                padding: 1rem;
            }
            
            .form-actions {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <%
        Location location = (Location) request.getAttribute("location");
        if (location == null) {
            response.sendRedirect(request.getContextPath() + "/locations");
            return;
        }
    %>
    
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>›</span>
                    <a href="${pageContext.request.contextPath}/locations">Locations</a>
                    <span>›</span>
                    <span>Edit</span>
                </div>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert-error">
                        <span>✕</span>
                        <span><%= request.getAttribute("error") %></span>
                    </div>
                <% } %>
                
                <div class="header">
                    <h1>✏️ Edit Location</h1>
                    <p>Update location information</p>
                </div>
                
                <div class="card">
                    <form action="${pageContext.request.contextPath}/locations/edit" method="post">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="locationID" value="<%= location.getLocationID() %>">
                        
                        <div class="form-group">
                            <label class="form-label">
                                Location Name <span class="required">*</span>
                            </label>
                            <input type="text" 
                                   name="locationName" 
                                   class="form-input" 
                                   value="<%= location.getLocationName() %>"
                                   required 
                                   maxlength="100"
                                   placeholder="e.g., Main Warehouse, Downtown Pharmacy">
                            <span class="form-hint">Maximum 100 characters. Must be unique.</span>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">
                                Location Type <span class="required">*</span>
                            </label>
                            <select name="locationType" class="form-select" required>
                                <option value="">Select location type...</option>
                                <option value="WAREHOUSE" <%= "WAREHOUSE".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Warehouse
                                </option>
                                <option value="STORE" <%= "STORE".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Store
                                </option>
                                <option value="PHARMACY" <%= "PHARMACY".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Pharmacy
                                </option>
                                <option value="DISTRIBUTION_CENTER" <%= "DISTRIBUTION_CENTER".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Distribution Center
                                </option>
                                <option value="COLD_STORAGE" <%= "COLD_STORAGE".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Cold Storage
                                </option>
                                <option value="RETAIL_OUTLET" <%= "RETAIL_OUTLET".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Retail Outlet
                                </option>
                                <option value="BRANCH" <%= "BRANCH".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Branch
                                </option>
                                <option value="MAIN_OFFICE" <%= "MAIN_OFFICE".equals(location.getLocationType()) ? "selected" : "" %>>
                                    Main Office
                                </option>
                            </select>
                            <span class="form-hint">Select the type of location</span>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Address</label>
                            <textarea name="address" 
                                      class="form-textarea" 
                                      placeholder="Enter complete address"><%= location.getAddress() != null ? location.getAddress() : "" %></textarea>
                            <span class="form-hint">Physical address of the location (optional)</span>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Contact Person</label>
                            <input type="text" 
                                   name="contactPerson" 
                                   class="form-input" 
                                   value="<%= location.getContactPerson() != null ? location.getContactPerson() : "" %>"
                                   placeholder="e.g., John Doe">
                            <span class="form-hint">Name of person in charge (optional)</span>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">Phone</label>
                            <input type="tel" 
                                   name="phone" 
                                   class="form-input" 
                                   value="<%= location.getPhone() != null ? location.getPhone() : "" %>"
                                   minlength="8"
                                   maxlength="20"
                                   placeholder="e.g., +1-234-567-8900">
                            <span class="form-hint">Phone number (8-20 characters, optional)</span>
                        </div>
                        
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">✓ Update Location</button>
                            <a href="${pageContext.request.contextPath}/locations" class="btn btn-secondary">Cancel</a>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
