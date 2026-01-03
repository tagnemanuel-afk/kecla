<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Location - Stock Management System</title>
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
        
        .guidelines-box {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .guidelines-box h4 {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .guidelines-list {
            margin: 0;
            padding-left: 20px;
            color: var(--text-muted);
            font-size: 13px;
        }
        
        .guidelines-list li {
            margin-bottom: 6px;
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
        
        .location-type-info {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
            margin-top: 16px;
        }
        
        .type-item {
            padding: 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            text-align: center;
        }
        
        .type-item:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .type-item.selected {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.05);
        }
        
        .type-name {
            font-weight: 600;
            font-size: 14px;
            color: var(--text);
            margin-bottom: 4px;
        }
        
        .type-desc {
            font-size: 12px;
            color: var(--text-muted);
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
            
            .location-type-info {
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
                        <h1>Add New Location</h1>
                        <p>Create a new location for inventory management</p>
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
                
                <div class="guidelines-box">
                    <h4>
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M13 16h-1v-4h1m0-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                        </svg>
                        Location Creation Guidelines
                    </h4>
                    <ul class="guidelines-list">
                        <li>Location names must be unique across the system</li>
                        <li>Choose the appropriate location type based on purpose</li>
                        <li>Provide complete contact information for better coordination</li>
                        <li>Consider storage capacity when selecting location type</li>
                        <li>Regular locations should be marked as active by default</li>
                    </ul>
                </div>
                
                <form action="${pageContext.request.contextPath}/locations/add" method="post" id="locationForm">
                    <input type="hidden" name="action" value="create">
                    
                    <div class="form-container">
                        <div class="form-header">
                            <h2>Location Information</h2>
                            <p>Enter complete location details for proper inventory management</p>
                        </div>
                        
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
                                value="<%= request.getAttribute("locationName") != null ? request.getAttribute("locationName") : "" %>"
                                required 
                                maxlength="100"
                                placeholder="e.g., Central Warehouse, Downtown Pharmacy"
                            >
                            <div class="form-help">Unique identifier for this location (maximum 100 characters)</div>
                        </div>
                        
                        <div class="form-group">
                            <label for="locationType" class="form-label">
                                Location Type
                                <span class="required">*</span>
                            </label>
                            <select id="locationType" name="locationType" class="form-select" required>
                                <option value="">-- Select Location Type --</option>
                                <option value="WAREHOUSE" <%= "WAREHOUSE".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Warehouse
                                </option>
                                <option value="STORE" <%= "STORE".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Store
                                </option>
                                <option value="PHARMACY" <%= "PHARMACY".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Pharmacy
                                </option>
                                <option value="DISTRIBUTION_CENTER" <%= "DISTRIBUTION_CENTER".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Distribution Center
                                </option>
                                <option value="COLD_STORAGE" <%= "COLD_STORAGE".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Cold Storage
                                </option>
                                <option value="RETAIL_OUTLET" <%= "RETAIL_OUTLET".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Retail Outlet
                                </option>
                                <option value="BRANCH" <%= "BRANCH".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Branch
                                </option>
                                <option value="MAIN_OFFICE" <%= "MAIN_OFFICE".equals(request.getAttribute("locationType")) ? "selected" : "" %>>
                                    Main Office
                                </option>
                            </select>
                            <div class="form-help">Select the type of location based on its purpose</div>
                        </div>
                        
                        <div class="form-group full-width">
                            <label for="address" class="form-label">
                                Complete Address
                            </label>
                            <textarea 
                                id="address" 
                                name="address" 
                                class="form-textarea" 
                                maxlength="500" 
                                placeholder="Street address, city, state, zip code, country"
                            ><%= request.getAttribute("address") != null ? request.getAttribute("address") : "" %></textarea>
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
                                    value="<%= request.getAttribute("contactPerson") != null ? request.getAttribute("contactPerson") : "" %>"
                                    maxlength="100"
                                    placeholder="e.g., John Smith, Manager"
                                >
                                <div class="form-help">Name of person responsible for this location</div>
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
                                    value="<%= request.getAttribute("phone") != null ? request.getAttribute("phone") : "" %>"
                                    pattern="[0-9+\-\s()]{8,20}"
                                    title="8-20 digits, may include +, -, (, )"
                                    placeholder="e.g., +1 (555) 123-4567"
                                >
                                <div class="form-help">Primary contact number for this location</div>
                            </div>
                        </div>
                        
                        <div class="form-group full-width">
                            <label class="form-label">
                                Additional Notes
                            </label>
                            <textarea 
                                id="notes" 
                                name="notes" 
                                class="form-textarea" 
                                maxlength="1000" 
                                placeholder="Any additional information about this location, such as operating hours, special requirements, or access instructions"
                            ><%= request.getAttribute("notes") != null ? request.getAttribute("notes") : "" %></textarea>
                            <div class="form-help">Optional additional information (maximum 1000 characters)</div>
                        </div>
                        
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M5 13l4 4L19 7"/>
                                    </svg>
                                </span>
                                <span>Create Location</span>
                            </button>
                            
                            <a href="${pageContext.request.contextPath}/locations" class="btn btn-secondary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M6 18L18 6M6 6l12 12"/>
                                    </svg>
                                </span>
                                <span>Cancel</span>
                            </a>
                        </div>
                    </div>
                </form>
            </div>
        </main>
    </div>
    
    <script>
        // Form validation
        document.getElementById('locationForm').addEventListener('submit', function(e) {
            const locationName = document.getElementById('locationName').value.trim();
            const locationType = document.getElementById('locationType').value;
            
            if (locationName.length < 2) {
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
            
            // Validate phone number if provided
            const phone = document.getElementById('phone').value.trim();
            if (phone && !/^[0-9+\-\s()]{8,20}$/.test(phone)) {
                e.preventDefault();
                alert('Error: Phone number must be 8-20 digits and may include +, -, (, ) only.');
                document.getElementById('phone').focus();
                return false;
            }
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<span>Creating Location...</span>';
            
            // Revert button text after 5 seconds if still disabled
            setTimeout(() => {
                if (submitBtn.disabled) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = originalText;
                }
            }, 5000);
        });
        
        // Auto-format phone number
        document.getElementById('phone').addEventListener('input', function(e) {
            let value = e.target.value.replace(/\D/g, '');
            if (value.length > 3 && value.length <= 6) {
                value = value.replace(/(\d{3})(\d+)/, '($1) $2');
            } else if (value.length > 6) {
                value = value.replace(/(\d{3})(\d{3})(\d+)/, '($1) $2-$3');
            }
            e.target.value = value;
        });
        
        // Location name validation for uniqueness (simulated)
        document.getElementById('locationName').addEventListener('blur', function() {
            const locationName = this.value.trim();
            if (locationName.length >= 2) {
                // In a real application, you would make an AJAX call here to check uniqueness
                // For now, we'll just simulate with basic validation
                if (locationName.toLowerCase().includes('test')) {
                    this.style.borderColor = 'var(--warning)';
                    this.style.boxShadow = '0 0 0 3px rgba(245, 158, 11, 0.1)';
                } else {
                    this.style.borderColor = 'var(--success)';
                    this.style.boxShadow = '0 0 0 3px rgba(5, 150, 105, 0.1)';
                }
            }
        });
        
        // Track form changes for unsaved changes warning
        let formChanged = false;
        const originalFormData = new FormData(document.getElementById('locationForm'));
        
        document.querySelectorAll('#locationForm input, #locationForm select, #locationForm textarea').forEach(element => {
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
        document.getElementById('locationForm').addEventListener('submit', function() {
            formChanged = false;
        });
        
        // Character counter for text areas
        function setupCharacterCounters() {
            const textareas = document.querySelectorAll('.form-textarea[maxlength]');
            textareas.forEach(textarea => {
                const maxLength = parseInt(textarea.getAttribute('maxlength'));
                const helpDiv = textarea.nextElementSibling;
                
                if (helpDiv && helpDiv.classList.contains('form-help')) {
                    const counter = document.createElement('div');
                    counter.className = 'character-counter';
                    counter.style.fontSize = '12px';
                    counter.style.color = 'var(--text-muted)';
                    counter.style.marginTop = '4px';
                    counter.style.textAlign = 'right';
                    
                    textarea.parentNode.insertBefore(counter, helpDiv.nextSibling);
                    
                    function updateCounter() {
                        const currentLength = textarea.value.length;
                        counter.textContent = `${currentLength} / ${maxLength} characters`;
                        
                        if (currentLength > maxLength * 0.9) {
                            counter.style.color = 'var(--warning)';
                        } else if (currentLength > maxLength) {
                            counter.style.color = 'var(--error)';
                        } else {
                            counter.style.color = 'var(--text-muted)';
                        }
                    }
                    
                    textarea.addEventListener('input', updateCounter);
                    updateCounter(); // Initial update
                }
            });
        }
        
        // Initialize character counters when page loads
        window.addEventListener('DOMContentLoaded', setupCharacterCounters);
    </script>
</body>
</html>