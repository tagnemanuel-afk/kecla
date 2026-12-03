<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Category, java.util.List" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ajouter un Produit - KeclaSARL Yaoundé Jouvence</title>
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
        
        .info-box {
            background: rgba(44, 95, 93, 0.02);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
        }
        
        .info-box h4 {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .info-list {
            margin: 0;
            padding-left: 20px;
            color: var(--text-muted);
            font-size: 13px;
        }
        
        .info-list li {
            margin-bottom: 6px;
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
                        <h1>Ajouter une Boisson / Produit</h1>
                        <p>Create a new product in your inventory catalog</p>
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
                
                <div class="info-box">
                    <h4>
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M13 16h-1v-4h1m0-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                        </svg>
                        Item Creation Guidelines
                    </h4>
                    <ul class="info-list">
                        <li>Item name should be descriptive and unique</li>
                        <li>Select the appropriate category for better organization</li>
                        <li>Barcode is optional but recommended for scanning</li>
                        <li>Set realistic reorder levels based on sales patterns</li>
                        <li>Complete descriptions help with inventory management</li>
                    </ul>
                </div>
                
                <form method="post" action="${pageContext.request.contextPath}/items/add" id="itemForm">
                    <input type="hidden" name="action" value="create">
                    
                    <div class="form-container">
                        <div class="form-header">
                            <h2>Product Information</h2>
                            <p>Enter complete item details for proper inventory management</p>
                        </div>
                        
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
                                    placeholder="e.g., Aspirin 500mg Tablets"
                                    required
                                    maxlength="200"
                                    autofocus
                                >
                                <div class="form-help">Enter the full product name (maximum 200 characters)</div>
                                <div class="character-counter" id="nameCounter">0/200</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="categoryID" class="form-label">
                                    Category
                                    <span class="required">*</span>
                                </label>
                                <select id="categoryID" name="categoryID" class="form-select" required>
                                    <option value="">-- Select Category --</option>
                                    <%
                                        List<Category> categories = (List<Category>) request.getAttribute("categories");
                                        if (categories != null) {
                                            for (Category cat : categories) {
                                    %>
                                        <option value="<%= cat.getCategoryID() %>"><%= cat.getCategoryName() %></option>
                                    <%
                                            }
                                        }
                                    %>
                                </select>
                                <div class="form-help">Select the product category for organization</div>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="barcode" class="form-label">
                                    Barcode (Optional)
                                </label>
                                <input 
                                    type="text" 
                                    id="barcode" 
                                    name="barcode" 
                                    class="form-input"
                                    placeholder="e.g., 123456789012"
                                    pattern="[0-9]{8,13}"
                                    title="Barcode must be 8-13 digits (UPC/EAN format)"
                                >
                                <div class="form-help">8-13 digit barcode (UPC/EAN format) - Optional</div>
                            </div>
                            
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
                                    placeholder="e.g., box, bottle, piece, pack"
                                    required
                                    maxlength="50"
                                >
                                <div class="form-help">How this item is measured and sold (e.g., per box, per bottle)</div>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="unitPrice" class="form-label">
                                    Prix Unitaire (FCFA)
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
                                        placeholder="7500"
                                        step="50"
                                        min="1"
                                        required
                                    >
                                </div>
                                <div class="form-help">Prix de vente par unité (en FCFA)</div>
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
                                    placeholder="10"
                                    min="0"
                                    value="10"
                                    required
                                >
                                <div class="form-help">System will alert when stock falls below this level</div>
                            </div>
                        </div>
                        
                        <div class="form-group full-width">
                            <label for="description" class="form-label">
                                Description (Optional)
                            </label>
                            <textarea 
                                id="description" 
                                name="description" 
                                class="form-textarea"
                                placeholder="Enter item description, usage instructions, storage requirements, or any other relevant information..."
                                maxlength="500"
                            ></textarea>
                            <div class="form-help">Additional information about the product (maximum 500 characters)</div>
                            <div class="character-counter" id="descCounter">0/500</div>
                        </div>
                        
                        <div class="form-actions">
                            <button type="submit" class="btn btn-primary">
                                <span class="btn-icon">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4"/>
                                    </svg>
                                </span>
                                <span>Create Item</span>
                            </button>
                            
                            <a href="${pageContext.request.contextPath}/items" class="btn btn-secondary">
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
        // Character counters
        function updateCharacterCounter(element, counterId, maxLength) {
            const counter = document.getElementById(counterId);
            const length = element.value.length;
            counter.textContent = `${length}/${maxLength}`;
            
            // Update color based on usage
            if (length > maxLength * 0.9) {
                counter.className = 'character-counter error';
            } else if (length > maxLength * 0.75) {
                counter.className = 'character-counter warning';
            } else {
                counter.className = 'character-counter';
            }
        }
        
        // Initialize character counters
        const itemNameInput = document.getElementById('itemName');
        const descriptionInput = document.getElementById('description');
        
        itemNameInput.addEventListener('input', () => {
            updateCharacterCounter(itemNameInput, 'nameCounter', 200);
        });
        
        descriptionInput.addEventListener('input', () => {
            updateCharacterCounter(descriptionInput, 'descCounter', 500);
        });
        
        // Initialize counters on page load
        window.addEventListener('DOMContentLoaded', () => {
            updateCharacterCounter(itemNameInput, 'nameCounter', 200);
            updateCharacterCounter(descriptionInput, 'descCounter', 500);
        });
        
        // Form validation
        document.getElementById('itemForm').addEventListener('submit', function(e) {
            const itemName = document.getElementById('itemName').value.trim();
            const unitPrice = document.getElementById('unitPrice').value;
            const reorderLevel = document.getElementById('reorderLevel').value;
            const barcode = document.getElementById('barcode').value;
            
            // Validate item name
            if (itemName.length < 2) {
                e.preventDefault();
                alert('Error: Item name must be at least 2 characters long.');
                document.getElementById('itemName').focus();
                return false;
            }
            
            // Validate unit price
            if (parseFloat(unitPrice) <= 0) {
                e.preventDefault();
                alert('Error: Unit price must be greater than 0.');
                document.getElementById('unitPrice').focus();
                return false;
            }
            
            // Validate reorder level
            if (parseInt(reorderLevel) < 0) {
                e.preventDefault();
                alert('Error: Reorder level cannot be negative.');
                document.getElementById('reorderLevel').focus();
                return false;
            }
            
            // Validate barcode format if provided
            if (barcode && !/^\d{8,13}$/.test(barcode)) {
                e.preventDefault();
                alert('Error: Barcode must be 8-13 digits only.');
                document.getElementById('barcode').focus();
                return false;
            }
            
            // Show loading state
            const submitBtn = this.querySelector('button[type="submit"]');
            const originalText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<span>Creating Item...</span>';
            
            // Revert button text after 5 seconds if still disabled
            setTimeout(() => {
                if (submitBtn.disabled) {
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = originalText;
                }
            }, 5000);
        });
        
        // Auto-capitalize first letter of each word in item name
        document.getElementById('itemName').addEventListener('blur', function() {
            const words = this.value.split(' ');
            const capitalizedWords = words.map(word => {
                return word.charAt(0).toUpperCase() + word.slice(1).toLowerCase();
            });
            this.value = capitalizedWords.join(' ');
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
        
        // Auto-focus on item name when page loads
        window.addEventListener('DOMContentLoaded', () => {
            document.getElementById('itemName').focus();
        });
    </script>
</body>
</html>