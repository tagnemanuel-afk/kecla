<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>New Stock Movement - Pharmacy Management System</title>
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
            --error: #DC2626;
            --warning: #F59E0B;
            --info: #3B82F6;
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
        
        .info-box {
            background: rgba(44, 95, 93, 0.05);
            border-left: 4px solid var(--primary);
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
        }
        
        .info-box strong {
            display: block;
            margin-bottom: 0.5rem;
            color: var(--primary-dark);
        }
        
        .movement-visual {
            background: var(--background);
            border: 2px dashed var(--border);
            border-radius: 12px;
            padding: 1.5rem;
            margin: 1.5rem 0;
            display: flex;
            align-items: center;
            justify-content: space-around;
            gap: 1rem;
        }
        
        .location-box {
            flex: 1;
            background: var(--surface);
            border: 2px solid var(--primary);
            border-radius: 8px;
            padding: 1rem;
            text-align: center;
        }
        
        .location-label {
            font-size: 0.75rem;
            color: var(--text-muted);
            text-transform: uppercase;
            margin-bottom: 0.5rem;
        }
        
        .location-name {
            font-size: 1rem;
            font-weight: 600;
            color: var(--primary-dark);
        }
        
        .arrow-box {
            font-size: 2rem;
            color: var(--info);
            font-weight: bold;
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
            
            .movement-visual {
                flex-direction: column;
            }
            
            .arrow-box {
                transform: rotate(90deg);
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
                    <a href="${pageContext.request.contextPath}/stock/movements">Movements</a> / 
                    <span>New Movement</span>
                </div>
                
                <div class="page-header">
                    <h1>🔄 Move Stock</h1>
                    <p>Transfer stock between storage locations</p>
                </div>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-error">
                        ❌ <%= request.getAttribute("error") %>
                    </div>
                <% } %>
                
                <div class="info-box">
                    <strong>📋 Stock Movement Guidelines:</strong>
                    <ul style="margin-left: 1.5rem; margin-top: 0.5rem;">
                        <li>Verify stock availability at source location</li>
                        <li>Source and destination locations must be different</li>
                        <li>Movement is reversible if cancelled</li>
                        <li>Provide a clear reason for the transfer</li>
                    </ul>
                </div>
                
                <div class="form-card">
                    <form method="post" action="${pageContext.request.contextPath}/stock/movements/add" id="movementForm">
                        <input type="hidden" name="action" value="createMovement">
                        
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
                                <small>Select the item to move</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="batchID">Batch Number <span class="required">*</span></label>
                                <select id="batchID" name="batchID" required onchange="updateStockInfo()">
                                    <option value="">Select Item First</option>
                                </select>
                                <small>Select the batch to move</small>
                            </div>
                        </div>
                        
                        <!-- Movement Visual -->
                        <div class="movement-visual">
                            <div class="location-box">
                                <div class="location-label">From Location</div>
                                <div class="location-name" id="fromLocationDisplay">Not Selected</div>
                            </div>
                            
                            <div class="arrow-box">→</div>
                            
                            <div class="location-box">
                                <div class="location-label">To Location</div>
                                <div class="location-name" id="toLocationDisplay">Not Selected</div>
                            </div>
                        </div>
                        
                        <div class="form-grid">
                            <div class="form-group">
                                <label for="fromLocationID">From Location <span class="required">*</span></label>
                                <select id="fromLocationID" name="fromLocationID" required onchange="updateLocationsDisplay(); updateStockInfo();">
                                    <option value="">Select Source Location</option>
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
                                <small>Where to move stock from</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="toLocationID">To Location <span class="required">*</span></label>
                                <select id="toLocationID" name="toLocationID" required onchange="updateLocationsDisplay(); validateLocations();">
                                    <option value="">Select Destination Location</option>
                                    <%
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
                                <small>Where to move stock to</small>
                            </div>
                            
                            <div class="form-group">
                                <label for="quantity">Quantity <span class="required">*</span></label>
                                <input type="number" id="quantity" name="quantity" min="1" required 
                                       placeholder="Enter quantity" onchange="checkAvailability()">
                                <small>Number of units to move</small>
                                
                                <div id="stockInfo" class="stock-info">
                                    <div class="stock-info-item">
                                        <span>Available at Source:</span>
                                        <strong id="availableStock">-</strong>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="form-group">
                                <label for="reason">Reason <span class="required">*</span></label>
                                <select id="reason" name="reason" required>
                                    <option value="">Select Reason</option>
                                    <option value="Restocking">Restocking</option>
                                    <option value="Reorganization">Reorganization</option>
                                    <option value="Branch Transfer">Branch Transfer</option>
                                    <option value="Emergency">Emergency</option>
                                    <option value="Other">Other</option>
                                </select>
                                <small>Why is this stock being moved?</small>
                            </div>
                        </div>
                        
                        <div id="warningAlert" class="alert alert-warning" style="display: none;">
                            ⚠️ <span id="warningMessage"></span>
                        </div>
                        
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/stock/movements" class="btn btn-secondary">
                                ← Cancel
                            </a>
                            <button type="submit" class="btn btn-primary" id="submitBtn">
                                ✅ Move Stock
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        let availableQuantity = 0;
        
        function loadBatchesAndStock() {
            const itemID = document.getElementById('itemID').value;
            const batchSelect = document.getElementById('batchID');
            
            if (!itemID) {
                batchSelect.innerHTML = '<option value="">Select Item First</option>';
                document.getElementById('stockInfo').classList.remove('show');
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
        
        function updateLocationsDisplay() {
            const fromSelect = document.getElementById('fromLocationID');
            const toSelect = document.getElementById('toLocationID');
            
            const fromText = fromSelect.options[fromSelect.selectedIndex]?.text || 'Not Selected';
            const toText = toSelect.options[toSelect.selectedIndex]?.text || 'Not Selected';
            
            document.getElementById('fromLocationDisplay').textContent = fromText.split(' (')[0];
            document.getElementById('toLocationDisplay').textContent = toText.split(' (')[0];
        }
        
        function validateLocations() {
            const fromLocationID = document.getElementById('fromLocationID').value;
            const toLocationID = document.getElementById('toLocationID').value;
            const warningAlert = document.getElementById('warningAlert');
            const warningMessage = document.getElementById('warningMessage');
            
            if (fromLocationID && toLocationID && fromLocationID === toLocationID) {
                warningMessage.textContent = 'Source and destination locations cannot be the same!';
                warningAlert.style.display = 'flex';
                document.getElementById('submitBtn').disabled = true;
                return false;
            } else {
                warningAlert.style.display = 'none';
                document.getElementById('submitBtn').disabled = false;
                return true;
            }
        }
        
        function updateStockInfo() {
            const batchSelect = document.getElementById('batchID');
            const selectedOption = batchSelect.options[batchSelect.selectedIndex];
            const fromLocationID = document.getElementById('fromLocationID').value;
            
            if (!batchSelect.value || !fromLocationID) {
                document.getElementById('stockInfo').classList.remove('show');
                return;
            }
            
            availableQuantity = parseInt(selectedOption.getAttribute('data-stock')) || 0;
            
            document.getElementById('availableStock').textContent = availableQuantity + ' units';
            document.getElementById('stockInfo').classList.add('show');
            
            checkAvailability();
        }
        
        function checkAvailability() {
            const quantity = parseInt(document.getElementById('quantity').value) || 0;
            const warningAlert = document.getElementById('warningAlert');
            const warningMessage = document.getElementById('warningMessage');
            const submitBtn = document.getElementById('submitBtn');
            
            if (!validateLocations()) return;
            
            if (quantity > availableQuantity && availableQuantity > 0) {
                warningMessage.textContent = `Insufficient stock! You are trying to move ${quantity} units but only ${availableQuantity} units are available at source location.`;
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
        
        document.getElementById('movementForm').addEventListener('submit', function(e) {
            const quantity = parseInt(document.getElementById('quantity').value);
            const fromLocation = document.getElementById('fromLocationID').options[document.getElementById('fromLocationID').selectedIndex].text;
            const toLocation = document.getElementById('toLocationID').options[document.getElementById('toLocationID').selectedIndex].text;
            
            if (!validateLocations()) {
                e.preventDefault();
                alert('Source and destination locations must be different');
                return false;
            }
            
            if (quantity <= 0) {
                e.preventDefault();
                alert('Quantity must be greater than 0');
                return false;
            }
            
            if (quantity > availableQuantity) {
                e.preventDefault();
                alert('Cannot move more than available stock (' + availableQuantity + ' units)');
                return false;
            }
            
            return confirm('Confirm stock movement?\n\nQuantity: ' + quantity + ' units\nFrom: ' + fromLocation.split(' (')[0] + '\nTo: ' + toLocation.split(' (')[0]);
        });
    </script>
</body>
</html>
