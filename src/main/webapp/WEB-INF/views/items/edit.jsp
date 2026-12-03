<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Item, model.Category, java.util.List, java.util.Map" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Modifier Produit - KeclaSARL Yaoundé Jouvence</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1000px;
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
        
        .item-info-card {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .item-info-card h4 {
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
        
        .form-input:disabled,
        .form-select:disabled {
            background: rgba(0, 0, 0, 0.02);
            cursor: not-allowed;
            opacity: 0.7;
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
        
        .unit-selector {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 8px;
        }
        
        .unit-option {
            padding: 4px 12px;
            border: 1px solid var(--border);
            border-radius: 6px;
            font-size: 13px;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        
        .unit-option:hover {
            background: rgba(44, 95, 93, 0.05);
            border-color: var(--primary);
        }
        
        .unit-option.active {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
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
            
            <%
                Map<String, Object> itemDetails = (Map<String, Object>) request.getAttribute("itemDetails");
                Item item = (Item) itemDetails.get("item");
                Category category = (Category) itemDetails.get("category");
                List<Category> allCategories = (List<Category>) request.getAttribute("categories");
                
                // Common units for perishable goods
                String[] commonUnits = {"Each", "Kg", "Gram", "Liter", "ml", "Pack", "Box", "Case", "Dozen"};
            %>
            
            <div class="content-container">
                <div class="page-header">
                    <div class="page-title">
                        <h1>Modifier la Boisson / Produit</h1>
                        <p>Update item information and settings</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/items" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to Items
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
                
                <div class="item-info-card">
                    <h4>Item Information</h4>
                    <div class="info-grid">
                        <div class="info-item">
                            <div class="info-label">Item ID</div>
                            <div class="info-value"><%= item.getItemID() %></div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Created On</div>
                            <div class="info-value">
                                <%= itemDetails.containsKey("createdAt") ? itemDetails.get("createdAt") : "N/A" %>
                            </div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Last Modified</div>
                            <div class="info-value">
                                <%= itemDetails.containsKey("lastModified") ? itemDetails.get("lastModified") : "N/A" %>
                            </div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Current Stock</div>
                            <div class="info-value">
                                <%= itemDetails.containsKey("currentStock") ? itemDetails.get("currentStock") : "0" %> 
                                <%= item.getUnit() %>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="form-container">
                    <div class="form-header">
                        <h2>Item Details</h2>
                        <p>Update item information for accurate inventory tracking</p>
                    </div>
                    
                    <form method="post" action="${pageContext.request.contextPath}/items/edit" id="itemForm">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="itemID" value="<%= item.getItemID() %>">
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="itemName" class="form-label">
                                    Item Name
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="text" 
                                    id="itemName" 
                                    name="itemName" 
                                    class="form-input"
                                    value="<%= item.getItemName() != null ? item.getItemName() : "" %>"
                                    required
                                    maxlength="200"
                                    autofocus
                                >
                                <div class="form-help">Maximum 200 characters</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="categoryID" class="form-label">
                                    Category
                                    <span class="required">*</span>
                                </label>
                                <select id="categoryID" name="categoryID" class="form-select" required>
                                    <option value="">Select Category</option>
                                    <%
                                        if (allCategories != null) {
                                            for (Category cat : allCategories) {
                                                boolean selected = cat.getCategoryID() == item.getCategoryID();
                                    %>
                                        <option value="<%= cat.getCategoryID() %>" <%= selected ? "selected" : "" %>>
                                            <%= cat.getCategoryName() %>
                                        </option>
                                    <%
                                            }
                                        }
                                    %>
                                </select>
                                <div class="form-help">
                                    Current: <strong><%= category != null ? category.getCategoryName() : "N/A" %></strong>
                                </div>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="barcode" class="form-label">
                                    Barcode / SKU
                                </label>
                                <input 
                                    type="text" 
                                    id="barcode" 
                                    name="barcode" 
                                    class="form-input"
                                    value="<%= item.getBarcode() != null ? item.getBarcode() : "" %>"
                                    pattern="[0-9]{8,13}"
                                    title="Barcode must be 8-13 digits"
                                    placeholder="123456789012"
                                >
                                <div class="form-help">Optional. 8-13 digits (UPC/EAN format)</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="unitPrice" class="form-label">
                                    Unit Price
                                    <span class="required">*</span>
                                </label>
                                <div style="position: relative;">
                                    <span style="position: absolute; right: 12px; top: 50%; transform: translateY(-50%); color: var(--text-muted); font-size: 12px; font-weight: 600;">FCFA</span>
                                    <input 
                                        type="number" 
                                        id="unitPrice" 
                                        name="unitPrice" 
                                        class="form-input" 
                                        style="padding-right: 54px;"
                                        value="<%= item.getUnitPrice() %>"
                                        step="50"
                                        min="1"
                                        required
                                        placeholder="7500"
                                    >
                                </div>
                                <div class="form-help">Prix unitaire en FCFA</div>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="unit" class="form-label">
                                    Unit of Measure
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="text" 
                                    id="unit" 
                                    name="unit" 
                                    class="form-input"
                                    value="<%= item.getUnit() != null ? item.getUnit() : "" %>"
                                    required
                                    maxlength="50"
                                    placeholder="e.g., Each, Kg, Liter"
                                >
                                <div class="form-help">How this item is measured</div>
                                
                                <div class="unit-selector">
                                    <% 
                                        String currentUnit = item.getUnit() != null ? item.getUnit() : "";
                                        for (String unit : commonUnits) {
                                            boolean isActive = unit.equalsIgnoreCase(currentUnit);
                                    %>
                                        <span class="unit-option <%= isActive ? "active" : "" %>" 
                                              onclick="document.getElementById('unit').value = '<%= unit %>'; updateUnitOptions(this);">
                                            <%= unit %>
                                        </span>
                                    <% } %>
                                </div>
                            </div>
                            
                            <div class="form-group">
                                <label for="reorderLevel" class="form-label">
                                    Reorder Level
                                    <span class="required">*</span>
                                </label>
                                <input 
                                    type="number" 
                                    id="reorderLevel" 
                                    name="reorderLevel" 
                                    class="form-input"
                                    value="<%= item.getReorderLevel() %>"
                                    min="0"
                                    step="1"
                                    required
                                    placeholder="0"
                                >
                                <div class="form-help">System will alert when stock falls below this level</div>
                                
                                <% if (itemDetails.containsKey("currentStock")) { 
                                    int currentStock = (int) itemDetails.get("currentStock");
                                    int reorderLevel = item.getReorderLevel();
                                    String statusClass = currentStock <= reorderLevel ? "style='color: var(--error); font-weight: 600;'" : 
                                                      currentStock <= reorderLevel * 1.5 ? "style='color: var(--warning); font-weight: 600;'" : 
                                                      "style='color: var(--success); font-weight: 600;'";
                                %>
                                    <div class="form-help">
                                        Current stock: <span <%= statusClass %>><%= currentStock %></span> <%= item.getUnit() %>
                                    </div>
                                <% } %>
                            </div>
                        </div>
                        
                        <div class="form-group full-width">
                            <label for="description" class="form-label">
                                Description
                            </label>
                            <textarea 
                                id="description" 
                                name="description" 
                                class="form-textarea"
                                maxlength="500"
                                placeholder="Enter item description, storage requirements, or other notes..."
                            ><%= item.getDescription() != null ? item.getDescription() : "" %></textarea>
                            <div class="form-help">
                                <span id="charCount">0</span>/500 characters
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
                            
                            <a href="${pageContext.request.contextPath}/items" class="btn btn-secondary">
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
                                <span>Delete Item</span>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Form validation
        document.getElementById('itemForm').addEventListener('submit', function(e) {
            const itemName = document.getElementById('itemName').value;
            const unitPrice = document.getElementById('unitPrice').value;
            const reorderLevel = document.getElementById('reorderLevel').value;
            
            // Basic validation
            if (itemName.trim().length < 2) {
                e.preventDefault();
                alert('Error: Item name must be at least 2 characters long.');
                document.getElementById('itemName').focus();
                return false;
            }
            
            if (parseFloat(unitPrice) <= 0) {
                e.preventDefault();
                alert('Error: Unit price must be greater than 0.');
                document.getElementById('unitPrice').focus();
                return false;
            }
            
            if (parseInt(reorderLevel) < 0) {
                e.preventDefault();
                alert('Error: Reorder level cannot be negative.');
                document.getElementById('reorderLevel').focus();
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
            if (confirm('Are you sure you want to delete this item?\n\nThis action will remove all associated batches and cannot be undone.')) {
                window.location.href = '${pageContext.request.contextPath}/items/edit?action=delete&itemID=<%= item.getItemID() %>';
            }
        }
        
        // Character count for description
        const descriptionField = document.getElementById('description');
        const charCount = document.getElementById('charCount');
        
        descriptionField.addEventListener('input', function() {
            charCount.textContent = this.value.length;
            
            // Change color based on length
            if (this.value.length > 450) {
                charCount.style.color = 'var(--warning)';
            } else if (this.value.length > 490) {
                charCount.style.color = 'var(--error)';
            } else {
                charCount.style.color = 'var(--text-muted)';
            }
        });
        
        // Initialize character count
        charCount.textContent = descriptionField.value.length;
        
        // Unit selector
        function updateUnitOptions(selectedElement) {
            document.querySelectorAll('.unit-option').forEach(el => {
                el.classList.remove('active');
            });
            selectedElement.classList.add('active');
        }
        
        // Real-time unit price formatting
        document.getElementById('unitPrice').addEventListener('blur', function() {
            const value = parseFloat(this.value);
            if (!isNaN(value) && value >= 0) {
                this.value = value.toFixed(2);
            }
        });
        
        // Track form changes for unsaved changes warning
        let formChanged = false;
        const originalFormData = new FormData(document.getElementById('itemForm'));
        
        document.querySelectorAll('#itemForm input, #itemForm select, #itemForm textarea').forEach(element => {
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
        document.getElementById('itemForm').addEventListener('submit', function() {
            formChanged = false;
        });
    </script>
</body>
</html>