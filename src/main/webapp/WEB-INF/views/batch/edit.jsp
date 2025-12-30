<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<%
    Map<String, Object> batchDetails = (Map<String, Object>) request.getAttribute("batchDetails");
    List<Item> items = (List<Item>) request.getAttribute("items");
    String error = (String) request.getAttribute("error");
    
    Batch batch = batchDetails != null ? (Batch) batchDetails.get("batch") : null;
    Item currentItem = batchDetails != null ? (Item) batchDetails.get("item") : null;
    Integer currentStock = batchDetails != null ? (Integer) batchDetails.get("currentStock") : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Batch - PharmStock</title>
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

        .content-wrapper {
            padding: 2rem;
            max-width: 900px;
            margin: 0 auto;
        }

        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 0.5rem;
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

        .page-title {
            font-family: 'Literata', serif;
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
        }

        .page-subtitle {
            color: var(--text-muted);
            margin-top: 0.25rem;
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
            border-left: 4px solid var(--error);
            color: var(--error);
        }

        .alert-warning {
            background: rgba(245, 158, 11, 0.1);
            border-left: 4px solid var(--warning);
            color: var(--warning);
        }

        .form-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 2rem;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            margin-bottom: 1.5rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--text);
            font-size: 0.875rem;
        }

        .form-label .required {
            color: var(--error);
            margin-left: 0.25rem;
        }

        .form-input,
        .form-select,
        .form-textarea {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-size: 0.875rem;
            font-family: 'Manrope', sans-serif;
            transition: border-color 0.2s ease;
        }

        .form-input:focus,
        .form-select:focus,
        .form-textarea:focus {
            outline: none;
            border-color: var(--primary);
        }

        .form-input:disabled,
        .form-select:disabled {
            background: var(--background);
            cursor: not-allowed;
        }

        .form-textarea {
            resize: vertical;
            min-height: 100px;
        }

        .form-help {
            font-size: 0.75rem;
            color: var(--text-muted);
            margin-top: 0.25rem;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1.5rem;
        }

        .form-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
            padding-top: 2rem;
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
            cursor: pointer;
            border: none;
            transition: all 0.2s ease;
            font-size: 0.875rem;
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
            background: var(--surface);
            color: var(--text);
            border: 1px solid var(--border);
        }

        .btn-secondary:hover {
            background: var(--background);
        }

        .info-section {
            background: var(--background);
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            padding: 0.5rem 0;
            border-bottom: 1px solid var(--border);
        }

        .info-row:last-child {
            border-bottom: none;
        }

        .info-label {
            font-weight: 600;
            color: var(--text-muted);
        }

        .info-value {
            color: var(--text);
        }

        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }

            .content-wrapper {
                padding: 1rem;
            }

            .form-row {
                grid-template-columns: 1fr;
            }

            .form-actions {
                flex-direction: column-reverse;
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
            
            <div class="content-wrapper">
                <div class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                    <span>/</span>
                    <a href="${pageContext.request.contextPath}/batches">Batches</a>
                    <span>/</span>
                    <span>Edit Batch</span>
                </div>

                <div class="page-header">
                    <h1 class="page-title">Edit Batch</h1>
                    <p class="page-subtitle">Update batch information and tracking details</p>
                </div>

                <% if (error != null) { %>
                    <div class="alert alert-error">
                        <span>✕</span>
                        <span><%= error %></span>
                    </div>
                <% } %>

                <% if (batch == null) { %>
                    <div class="alert alert-error">
                        <span>✕</span>
                        <span>Batch not found or you don't have permission to edit it.</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                        ← Back to Batches
                    </a>
                <% } else { %>
                    <% if (batch.isExpired()) { %>
                        <div class="alert alert-warning">
                            <span>⚠️</span>
                            <span>Warning: This batch has expired. Consider removing it from inventory.</span>
                        </div>
                    <% } %>

                    <div class="form-card">
                        <h3 style="margin-bottom: 1rem; color: var(--primary-dark);">Current Information</h3>
                        <div class="info-section">
                            <div class="info-row">
                                <span class="info-label">Batch ID:</span>
                                <span class="info-value"><%= batch.getBatchID() %></span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Current Item:</span>
                                <span class="info-value"><%= currentItem != null ? currentItem.getItemName() : "N/A" %></span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Current Stock:</span>
                                <span class="info-value"><%= currentStock %> units</span>
                            </div>
                            <div class="info-row">
                                <span class="info-label">Days Until Expiration:</span>
                                <span class="info-value"><%= batch.getDaysUntilExpiration() %> days</span>
                            </div>
                        </div>
                    </div>

                    <form action="${pageContext.request.contextPath}/batches/edit" method="post" onsubmit="return validateForm()">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="batchID" value="<%= batch.getBatchID() %>">
                        
                        <div class="form-card">
                            <h3 style="margin-bottom: 1.5rem; color: var(--primary-dark);">Update Batch Details</h3>
                            
                            <div class="form-group">
                                <label class="form-label">Item</label>
                                <input type="text" 
                                       class="form-input" 
                                       value="<%= currentItem != null ? currentItem.getItemName() : "N/A" %>"
                                       disabled>
                                <div class="form-help">Item cannot be changed after batch creation</div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">
                                    Batch Number <span class="required">*</span>
                                </label>
                                <input type="text" 
                                       name="batchNumber" 
                                       class="form-input" 
                                       value="<%= batch.getBatchNumber() %>"
                                       pattern="[A-Za-z0-9-]{3,100}"
                                       required 
                                       maxlength="100">
                                <div class="form-help">Unique identifier for this batch (3-100 characters)</div>
                            </div>

                            <div class="form-row">
                                <div class="form-group">
                                    <label class="form-label">
                                        Manufacturing Date <span class="required">*</span>
                                    </label>
                                    <input type="date" 
                                           name="manufacturingDate" 
                                           id="manufacturingDate"
                                           class="form-input" 
                                           value="<%= batch.getManufacturingDate() %>"
                                           required>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">
                                        Expiration Date <span class="required">*</span>
                                    </label>
                                    <input type="date" 
                                           name="expirationDate" 
                                           id="expirationDate"
                                           class="form-input" 
                                           value="<%= batch.getExpirationDate() %>"
                                           required>
                                </div>
                            </div>

                            <div class="form-row">
                                <div class="form-group">
                                    <label class="form-label">
                                        Quantity <span class="required">*</span>
                                    </label>
                                    <input type="number" 
                                           name="quantity" 
                                           class="form-input" 
                                           value="<%= batch.getQuantity() %>"
                                           min="1" 
                                           required>
                                    <div class="form-help">Initial batch quantity</div>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">
                                        Purchase Price <span class="required">*</span>
                                    </label>
                                    <input type="number" 
                                           name="purchasePrice" 
                                           class="form-input" 
                                           value="<%= batch.getPurchasePrice() %>"
                                           min="0.01" 
                                           step="0.01" 
                                           required>
                                    <div class="form-help">Cost per unit</div>
                                </div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">Storage Conditions</label>
                                <textarea name="storageConditions" 
                                          class="form-textarea" 
                                          maxlength="500"><%= batch.getStorageConditions() != null ? batch.getStorageConditions() : "" %></textarea>
                                <div class="form-help">Storage requirements (max 500 characters)</div>
                            </div>
                        </div>

                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/batches" class="btn btn-secondary">
                                Cancel
                            </a>
                            <button type="submit" class="btn btn-primary">
                                💾 Update Batch
                            </button>
                        </div>
                    </form>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        function validateForm() {
            const mfgDate = new Date(document.getElementById('manufacturingDate').value);
            const expDate = new Date(document.getElementById('expirationDate').value);

            if (mfgDate >= expDate) {
                alert('Manufacturing date must be before expiration date.');
                return false;
            }

            return true;
        }
    </script>
</body>
</html>
