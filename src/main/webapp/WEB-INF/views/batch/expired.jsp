<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> expiredData = (Map<String, Object>) request.getAttribute("expiredData");
    List<Map<String, Object>> batches = expiredData != null ? 
        (List<Map<String, Object>>) expiredData.get("batches") : new ArrayList<>();
    int totalBatches = expiredData != null ? (Integer) expiredData.get("totalBatches") : 0;
    int totalExpiredStock = expiredData != null ? (Integer) expiredData.get("totalExpiredStock") : 0;
    double totalExpiredValue = expiredData != null ? (Double) expiredData.get("totalExpiredValue") : 0.0;
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Expired Batches - PharmStock</title>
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
        }

        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            border-left: 4px solid var(--error);
            color: var(--error);
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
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

        .stat-icon {
            font-size: 2rem;
            margin-bottom: 0.5rem;
        }

        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--error);
        }

        .stat-label {
            color: var(--text-muted);
            font-size: 0.875rem;
            margin-top: 0.25rem;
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

        .empty-state {
            text-align: center;
            padding: 3rem;
            color: var(--text-muted);
        }

        .empty-state-icon {
            font-size: 3rem;
            margin-bottom: 1rem;
        }

        .expired-row {
            background: rgba(220, 38, 38, 0.02);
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

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .table-container {
                overflow-x: auto;
            }

            table {
                min-width: 900px;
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
                    <span>Expired Batches</span>
                </div>

                <div class="page-header">
                    <div>
                        <h1 class="page-title">Expired Batches</h1>
                        <p class="page-subtitle">Manage expired inventory requiring disposal</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                        ← Back to Batches
                    </a>
                </div>

                <% if (totalBatches > 0) { %>
                    <div class="alert alert-error">
                        <span>⚠️</span>
                        <span><strong>Action Required:</strong> You have <%= totalBatches %> expired batch(es) with <%= totalExpiredStock %> units requiring immediate disposal. Total value at risk: $<%= String.format("%.2f", totalExpiredValue) %></span>
                    </div>
                <% } %>

                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon">📦</div>
                        <div class="stat-value"><%= totalBatches %></div>
                        <div class="stat-label">Expired Batches</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon">📊</div>
                        <div class="stat-value"><%= totalExpiredStock %></div>
                        <div class="stat-label">Total Expired Units</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon">💰</div>
                        <div class="stat-value">$<%= String.format("%.2f", totalExpiredValue) %></div>
                        <div class="stat-label">Value at Risk</div>
                    </div>
                </div>

                <% if (batches.isEmpty()) { %>
                    <div class="table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">✅</div>
                            <h3>No Expired Batches</h3>
                            <p>Great! You have no expired batches in the system.</p>
                        </div>
                    </div>
                <% } else { %>
                    <div class="table-container">
                        <table>
                            <thead>
                                <tr>
                                    <th>Batch Number</th>
                                    <th>Item</th>
                                    <th>Expiration Date</th>
                                    <th>Days Overdue</th>
                                    <th>Current Stock</th>
                                    <th>Batch Value</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> batchInfo : batches) {
                                    Batch batch = (Batch) batchInfo.get("batch");
                                    Item item = (Item) batchInfo.get("item");
                                    int currentStock = (Integer) batchInfo.get("currentStock");
                                    double batchValue = (Double) batchInfo.get("batchValue");
                                    int daysOverdue = (Integer) batchInfo.get("daysOverdue");
                                %>
                                <tr class="expired-row">
                                    <td><strong><%= batch.getBatchNumber() %></strong></td>
                                    <td><%= item.getItemName() %></td>
                                    <td><%= dateFormat.format(batch.getExpirationDate()) %></td>
                                    <td>
                                        <strong style="color: var(--error);">
                                            <%= daysOverdue %> days
                                        </strong>
                                    </td>
                                    <td><%= currentStock %> units</td>
                                    <td>$<%= String.format("%.2f", batchValue) %></td>
                                    <td>
                                        <span class="badge badge-expired">EXPIRED</span>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="View Details">👁️</a>
                                            <button onclick="deleteBatch(<%= batch.getBatchID() %>, '<%= batch.getBatchNumber() %>')" 
                                                    class="btn-icon" title="Delete">🗑️</button>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>

                    <div style="margin-top: 1.5rem; padding: 1rem; background: var(--surface); border-radius: 8px; border-left: 4px solid var(--error);">
                        <h4 style="margin-bottom: 0.5rem; color: var(--error);">⚠️ Disposal Instructions</h4>
                        <ul style="color: var(--text-muted); margin-left: 1.5rem; line-height: 1.8;">
                            <li>Remove expired batches from inventory immediately to prevent accidental use</li>
                            <li>Document all expired items for accounting and compliance purposes</li>
                            <li>Follow proper pharmaceutical waste disposal regulations</li>
                            <li>Update inventory records after disposal is completed</li>
                            <li>Review ordering patterns to minimize future expiration losses</li>
                        </ul>
                    </div>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        function deleteBatch(batchID, batchNumber) {
            if (confirm('⚠️ Delete Expired Batch\n\nAre you sure you want to delete batch "' + batchNumber + '"?\n\nThis action can only be performed if all stock has been removed from inventory.\n\nNote: Ensure proper disposal documentation is completed before deleting the batch record.')) {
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
