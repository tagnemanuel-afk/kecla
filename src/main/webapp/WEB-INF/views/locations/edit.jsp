<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Location" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Location - Stock Management System</title>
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
        
        .location-info-card {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .location-info-card h4 {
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
        
        .alert-success {
            background: rgba(5, 150, 105, 0.05);
            color: var(--success);
            border-color: rgba(5, 150, 105, 0.2);
        }
        
        .alert-success:before {
            background-image: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="%23059669"><path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/></svg>');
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
        .form-select,
        .form-textarea {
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
        .form-select:focus,
        .form-textarea:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .form-textarea {
            min-height: 100px;
            resize: vertical;
            line-height: 1.5;
        }
        
        .form-help {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 6px;
        }
        
        .capacity-info {
            background: rgba(245, 158, 11, 0.05);
            border: 1px solid rgba(245, 158, 11, 0.2);
            border-radius: 10px;
            padding: 16px;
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
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Edit Location</h1>
                        <p>Update location information and settings</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/locations" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Locations
                    </a>
                </div>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error">
                        <span><%= request.getAttribute("error") %></span>
                    </div>
                <% } %>
                
                <% if (request.getAttribute("success") != null) { %>
                    <div class="alert alert-success">
                        <span><%= request.getAttribute("success") %></span>
                    </div>
                <% } %>
                
                <div class="form-container">
                    <div class="form-header">
                        <h2>Location Details</h2>
                        <p>Update location information and configuration</p>
                    </div>
                    
                    <div class="location-info-card">
                        <h4>Location Information</h4>
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Location ID</div>
                                <div class="info-value"><%= location.getLocationID() %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Status</div>
                                <div class="info-value">
                                    <span style="color: var(--success); font-weight: 600;">Active</span>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Created</div>
                                <div class="info-value">
                                    <%= request.getAttribute("createdAt") != null ? request.getAttribute("createdAt") : "N/A" %>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Last Updated</div>
                                <div class="info-value">
                                    <%= request.getAttribute("lastUpdated") != null ? request.getAttribute("lastUpdated") : "N/A" %>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <form action="${pageContext.request.contextPath}/locations/edit" method="post" id="editForm">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="locationID" value="<%= location.getLocationID() %>">
                        
                        <div class="form-group">
                            <label for="locationName" class="form-label">
                                Location Name
                                <span class="required">*</span>
                            </label>
                            <input 
                                type="text" 
                                id="locationName" 
                                name="locationName" 
                                class="form-input"
                                value="<%= location.getLocationName() != null ? location.getLocationName() : "" %>"
                                required
                                maxlength="100"
                                placeholder="e.g., Main Warehouse, Downtown Pharmacy"
                            >
                            <div class="form-help">Unique name for the location (maximum 100 characters)</div>
                        </div>
                        
                        <div class="form-group">
                            <label for="locationType" class="form-label">
                                Location Type
                                <span class="required">*</span>
                            </label>
                            <select id="locationType" name="locationType" class="form-select" required>
                                <option value="">-- Select Location Type --</option>
                                <option value="WAREHOUSE" <%= "WAREHOUSE".equals(location.getLocationType()) ? "selected" : "" %>>Warehouse</option>
                                <option value="STORE" <%= "STORE".equals(location.getLocationType()) ? "selected" : "" %>>Store</option>
                                <option value="PHARMACY" <%= "PHARMACY".equals(location.getLocationType()) ? "selected" : "" %>>Pharmacy</option>
                                <option value="DISTRIBUTION_CENTER" <%= "DISTRIBUTION_CENTER".equals(location.getLocationType()) ? "selected" : "" %>>Distribution Center</option>
                                <option value="COLD_STORAGE" <%= "COLD_STORAGE".equals(location.getLocationType()) ? "selected" : "" %>>Cold Storage</option>
                                <option value="RETAIL_OUTLET" <%= "RETAIL_OUTLET".equals(location.getLocationType()) ? "selected" : "" %>>Retail Outlet</option>
                                <option value="BRANCH" <%= "BRANCH".equals(location.getLocationType()) ? "selected" : "" %>>Branch</option>
                                <option value="MAIN_OFFICE" <%= "MAIN_OFFICE".equals(location.getLocationType()) ? "selected" : "" %>>Main Office</option>
                            </select>
                            <div class="form-help">Select the type of location facility</div>
                        </div>
                        
                        <div class="form-group">
                            <label for="address" class="form-label">
                                Address
                            </label>
                            <textarea 
                                id="address" 
                                name="address" 
                                class="form-textarea" 
                                maxlength="500"
                                placeholder="Enter complete address including street, city, state, and zip code"
                            ><%= location.getAddress() != null ? location.getAddress() : "" %></textarea>
                            <div class="form-help">Physical address of the location (maximum 500 characters)</div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="contactPerson" class="form-label">
                                    Contact Person
                                </label>
                                <input 
                                    type="text" 
                                    id="contactPerson" 
                                    name="contactPerson" 
                                    class="form-input"
                                    value="<%= location.getContactPerson() != null ? location.getContactPerson() : "" %>"
                                    maxlength="100"
                                    placeholder="e.g., John Doe, Store Manager"
                                >
                                <div class="form-help">Name of the person in charge at this location</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="phone" class="form-label">
                                    Phone Number
                                </label>
                                <input 
                                    type="tel" 
                                    id="phone" 
                                    name="phone" 
                                    class="form-input"
                                    value="<%= location.getPhone() != null ? location.getPhone() : "" %>"
                                    pattern="^[\+]?[1-9][\d]{0,15}$"
                                    maxlength="20"
                                    placeholder="e.g., +12345678900"
                                >
                                <div class="form-help">Contact phone number (maximum 20 characters)</div>
                            </div>
                        </div>
                        
                        <div class="capacity-info">
                            <div style="display: flex; align-items: flex-start; gap: 10px;">
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"/>
                                </svg>
                                <div>
                                    <strong>Note:</strong> Location capacity settings and inventory limits 
                                    are managed separately through the inventory configuration.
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
                            
                            <a href="${pageContext.request.contextPath}/locations" class="btn btn-secondary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M6 18L18 6M6 6l12 12"/>
                                    </svg>
                                </span>
                                <span>Cancel</span>
                            </a>
                            
                            <button type="button" class="btn btn-danger" onclick="confirmDeactivate()">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M10 14l2-2m0 0l2-2m-2 2l-2-2m2 2l2 2m7-2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                    </svg>
                                </span>
                                <span>Deactivate Location</span>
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
            const locationName = document.getElementById('locationName').value;
            const locationType = document.getElementById('locationType').value;
            const phone = document.getElementById('phone').value;
            
            // Basic validation
            if (locationName.trim().length < 2) {
                e.preventDefault();
                alert('Error: Location name must be at least 2 characters long.');
                document.getElementById('locationName').focus();
                return false;
            }
            
            if (!locationType) {
                e.preventDefault();
                alert('Error: Please select a location type.');
                document.getElementById('locationType').focus();
                return false;
            }
            
            // Phone validation if provided
            if (phone && !/^[\+]?[1-9][\d]{0,15}$/.test(phone)) {
                e.preventDefault();
                alert('Error: Please enter a valid phone number.');
                document.getElementById('phone').focus();
                return false;
            }
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<span>Saving Changes...</span>';
            
            // Revert button text after 5 seconds if still disabled
            setTimeout(() => {
                if (submitBtn.disabled) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = originalText;
                }
            }, 5000);
        });
        
        // Deactivate location confirmation
        function confirmDeactivate() {
            if (confirm('Are you sure you want to deactivate this location?\n\nDeactivated locations cannot receive new inventory but existing stock will remain.\n\nThis action can be reversed later.')) {
                window.location.href = '${pageContext.request.contextPath}/locations/edit?action=deactivate&locationID=<%= location.getLocationID() %>';
            }
        }
        
        // Track form changes for unsaved changes warning
        let formChanged = false;
        const originalFormData = new FormData(document.getElementById('editForm'));
        
        document.querySelectorAll('#editForm input, #editForm select, #editForm textarea').forEach(element => {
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
        
        // Auto-format phone number
        document.getElementById('phone').addEventListener('input', function(e) {
            let value = e.target.value.replace(/\D/g, '');
            
            if (value.length > 0) {
                // Add + if starts with 1 and longer than 1 digit (international US)
                if (value.length > 1 && value.startsWith('1')) {
                    value = '+' + value;
                }
                // Format as (XXX) XXX-XXXX for US numbers
                if (value.length > 3 && value.length <= 6) {
                    value = value.replace(/(\d{3})(\d{1,3})/, '($1) $2');
                } else if (value.length > 6) {
                    value = value.replace(/(\d{3})(\d{3})(\d{1,4})/, '($1) $2-$3');
                }
            }
            
            e.target.value = value;
        });
        
        // Character counter for address textarea
        const addressTextarea = document.getElementById('address');
        const addressHelp = addressTextarea.nextElementSibling;
        
        addressTextarea.addEventListener('input', function() {
            const currentLength = this.value.length;
            const maxLength = this.maxLength;
            
            // Update help text with character count
            if (currentLength > 0) {
                addressHelp.textContent = `Physical address of the location (${currentLength}/${maxLength} characters)`;
                
                // Change color when approaching limit
                if (currentLength > maxLength * 0.9) {
                    addressHelp.style.color = 'var(--warning)';
                } else if (currentLength > maxLength) {
                    addressHelp.style.color = 'var(--error)';
                } else {
                    addressHelp.style.color = 'var(--text-muted)';
                }
            } else {
                addressHelp.textContent = 'Physical address of the location (maximum 500 characters)';
                addressHelp.style.color = 'var(--text-muted)';
            }
        });
    </script>
</body>
</html>