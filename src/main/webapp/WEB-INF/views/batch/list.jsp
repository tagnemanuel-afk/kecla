<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> batchesData = (Map<String, Object>) request.getAttribute("batchesData");
    List<Map<String, Object>> batches = batchesData != null ? 
        (List<Map<String, Object>>) batchesData.get("batches") : new ArrayList<>();
    
    int currentPage = batchesData != null ? (Integer) batchesData.get("currentPage") : 1;
    int totalPages = batchesData != null ? (Integer) batchesData.get("totalPages") : 1;
    int totalBatches = batchesData != null ? (Integer) batchesData.get("totalBatches") : 0;
    
    String successMsg = request.getParameter("success");
    String errorMsg = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Batch Management - PharmStock</title>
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
            --warning: #F59E0B;
            --error: #DC2626;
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

        .topbar {
            background: var(--surface);
            border-bottom: 1px solid var(--border);
            padding: 1rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .content-wrapper {
            padding: 2rem;
            max-width: 1400px;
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
            display: flex;
            justify-content: space-between;
            align-items: center;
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

        .alert {
            padding: 1rem 1.5rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            animation: slideDown 0.3s ease;
        }

        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            border-left: 4px solid var(--success);
            color: var(--success);
        }

        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            border-left: 4px solid var(--error);
            color: var(--error);
        }

        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        .stat-label {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-bottom: 0.5rem;
        }

        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
        }

        .search-filter-bar {
            background: var(--surface);
            padding: 1.5rem;
            border-radius: 12px;
            margin-bottom: 1.5rem;
            border: 1px solid var(--border);
            display: flex;
            gap: 1rem;
            align-items: center;
            flex-wrap: wrap;
        }

        .search-box {
            flex: 1;
            min-width: 250px;
            position: relative;
        }

        .search-box input {
            width: 100%;
            padding: 0.75rem 1rem 0.75rem 2.5rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-size: 0.875rem;
            transition: border-color 0.2s ease;
        }

        .search-box input:focus {
            outline: none;
            border-color: var(--primary);
        }

        .search-icon {
            position: absolute;
            left: 0.875rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
        }

        .table-container {
            background: var(--surface);
            border-radius: 12px;
            overflow: hidden;
            border: 1px solid var(--border);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th {
            background: var(--background);
            padding: 1rem;
            text-align: left;
            font-weight: 600;
            color: var(--text);
            font-size: 0.875rem;
            border-bottom: 1px solid var(--border);
        }

        td {
            padding: 1rem;
            border-bottom: 1px solid var(--border);
            font-size: 0.875rem;
        }

        tr:last-child td {
            border-bottom: none;
        }

        tr:hover {
            background: var(--background);
        }

        .badge {
            padding: 0.375rem 0.75rem;
            border-radius: 6px;
            font-size: 0.75rem;
            font-weight: 600;
            display: inline-block;
        }

        .badge-expired {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .badge-critical {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }

        .badge-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }

        .badge-attention {
            background: rgba(234, 179, 8, 0.1);
            color: #EAB308;
        }

        .badge-good {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }

        .action-buttons {
            display: flex;
            gap: 0.5rem;
        }

        .btn-icon {
            padding: 0.5rem;
            border-radius: 6px;
            border: none;
            cursor: pointer;
            transition: all 0.2s ease;
            background: transparent;
            color: var(--text-muted);
        }

        .btn-icon:hover {
            background: var(--background);
            color: var(--primary);
        }

        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 0.5rem;
            margin-top: 1.5rem;
            padding: 1rem;
        }

        .pagination button {
            padding: 0.5rem 1rem;
            border: 1px solid var(--border);
            background: var(--surface);
            border-radius: 6px;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .pagination button:hover:not(:disabled) {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
        }

        .pagination button:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .pagination .active {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
        }

        .empty-state {
            text-align: center;
            padding: 3rem;
            color: var(--text-muted);
        }

        .empty-state-icon {
            font-size: 3rem;
            margin-bottom: 1rem;
        }

        @media (max-width: 768px) {
            .main-content {
                margin-left: 0;
            }

            .content-wrapper {
                padding: 1rem;
            }

            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }

            .search-filter-bar {
                flex-direction: column;
                align-items: stretch;
            }

            .table-container {
                overflow-x: auto;
            }

            table {
                min-width: 800px;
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
                    <span>Batch Management</span>
                </div>

                <% if ("created".equals(successMsg)) { %>
                    <div class="alert alert-success">
                        <span>✓</span>
                        <span>Batch created successfully! Batch Number: <%= request.getParameter("batchNumber") %></span>
                    </div>
                <% } else if ("updated".equals(successMsg)) { %>
                    <div class="alert alert-success">
                        <span>✓</span>
                        <span>Batch updated successfully!</span>
                    </div>
                <% } else if ("deleted".equals(successMsg)) { %>
                    <div class="alert alert-success">
                        <span>✓</span>
                        <span>Batch deleted successfully!</span>
                    </div>
                <% } %>

                <% if (errorMsg != null) { %>
                    <div class="alert alert-error">
                        <span>✕</span>
                        <span><%= errorMsg %></span>
                    </div>
                <% } %>

                <div class="page-header">
                    <div>
                        <h1 class="page-title">Batch Management</h1>
                        <p class="page-subtitle">Manage product batches and expiration tracking</p>
                    </div>
                    <div style="display: flex; gap: 1rem;">
                        <a href="${pageContext.request.contextPath}/batches/expiring" class="btn btn-secondary">
                            ⚠️ Expiring Soon
                        </a>
                        <a href="${pageContext.request.contextPath}/batches/analytics" class="btn btn-secondary">
                            📊 Analytics
                        </a>
                        <a href="${pageContext.request.contextPath}/batches/add" class="btn btn-primary">
                            + Add New Batch
                        </a>
                    </div>
                </div>

                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-label">Total Batches</div>
                        <div class="stat-value"><%= totalBatches %></div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-label">Current Page</div>
                        <div class="stat-value"><%= currentPage %> / <%= totalPages %></div>
                    </div>
                </div>

                <div class="search-filter-bar">
                    <div class="search-box">
                        <span class="search-icon">🔍</span>
                        <input type="text" 
                               id="searchInput" 
                               placeholder="Search by batch number..." 
                               onkeyup="searchBatches()">
                    </div>
                    <a href="${pageContext.request.contextPath}/batches/expired" class="btn btn-secondary">
                        🗑️ View Expired
                    </a>
                </div>

                <% if (batches.isEmpty()) { %>
                    <div class="table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">📦</div>
                            <h3>No Batches Found</h3>
                            <p>Start by adding your first batch to the system.</p>
                            <a href="${pageContext.request.contextPath}/batches/add" class="btn btn-primary" style="margin-top: 1rem;">
                                + Add First Batch
                            </a>
                        </div>
                    </div>
                <% } else { %>
                    <div class="table-container">
                        <table>
                            <thead>
                                <tr>
                                    <th>Batch Number</th>
                                    <th>Item</th>
                                    <th>Manufacturing Date</th>
                                    <th>Expiration Date</th>
                                    <th>Current Stock</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody id="batchTableBody">
                                <% 
                                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                                for (Map<String, Object> batchInfo : batches) {
                                    Batch batch = (Batch) batchInfo.get("batch");
                                    int currentStock = (Integer) batchInfo.get("currentStock");
                                    boolean isExpired = (Boolean) batchInfo.get("isExpired");
                                    int daysUntilExpiration = (Integer) batchInfo.get("daysUntilExpiration");
                                    String expirationStatus = (String) batchInfo.get("expirationStatus");
                                    
                                    String statusBadge = "";
                                    if (isExpired) {
                                        statusBadge = "<span class='badge badge-expired'>EXPIRED</span>";
                                    } else if (daysUntilExpiration <= 7) {
                                        statusBadge = "<span class='badge badge-critical'>CRITICAL (" + daysUntilExpiration + "d)</span>";
                                    } else if (daysUntilExpiration <= 30) {
                                        statusBadge = "<span class='badge badge-warning'>WARNING (" + daysUntilExpiration + "d)</span>";
                                    } else if (daysUntilExpiration <= 90) {
                                        statusBadge = "<span class='badge badge-attention'>ATTENTION (" + daysUntilExpiration + "d)</span>";
                                    } else {
                                        statusBadge = "<span class='badge badge-good'>GOOD (" + daysUntilExpiration + "d)</span>";
                                    }
                                %>
                                <tr data-batch-number="<%= batch.getBatchNumber() %>">
                                    <td><strong><%= batch.getBatchNumber() %></strong></td>
                                    <td><%= batch.getItemID() %></td>
                                    <td><%= dateFormat.format(batch.getManufacturingDate()) %></td>
                                    <td><%= dateFormat.format(batch.getExpirationDate()) %></td>
                                    <td><%= currentStock %> units</td>
                                    <td><%= statusBadge %></td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="View Details">👁️</a>
                                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="Edit">✏️</a>
                                            <button onclick="deleteBatch(<%= batch.getBatchID() %>, '<%= batch.getBatchNumber() %>')" 
                                                    class="btn-icon" title="Delete">🗑️</button>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>

                    <% if (totalPages > 1) { %>
                        <div class="pagination">
                            <button onclick="goToPage(<%= currentPage - 1 %>)" 
                                    <%= currentPage <= 1 ? "disabled" : "" %>>
                                « Previous
                            </button>
                            
                            <% for (int i = 1; i <= totalPages; i++) { %>
                                <button onclick="goToPage(<%= i %>)" 
                                        class="<%= i == currentPage ? "active" : "" %>">
                                    <%= i %>
                                </button>
                            <% } %>
                            
                            <button onclick="goToPage(<%= currentPage + 1 %>)" 
                                    <%= currentPage >= totalPages ? "disabled" : "" %>>
                                Next »
                            </button>
                        </div>
                    <% } %>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        function searchBatches() {
            const searchTerm = document.getElementById('searchInput').value.trim();
            if (searchTerm.length >= 2) {
                window.location.href = '${pageContext.request.contextPath}/batches/search?q=' + encodeURIComponent(searchTerm);
            } else if (searchTerm.length === 0) {
                // Filter table locally
                const filter = searchTerm.toLowerCase();
                const rows = document.querySelectorAll('#batchTableBody tr');
                rows.forEach(row => {
                    const batchNumber = row.getAttribute('data-batch-number').toLowerCase();
                    if (batchNumber.includes(filter)) {
                        row.style.display = '';
                    } else {
                        row.style.display = 'none';
                    }
                });
            }
        }

        function goToPage(page) {
            window.location.href = '${pageContext.request.contextPath}/batches?page=' + page;
        }

        function deleteBatch(batchID, batchNumber) {
            if (confirm('Are you sure you want to delete batch "' + batchNumber + '"?\n\nThis action cannot be undone and will only succeed if there is no stock associated with this batch.')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/batches';
                
                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'delete';
                
                const idInput = document.createElement('input');
                idInput.type = 'hidden';
                idInput.name = 'id';
                idInput.value = batchID;
                
                form.appendChild(actionInput);
                form.appendChild(idInput);
                document.body.appendChild(form);
                form.submit();
            }
        }
    </script>
</body>
</html>
