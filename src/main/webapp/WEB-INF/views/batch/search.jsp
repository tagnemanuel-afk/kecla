<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> searchResults = (Map<String, Object>) request.getAttribute("searchResults");
    List<Map<String, Object>> batches = searchResults != null ? 
        (List<Map<String, Object>>) searchResults.get("batches") : new ArrayList<>();
    int totalResults = searchResults != null ? (Integer) searchResults.get("totalResults") : 0;
    String searchTerm = (String) request.getAttribute("searchTerm");
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Batches - PharmStock</title>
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

        .search-box {
            position: relative;
            margin-bottom: 1.5rem;
        }

        .search-box input {
            width: 100%;
            padding: 1rem 1rem 1rem 3rem;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-size: 1rem;
            background: var(--surface);
        }

        .search-box input:focus {
            outline: none;
            border-color: var(--primary);
        }

        .search-icon {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
            font-size: 1.25rem;
        }

        .result-header {
            background: var(--surface);
            padding: 1rem 1.5rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            border: 1px solid var(--border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .result-count {
            font-weight: 600;
            color: var(--text);
        }

        .search-term {
            color: var(--primary);
            font-weight: 700;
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

            .result-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 0.5rem;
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
                    <a href="${pageContext.request.contextPath}/batches">Batches</a>
                    <span>/</span>
                    <span>Search Results</span>
                </div>

                <div class="page-header">
                    <div>
                        <h1 class="page-title">Search Batches</h1>
                        <p class="page-subtitle">Search results for batch numbers</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="btn btn-primary">
                        ← Back to Batches
                    </a>
                </div>

                <div class="search-box">
                    <span class="search-icon">🔍</span>
                    <input type="text" 
                           id="searchInput" 
                           placeholder="Search by batch number..." 
                           value="<%= searchTerm != null ? searchTerm : "" %>"
                           onkeyup="handleSearch(event)">
                </div>

                <div class="result-header">
                    <div class="result-count">
                        Found <strong><%= totalResults %></strong> result(s) for 
                        <span class="search-term">"<%= searchTerm %>"</span>
                    </div>
                    <% if (totalResults > 0) { %>
                        <a href="${pageContext.request.contextPath}/batches" style="color: var(--primary); text-decoration: none; font-size: 0.875rem;">
                            Clear Search
                        </a>
                    <% } %>
                </div>

                <% if (batches.isEmpty()) { %>
                    <div class="table-container">
                        <div class="empty-state">
                            <div class="empty-state-icon">🔍</div>
                            <h3>No Results Found</h3>
                            <p>No batches match your search term "<%= searchTerm %>"</p>
                            <p style="margin-top: 1rem;">Try searching with a different batch number.</p>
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
                            <tbody>
                                <% for (Map<String, Object> batchInfo : batches) {
                                    Batch batch = (Batch) batchInfo.get("batch");
                                    Item item = (Item) batchInfo.get("item");
                                    int currentStock = (Integer) batchInfo.get("currentStock");
                                    boolean isExpired = (Boolean) batchInfo.get("isExpired");
                                    int daysUntilExpiration = (Integer) batchInfo.get("daysUntilExpiration");
                                    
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
                                <tr>
                                    <td><strong><%= batch.getBatchNumber() %></strong></td>
                                    <td><%= item.getItemName() %></td>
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
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        function handleSearch(event) {
            if (event.key === 'Enter') {
                const searchTerm = document.getElementById('searchInput').value.trim();
                if (searchTerm.length > 0) {
                    window.location.href = '${pageContext.request.contextPath}/batches/search?q=' + encodeURIComponent(searchTerm);
                }
            }
        }

        // Focus on search input on page load
        document.getElementById('searchInput').focus();
    </script>
</body>
</html>
