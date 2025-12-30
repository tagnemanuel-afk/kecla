<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*" %>
<%
    List<Item> items = (List<Item>) request.getAttribute("items");
    String error = (String) request.getAttribute("error");
    
    // Preserve form data on error
    Integer itemID = (Integer) request.getAttribute("itemID");
    String batchNumber = (String) request.getAttribute("batchNumber");
    java.sql.Date manufacturingDate = (java.sql.Date) request.getAttribute("manufacturingDate");
    java.sql.Date expirationDate = (java.sql.Date) request.getAttribute("expirationDate");
    Integer initialQuantity = (Integer) request.getAttribute("initialQuantity");
    Double purchasePrice = (Double) request.getAttribute("purchasePrice");
    String storageConditions = (String) request.getAttribute("storageConditions");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add New Batch - PharmStock</title>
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

        .form-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 2rem;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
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

        .info-box {
            background: rgba(59, 130, 246, 0.1);
            border-left: 4px solid var(--info);
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            font-size: 0.875rem;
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
                    <span>Add New Batch</span>
                </div>

                <div class="page-header">
                    <h1 class="page-title">Add New Batch</h1>
                    <p class="page-subtitle">Register a new product batch with expiration tracking</p>
                </div>

                <% if (error != null) { %>
                    <div class="alert alert-error">
                        <span>✕</span>
                        <span><%= error %></span>
                    </div>
                <% } %>

                <div class="info-box">
                    <strong>📋 Batch Information Guidelines:</strong><br>
                    • Batch number must be 3-100 alphanumeric characters and dashes<br>
                    • Manufacturing date must be before expiration date<br>
                    • System will track expiration and generate alerts automatically<br>
                    • Initial quantity will be added to inventory after batch creation
                </div>

                <form action="${pageContext.request.contextPath}/batches/add" method="post" onsubmit="return validateForm()">
                    <input type="hidden" name="action" value="create">
                    
                    <div class="form-card">
                        <h3 style="margin-bottom: 1.5rem; color: var(--primary-dark);">Batch Details</h3>
                        
                        <div class="form-group">
                            <label class="form-label">
                                Item <span class="required">*</span>
                            </label>
                            <select name="itemID" class="form-select" required>
                                <option value="">-- Select Item --</option>
                                <% if (items != null) {
                                    for (Item item : items) { %>
                                        <option value="<%= item.getItemID() %>" 
                                                <%= itemID != null && itemID == item.getItemID() ? "selected" : "" %>>
                                            <%= item.getItemName() %> (<%= item.getUnit() %>)
                                        </option>
                                    <% }
                                } %>
                            </select>
                            <div class="form-help">Select the item this batch belongs to</div>
                        </div>

                        <div class="form-group">
                            <label class="form-label">
                                Batch Number <span class="required">*</span>
                            </label>
                            <input type="text" 
                                   name="batchNumber" 
                                   class="form-input" 
                                   value="<%= batchNumber != null ? batchNumber : "" %>"
                                   pattern="[A-Za-z0-9-]{3,100}"
                                   required 
                                   maxlength="100"
                                   placeholder="e.g., BATCH-2024-001">
                            <div class="form-help">Unique identifier for this batch (3-100 characters, alphanumeric and dashes)</div>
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
                                       value="<%= manufacturingDate != null ? manufacturingDate.toString() : "" %>"
                                       required>
                                <div class="form-help">Date when batch was manufactured</div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">
                                    Expiration Date <span class="required">*</span>
                                </label>
                                <input type="date" 
                                       name="expirationDate" 
                                       id="expirationDate"
                                       class="form-input" 
                                       value="<%= expirationDate != null ? expirationDate.toString() : "" %>"
                                       required>
                                <div class="form-help">Date when batch will expire</div>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label class="form-label">
                                    Initial Quantity <span class="required">*</span>
                                </label>
                                <input type="number" 
                                       name="initialQuantity" 
                                       class="form-input" 
                                       value="<%= initialQuantity != null ? initialQuantity : "" %>"
                                       min="1" 
                                       required 
                                       placeholder="0">
                                <div class="form-help">Starting quantity for this batch</div>
                            </div>

                            <div class="form-group">
                                <label class="form-label">
                                    Purchase Price <span class="required">*</span>
                                </label>
                                <input type="number" 
                                       name="purchasePrice" 
                                       class="form-input" 
                                       value="<%= purchasePrice != null ? purchasePrice : "" %>"
                                       min="0.01" 
                                       step="0.01" 
                                       required 
                                       placeholder="0.00">
                                <div class="form-help">Cost per unit in this batch</div>
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="form-label">Storage Conditions</label>
                            <textarea name="storageConditions" 
                                      class="form-textarea" 
                                      maxlength="500" 
                                      placeholder="e.g., Store in cool, dry place. Temperature: 15-25°C. Protect from light."><%= storageConditions != null ? storageConditions : "" %></textarea>
                            <div class="form-help">Optional storage requirements for this batch (max 500 characters)</div>
                        </div>
                    </div>

                    <div class="form-actions">
                        <a href="${pageContext.request.contextPath}/batches" class="btn btn-secondary">
                            Cancel
                        </a>
                        <button type="submit" class="btn btn-primary">
                            💾 Create Batch
                        </button>
                    </div>
                </form>
            </div>
        </main>
    </div>

    <script>
        function validateForm() {
            const mfgDate = new Date(document.getElementById('manufacturingDate').value);
            const expDate = new Date(document.getElementById('expirationDate').value);
            const today = new Date();
            today.setHours(0, 0, 0, 0);

            if (mfgDate >= expDate) {
                alert('Manufacturing date must be before expiration date.');
                return false;
            }

            if (expDate < today) {
                alert('Expiration date cannot be in the past.');
                return false;
            }

            return true;
        }

        // Set max date for manufacturing to today
        document.getElementById('manufacturingDate').max = new Date().toISOString().split('T')[0];
        
        // Set min date for expiration to tomorrow
        const tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate() + 1);
        document.getElementById('expirationDate').min = tomorrow.toISOString().split('T')[0];
    </script>
</body>
</html>
