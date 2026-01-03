<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Category, java.util.Map" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Category - Stock Management System</title>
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
        
        .category-info-card {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .category-info-card h4 {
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
        
        .form-input,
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
        
        .character-counter {
            font-size: 12px;
            color: var(--text-muted);
            text-align: right;
            margin-top: 4px;
        }
        
        .character-counter.warning {
            color: var(--warning);
        }
        
        .character-counter.error {
            color: var(--error);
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
                        <h1>Edit Category</h1>
                        <p>Update category information</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/categories" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Categories
                    </a>
                </div>
                
                <%
                    Map<String, Object> categoryDetails = (Map<String, Object>) request.getAttribute("categoryDetails");
                    Category category = (Category) categoryDetails.get("category");
                %>
                
                <div class="form-container">
                    <div class="form-header">
                        <h2>Category Details</h2>
                        <p>Update category information. Changes will affect all items in this category.</p>
                    </div>
                    
                    <div class="category-info-card">
                        <h4>Category Information</h4>
                        <div class="info-grid">
                            <div class="info-item">
                                <div class="info-label">Category ID</div>
                                <div class="info-value"><%= category.getCategoryID() %></div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Items in Category</div>
                                <div class="info-value">
                                    <%= categoryDetails.containsKey("itemCount") ? categoryDetails.get("itemCount") : "0" %>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Created On</div>
                                <div class="info-value">
                                    <%= categoryDetails.containsKey("createdAt") ? categoryDetails.get("createdAt") : "N/A" %>
                                </div>
                            </div>
                            <div class="info-item">
                                <div class="info-label">Last Modified</div>
                                <div class="info-value">
                                    <%= categoryDetails.containsKey("lastModified") ? categoryDetails.get("lastModified") : "N/A" %>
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
                        <div class="alert alert-success">
                            <span><%= request.getAttribute("success") %></span>
                        </div>
                    <% } %>
                    
                    <form method="post" action="${pageContext.request.contextPath}/categories/edit" id="categoryForm">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="categoryID" value="<%= category.getCategoryID() %>">
                        
                        <div class="form-group">
                            <label for="categoryName" class="form-label">
                                Category Name
                                <span class="required">*</span>
                            </label>
                            <input 
                                type="text" 
                                id="categoryName" 
                                name="categoryName" 
                                class="form-input"
                                value="<%= category.getCategoryName() != null ? category.getCategoryName() : "" %>"
                                required
                                maxlength="100"
                                autofocus
                                placeholder="e.g., Pharmaceuticals, Consumables, Equipment"
                            >
                            <div class="form-help">Unique name for this category (maximum 100 characters)</div>
                            <div id="nameCounter" class="character-counter">0/100</div>
                        </div>
                        
                        <div class="form-group">
                            <label for="description" class="form-label">
                                Description
                            </label>
                            <textarea 
                                id="description" 
                                name="description" 
                                class="form-textarea"
                                maxlength="500"
                                placeholder="Enter a description for this category..."
                            ><%= category.getDescription() != null ? category.getDescription() : "" %></textarea>
                            <div class="form-help">Optional description for this category (maximum 500 characters)</div>
                            <div id="descCounter" class="character-counter">0/500</div>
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
                            
                            <a href="${pageContext.request.contextPath}/categories" class="btn btn-secondary">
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
                                <span>Delete Category</span>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Character counters
        const nameInput = document.getElementById('categoryName');
        const descInput = document.getElementById('description');
        const nameCounter = document.getElementById('nameCounter');
        const descCounter = document.getElementById('descCounter');
        
        function updateCharacterCounters() {
            const nameLength = nameInput.value.length;
            const descLength = descInput.value.length;
            
            nameCounter.textContent = `${nameLength}/100`;
            descCounter.textContent = `${descLength}/500`;
            
            // Add warning classes
            if (nameLength > 90) {
                nameCounter.classList.add('warning');
                if (nameLength >= 100) nameCounter.classList.add('error');
            } else {
                nameCounter.classList.remove('warning', 'error');
            }
            
            if (descLength > 450) {
                descCounter.classList.add('warning');
                if (descLength >= 500) descCounter.classList.add('error');
            } else {
                descCounter.classList.remove('warning', 'error');
            }
        }
        
        // Initialize counters
        nameInput.addEventListener('input', updateCharacterCounters);
        descInput.addEventListener('input', updateCharacterCounters);
        window.addEventListener('DOMContentLoaded', updateCharacterCounters);
        
        // Form validation
        document.getElementById('categoryForm').addEventListener('submit', function(e) {
            const categoryName = document.getElementById('categoryName').value.trim();
            
            if (!categoryName) {
                e.preventDefault();
                alert('Error: Category name is required.');
                document.getElementById('categoryName').focus();
                return false;
            }
            
            if (categoryName.length < 2) {
                e.preventDefault();
                alert('Error: Category name must be at least 2 characters long.');
                document.getElementById('categoryName').focus();
                return false;
            }
            
            if (categoryName.length > 100) {
                e.preventDefault();
                alert('Error: Category name cannot exceed 100 characters.');
                document.getElementById('categoryName').focus();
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
            const itemCount = <%= categoryDetails.containsKey("itemCount") ? categoryDetails.get("itemCount") : 0 %>;
            
            if (itemCount > 0) {
                alert('Cannot delete category. There are ' + itemCount + ' items assigned to this category. Please reassign or delete those items first.');
                return;
            }
            
            if (confirm('Are you sure you want to delete this category?\n\nThis action cannot be undone.')) {
                window.location.href = '${pageContext.request.contextPath}/categories/delete?categoryID=<%= category.getCategoryID() %>';
            }
        }
        
        // Track form changes
        let formChanged = false;
        const originalFormData = new FormData(document.getElementById('categoryForm'));
        
        document.querySelectorAll('#categoryForm input, #categoryForm textarea').forEach(element => {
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
        document.getElementById('categoryForm').addEventListener('submit', function() {
            formChanged = false;
        });
        
        // Auto-save suggestion (optional feature)
        let autoSaveTimeout;
        function suggestAutoSave() {
            if (formChanged) {
                clearTimeout(autoSaveTimeout);
                autoSaveTimeout = setTimeout(() => {
                    if (formChanged && confirm('Would you like to save your changes?')) {
                        document.getElementById('categoryForm').submit();
                    }
                }, 30000); // Suggest after 30 seconds of inactivity
            }
        }
        
        // Add idle detection for auto-save suggestion
        document.addEventListener('mousemove', suggestAutoSave);
        document.addEventListener('keypress', suggestAutoSave);
    </script>
</body>
</html>