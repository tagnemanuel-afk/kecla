<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>New Stock Adjustment - Pharmacy Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2C5F5D;
            --primary-light: #3A7B78;
            --primary-dark: #1F4543;
            --secondary: #D4A574;
            --accent: #E8956F;
            --background: #F8F6F3;
            --surface: #FFFFFF;
            --text: #1A1A1A;
            --text-muted: #6B7280;
            --border: #E5E7EB;
            --success: #059669;
            --error: #DC2626;
            --warning: #F59E0B;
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
            max-width: 1000px;
        }
        
        .breadcrumb {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 1.5rem;
        }
        
        .breadcrumb a {
            color: var(--primary);
            text-decoration: none;
        }
        
        .page-header {
            margin-bottom: 2rem;
        }
        
        .page-header h1 {
            font-family: 'Literata', serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }
        
        .page-header p {
            color: var(--text-muted);
        }
        
        .alert {
            padding: 1rem 1.5rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            border-left: 4px solid var(--error);
        }
        
        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
            border-left: 4px solid var(--warning);
        }
        
        .form-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }
        
        .info-box {
            background: rgba(245, 158, 11, 0.05);
            border-left: 4px solid var(--warning);
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
        }
        
        .info-box strong {
            display: block;
            margin-bottom: 0.5rem;
            color: var(--warning);
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 1.5rem;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        .form-group.full-width {
            grid-column: 1 / -1;
        }
        
        .form-group label {
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--text);
            font-size: 0.9rem;
        }
        
        .form-group label .required {
            color: var(--error);
        }
        
        .form-group input,
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-size: 0.95rem;
            font-family: 'Manrope', sans-serif;
            transition: all 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.1);
        }
        
        .form-group textarea {
            resize: vertical;
            min-height: 100px;
        }
        
        .form-group small {
            margin-top: 0.25rem;
            color: var(--text-muted);
            font-size: 0.8rem;
        }
        
        .radio-group {
            display: flex;
            gap: 2rem;
            margin-top: 0.5rem;
        }
        
        .radio-option {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .radio-option input[type="radio"] {
            width: auto;
            margin: 0;
        }
        
        .radio-option label {
            margin: 0;
            font-weight: normal;
            cursor: pointer;
        }
        
        .stock-info {
            background: var(--background);
            padding: 1rem;
            border-radius: 8px;
            margin-top: 0.5rem;
            display: none;
        }
        
        .stock-info.show {
            display: block;
        }
        
        .stock-info-item {
            display: flex;
            justify-content: space-between;
            padding: 0.5rem 0;
            border-bottom: 1px solid var(--border);
        }
        
        .stock-info-item:last-child {
            border-bottom: none;
        }
        
        .adjustment-preview {
            background: var(--background);
            border: 2px solid var(--primary);
            border-radius: 12px;
            padding: 1.5rem;
            margin: 1.5rem 0;
            display: none;
        }
        
        .adjustment-preview.show {
            display: block;
        }
        
        .preview-header {
            font-weight: 600;
            color: var(--primary-dark);
            margin-bottom: 1rem;
            font-size: 1.1rem;
        }
        
        .preview-item {
            display: flex;
            justify-content: space-between;
            padding: 0.75rem;
            background: var(--surface);
            border-radius: 8px;
            margin-bottom: 0.5rem;
        }
        
        .preview-item:last-child {
            margin-bottom: 0;
        }
        
        .preview-value {
            font-weight: 600;
        }
        
        .preview-value.increase {
            color: var(--success);
        }
        
        .preview-value.decrease {
            color: var(--error);
        }
        
        .form-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
            padding-top: 1.5rem;
            border-top: 1px solid var(--border);
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
            font-size: 0.95rem;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
            box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2);
        }
        
        .btn-primary:hover {
            background: var(--primary-light);
            transform: translateY(-2px);
        }
        
        .btn-secondary {
            background: var(--border);
            color: var(--text);
        }
        
        .btn-secondary:hover {
            background: var(--text-muted);
            color: white;
        }
        
        @media (max-width: 1024px) {
            .main-content {
                margin-left: 200px;
            }
        }
        
        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }
            
            .content {
                padding: 1rem;
            }
            
            .form-grid {
                grid-template-columns: 1fr;
            }
            
            .form-actions {
                flex-direction: column-reverse;
            }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../../common/topbar.jsp" %>
            
            <div class="content">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/stock">Stock</a> / 
                    <a href="${pageContext.request.contextPath}/stock/adjustments">Adjustments</a> / 
                    <span>New Adjustment</span>
                </div>
                
                <div class="page-header">
                    <h1>⚙️ Stock Adjustment</h1>
                    <p>Create an adjustment for manual stock correction (requires approval)</p>
                </div>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error">
                        ❌ <%= request.getAttribute("error") %>
                    </div>
                <% } %>
                
                <div class="info-box">
                    <strong>⚠️ Important: Stock Adjustment Process</strong>
                    <ul style="margin-left: 1.5rem; margin-top: 0.5rem;">
                        <li>All adjustments require approval from an administrator</li>
                        <li>Provide a clear reason for the adjustment</li>
                        <li>Verify current stock levels before adjusting</li>
                        <li>Negative adjustments cannot exceed current stock</li>
                        <li>Use appropriate adjustment types for auditing</li>
                    </ul>
                </div>
                
                <div class="form-card">
                    <form method="post" action="${pageContext.request.contextPath}/stock/adjustments/add" id="adjustmentForm">
                        <input type="hidden" name="action" value="createAdjustment">
                        
                        <div class="form-grid">
                            <div class="form-group">
                                <label for="itemID">Item <span class="required">*</span></label>
                                <select id="itemID" name="itemID" required onchange="loadBatchesAndStock()">
                                    <option value="">Select Item</option>
                                    <%
                                        List<Item> items = (List<Item>) request.getAttribute("items");
                                        if (items != null) {
                                            for (Item item : items) {
                                    %>
                                        <option value="<%= item.getItemID() %>"><%= item.getItemName() %></option>
                                    <%
                                            }
                                        }
                                    %>
                                </select>
                                <small>Select the item to adjust</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="batchID">Batch Number <span class="required">*</span></label>
                                <select id="batchID" name="batchID" required onchange="updateStockInfo()">
                                    <option value="">Select Item First</option>
                                </select>
                                <small>Select the batch to adjust</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="locationID">Location <span class="required">*</span></label>
                                <select id="locationID" name="locationID" required onchange="updateStockInfo()">
                                    <option value="">Select Location</option>
                                    <%
                                        List<Location> locations = (List<Location>) request.getAttribute("locations");
                                        if (locations != null) {
                                            for (Location location : locations) {
                                    %>
                                        <option value="<%= location.getLocationID() %>">
                                            <%= location.getLocationName() %> (<%= location.getLocationType() %>)
                                        </option>
                                    <%
                                            }
                                        }
                                    %>
                                </select>
                                <small>Location where adjustment will be made</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="adjustmentType">Adjustment Type <span class="required">*</span></label>
                                <select id="adjustmentType" name="adjustmentType" required>
                                    <option value="">Select Type</option>
                                    <option value="Physical Count">Physical Count (Inventory)</option>
                                    <option value="Damaged">Damaged Goods</option>
                                    <option value="Expired">Expired Stock</option>
                                    <option value="Lost">Lost/Stolen</option>
                                    <option value="Found">Found Stock</option>
                                    <option value="System Error">System Error Correction</option>
                                    <option value="Other">Other</option>
                                </select>
                                <small>Reason category for this adjustment</small>
                            </div>
                            
                            <div class="form-group full-width">
                                <label>Adjustment Direction <span class="required">*</span></label>
                                <div class="radio-group">
                                    <div class="radio-option">
                                        <input type="radio" id="increase" name="direction" value="increase" onchange="updatePreview()">
                                        <label for="increase">➕ Increase Stock</label>
                                    </div>
                                    <div class="radio-option">
                                        <input type="radio" id="decrease" name="direction" value="decrease" onchange="updatePreview()">
                                        <label for="decrease">➖ Decrease Stock</label>
                                    </div>
                                </div>
                                <small>Choose whether to add or remove stock</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="quantity">Quantity <span class="required">*</span></label>
                                <input type="number" id="quantity" name="quantity" min="1" required 
                                       placeholder="Enter quantity" onchange="updatePreview()">
                                <small>Amount to adjust (always positive)</small>
                                
                                <div id="stockInfo" class="stock-info">
                                    <div class="stock-info-item">
                                        <span>Current Stock:</span>
                                        <strong id="currentStock">-</strong>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="form-group full-width">
                                <label for="reason">Detailed Reason <span class="required">*</span></label>
                                <textarea id="reason" name="reason" required 
                                          placeholder="Explain why this adjustment is necessary. Include details like physical count results, incident reports, etc."></textarea>
                                <small>Provide a clear explanation for auditing purposes</small>
                            </div>
                        </div>
                        
                        <!-- Adjustment Preview -->
                        <div id="adjustmentPreview" class="adjustment-preview">
                            <div class="preview-header">📊 Adjustment Preview</div>
                            <div class="preview-item">
                                <span>Current Stock Level:</span>
                                <span class="preview-value" id="previewCurrent">-</span>
                            </div>
                            <div class="preview-item">
                                <span>Adjustment:</span>
                                <span class="preview-value" id="previewAdjustment">-</span>
                            </div>
                            <div class="preview-item">
                                <span>New Stock Level:</span>
                                <span class="preview-value" id="previewNew">-</span>
                            </div>
                        </div>
                        
                        <div id="warningAlert" class="alert alert-warning" style="display: none;">
                            ⚠️ <span id="warningMessage"></span>
                        </div>
                        
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/stock/adjustments" class="btn btn-secondary">
                                ← Cancel
                            </a>
                            <button type="submit" class="btn btn-primary" id="submitBtn">
                                ✅ Submit for Approval
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        let currentStockLevel = 0;
        
        function loadBatchesAndStock() {
            const itemID = document.getElementById('itemID').value;
            const batchSelect = document.getElementById('batchID');
            
            if (!itemID) {
                batchSelect.innerHTML = '<option value="">Select Item First</option>';
                document.getElementById('stockInfo').classList.remove('show');
                document.getElementById('adjustmentPreview').classList.remove('show');
                return;
            }
            
            batchSelect.innerHTML = '<option value="">Loading batches...</option>';
            
            setTimeout(() => {
                batchSelect.innerHTML = `
                    <option value="">Select Batch</option>
                    <option value="1" data-stock="100">BATCH-001 (Exp: 2025-12-31)</option>
                    <option value="2" data-stock="50">BATCH-002 (Exp: 2026-01-15)</option>
                `;
            }, 500);
        }
        
        function updateStockInfo() {
            const batchSelect = document.getElementById('batchID');
            const selectedOption = batchSelect.options[batchSelect.selectedIndex];
            const locationID = document.getElementById('locationID').value;
            
            if (!batchSelect.value || !locationID) {
                document.getElementById('stockInfo').classList.remove('show');
                document.getElementById('adjustmentPreview').classList.remove('show');
                return;
            }
            
            currentStockLevel = parseInt(selectedOption.getAttribute('data-stock')) || 0;
            
            document.getElementById('currentStock').textContent = currentStockLevel + ' units';
            document.getElementById('stockInfo').classList.add('show');
            
            updatePreview();
        }
        
        function updatePreview() {
            const direction = document.querySelector('input[name="direction"]:checked');
            const quantity = parseInt(document.getElementById('quantity').value) || 0;
            
            if (!direction || quantity === 0 || currentStockLevel === 0) {
                document.getElementById('adjustmentPreview').classList.remove('show');
                return;
            }
            
            const isIncrease = direction.value === 'increase';
            const adjustmentValue = isIncrease ? quantity : -quantity;
            const newStock = currentStockLevel + adjustmentValue;
            
            document.getElementById('previewCurrent').textContent = currentStockLevel + ' units';
            document.getElementById('previewAdjustment').textContent = (isIncrease ? '+' : '') + adjustmentValue + ' units';
            document.getElementById('previewAdjustment').className = 'preview-value ' + (isIncrease ? 'increase' : 'decrease');
            document.getElementById('previewNew').textContent = newStock + ' units';
            document.getElementById('previewNew').className = 'preview-value ' + (newStock >= currentStockLevel ? 'increase' : 'decrease');
            
            document.getElementById('adjustmentPreview').classList.add('show');
            
            // Validation
            const warningAlert = document.getElementById('warningAlert');
            const warningMessage = document.getElementById('warningMessage');
            const submitBtn = document.getElementById('submitBtn');
            
            if (newStock < 0) {
                warningMessage.textContent = `Cannot reduce stock below zero! Current stock is ${currentStockLevel} units, you are trying to reduce by ${quantity} units.`;
                warningAlert.style.display = 'flex';
                submitBtn.disabled = true;
                submitBtn.style.opacity = '0.5';
                submitBtn.style.cursor = 'not-allowed';
            } else {
                warningAlert.style.display = 'none';
                submitBtn.disabled = false;
                submitBtn.style.opacity = '1';
                submitBtn.style.cursor = 'pointer';
            }
        }
        
        document.getElementById('adjustmentForm').addEventListener('submit', function(e) {
            const direction = document.querySelector('input[name="direction"]:checked');
            const quantity = parseInt(document.getElementById('quantity').value);
            const reason = document.getElementById('reason').value.trim();
            
            if (!direction) {
                e.preventDefault();
                alert('Please select adjustment direction (Increase or Decrease)');
                return false;
            }
            
            if (quantity <= 0) {
                e.preventDefault();
                alert('Quantity must be greater than 0');
                return false;
            }
            
            if (reason.length < 10) {
                e.preventDefault();
                alert('Please provide a detailed reason (at least 10 characters)');
                return false;
            }
            
            const isIncrease = direction.value === 'increase';
            const adjustmentValue = isIncrease ? quantity : -quantity;
            const newStock = currentStockLevel + adjustmentValue;
            
            if (newStock < 0) {
                e.preventDefault();
                alert('Cannot reduce stock below zero');
                return false;
            }
            
            // Set the actual quantityChange value
            const hiddenInput = document.createElement('input');
            hiddenInput.type = 'hidden';
            hiddenInput.name = 'quantityChange';
            hiddenInput.value = adjustmentValue;
            this.appendChild(hiddenInput);
            
            return confirm(
                'Submit this adjustment for approval?\n\n' +
                'Current Stock: ' + currentStockLevel + ' units\n' +
                'Adjustment: ' + (isIncrease ? '+' : '') + adjustmentValue + ' units\n' +
                'New Stock: ' + newStock + ' units\n\n' +
                'This adjustment will require administrator approval before being applied.'
            );
        });
    </script>
</body>
</html>
