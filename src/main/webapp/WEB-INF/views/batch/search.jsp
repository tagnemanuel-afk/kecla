<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.*, java.util.*, java.text.*" %>
<%
    Map<String, Object> searchResults = (Map<String, Object>) request.getAttribute("searchResults");
    List<Map<String, Object>> batches = searchResults != null ? 
        (List<Map<String, Object>>) searchResults.get("batches") : new ArrayList<>();
    int totalResults = searchResults != null ? (Integer) searchResults.get("totalResults") : 0;
    String searchTerm = (String) request.getAttribute("searchTerm");
    String emptyMessage = (String) request.getAttribute("emptyMessage");
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Batches - Stock Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        /* Page specific styles */
        .content-container {
            max-width: 1400px;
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
        
        .search-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .search-box {
            position: relative;
            margin-bottom: 16px;
        }
        
        .search-input {
            width: 100%;
            padding: 14px 52px 14px 48px;
            font-size: 16px;
            font-family: 'DM Sans', sans-serif;
            border: 2px solid var(--border);
            border-radius: 12px;
            background: var(--surface);
            color: var(--text);
            transition: all 0.3s ease;
            outline: none;
        }
        
        .search-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.1);
        }
        
        .search-icon {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
        }
        
        .search-hint {
            font-size: 13px;
            color: var(--text-muted);
            margin-top: 8px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .results-summary {
            background: rgba(44, 95, 93, 0.03);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .results-count {
            font-size: 15px;
            color: var(--text);
        }
        
        .search-term {
            color: var(--primary);
            font-weight: 600;
        }
        
        .results-grid {
            display: grid;
            gap: 16px;
        }
        
        .results-table {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .table-header {
            display: grid;
            grid-template-columns: 2fr 2fr 1fr 1fr 1fr 1fr 1fr;
            padding: 16px 24px;
            background: rgba(44, 95, 93, 0.03);
            border-bottom: 2px solid var(--border);
            font-weight: 600;
            font-size: 14px;
            color: var(--text);
        }
        
        .table-row {
            display: grid;
            grid-template-columns: 2fr 2fr 1fr 1fr 1fr 1fr 1fr;
            padding: 16px 24px;
            border-bottom: 1px solid var(--border);
            transition: all 0.3s ease;
        }
        
        .table-row:hover {
            background: rgba(44, 95, 93, 0.02);
        }
        
        .table-row:last-child {
            border-bottom: none;
        }
        
        .table-cell {
            display: flex;
            align-items: center;
            font-size: 14px;
            color: var(--text);
        }
        
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }
        
        .status-expired {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .status-critical {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .status-warning {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-attention {
            background: rgba(234, 179, 8, 0.1);
            color: #EAB308;
        }
        
        .status-good {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .action-buttons {
            display: flex;
            gap: 8px;
        }
        
        .btn-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            border-radius: 8px;
            border: 1px solid var(--border);
            background: var(--surface);
            color: var(--text-muted);
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
        }
        
        .btn-icon:hover {
            background: rgba(44, 95, 93, 0.05);
            color: var(--primary);
            border-color: var(--primary);
        }
        
        .empty-state {
            text-align: center;
            padding: 64px 32px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
        }
        
        .empty-state-icon {
            width: 64px;
            height: 64px;
            margin: 0 auto 20px;
            background: rgba(44, 95, 93, 0.05);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
        }
        
        .empty-state h3 {
            font-size: 18px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .empty-state p {
            color: var(--text-muted);
            font-size: 14px;
            max-width: 400px;
            margin: 0 auto;
        }
        
        .export-actions {
            display: flex;
            gap: 8px;
            align-items: center;
        }
        
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            font-size: 14px;
            font-weight: 600;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.3s ease;
            font-family: 'DM Sans', sans-serif;
        }
        
        .btn-outline {
            background: var(--surface);
            color: var(--primary);
            border: 2px solid var(--border);
        }
        
        .btn-outline:hover {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.02);
        }
        
        @media (max-width: 1200px) {
            .table-header,
            .table-row {
                grid-template-columns: 2fr 2fr 1fr 1fr 1fr 1fr;
            }
            
            .table-cell:last-child {
                grid-column: 1 / -1;
                margin-top: 12px;
                justify-content: flex-end;
            }
        }
        
        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                gap: 16px;
            }
            
            .search-container {
                padding: 24px;
            }
            
            .results-summary {
                flex-direction: column;
                gap: 12px;
                align-items: flex-start;
            }
            
            .export-actions {
                width: 100%;
                justify-content: flex-end;
            }
            
            .table-header,
            .table-row {
                grid-template-columns: 1fr;
                gap: 12px;
            }
            
            .table-cell {
                justify-content: space-between;
                padding: 4px 0;
            }
            
            .table-cell:before {
                content: attr(data-label);
                font-weight: 600;
                color: var(--text-muted);
                font-size: 12px;
            }
            
            .action-buttons {
                justify-content: flex-end;
                margin-top: 8px;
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
                        <h1>Search Batches</h1>
                        <p>Search for batches by batch number or product</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/batches" class="back-link">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>
                        Back to All Batches
                    </a>
                </div>
                
                <div class="search-container">
                    <form method="get" action="${pageContext.request.contextPath}/batches/search" id="searchForm">
                        <div class="search-box">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="search-icon">
                                <path d="M11 19a8 8 0 100-16 8 8 0 000 16zM21 21l-4.35-4.35"/>
                            </svg>
                            <input 
                                type="text" 
                                name="q" 
                                id="searchInput" 
                                class="search-input" 
                                placeholder="Search by batch number, product name, or item code..."
                                value="<%= searchTerm != null ? searchTerm : "" %>"
                                autocomplete="off"
                            >
                            <button type="submit" style="display: none;"></button>
                        </div>
                        <div class="search-hint">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M13 16h-1v-4h1m0-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                            Press Enter to search. You can search by batch number, product name, or item code.
                        </div>
                    </form>
                </div>
                
                <% if (searchTerm != null && !searchTerm.trim().isEmpty()) { %>
                    <div class="results-summary">
                        <div class="results-count">
                            Found <strong><%= totalResults %></strong> result(s) for 
                            <span class="search-term">"<%= searchTerm %>"</span>
                        </div>
                        <div class="export-actions">
                            <a href="${pageContext.request.contextPath}/batches" class="btn btn-outline">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M6 18L18 6M6 6l12 12"/>
                                </svg>
                                Clear Search
                            </a>
                        </div>
                    </div>
                    
                    <% if (batches.isEmpty()) { %>
                        <div class="empty-state">
                            <div class="empty-state-icon">
                                <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                                </svg>
                            </div>
                            <h3>No Results Found</h3>
                            <p><%= emptyMessage != null ? emptyMessage : "No batches found matching your search criteria. Try different keywords or check the spelling." %></p>
                        </div>
                    <% } else { %>
                        <div class="results-table">
                            <div class="table-header">
                                <div class="table-cell">Batch Number</div>
                                <div class="table-cell">Product Item</div>
                                <div class="table-cell">Manufacturing</div>
                                <div class="table-cell">Expiration</div>
                                <div class="table-cell">Current Stock</div>
                                <div class="table-cell">Status</div>
                                <div class="table-cell">Actions</div>
                            </div>
                            
                            <div class="results-grid">
                                <% for (Map<String, Object> batchInfo : batches) {
                                    Batch batch = (Batch) batchInfo.get("batch");
                                    Item item = (Item) batchInfo.get("item");
                                    int currentStock = (Integer) batchInfo.get("currentStock");
                                    boolean isExpired = (Boolean) batchInfo.get("isExpired");
                                    int daysUntilExpiration = (Integer) batchInfo.get("daysUntilExpiration");
                                    
                                    String statusClass = "";
                                    String statusText = "";
                                    
                                    if (isExpired) {
                                        statusClass = "status-expired";
                                        statusText = "EXPIRED";
                                    } else if (daysUntilExpiration <= 7) {
                                        statusClass = "status-critical";
                                        statusText = "CRITICAL (" + daysUntilExpiration + "d)";
                                    } else if (daysUntilExpiration <= 30) {
                                        statusClass = "status-warning";
                                        statusText = "WARNING (" + daysUntilExpiration + "d)";
                                    } else if (daysUntilExpiration <= 90) {
                                        statusClass = "status-attention";
                                        statusText = "ATTENTION (" + daysUntilExpiration + "d)";
                                    } else {
                                        statusClass = "status-good";
                                        statusText = "GOOD (" + daysUntilExpiration + "d)";
                                    }
                                %>
                                <div class="table-row">
                                    <div class="table-cell" data-label="Batch Number">
                                        <strong><%= batch.getBatchNumber() %></strong>
                                    </div>
                                    <div class="table-cell" data-label="Product Item">
                                        <%= item.getItemName() %>
                                        <span style="color: var(--text-muted); font-size: 12px; margin-left: 8px;">
                                            (<%= item.getUnit() %>)
                                        </span>
                                    </div>
                                    <div class="table-cell" data-label="Manufacturing">
                                        <%= dateFormat.format(batch.getManufacturingDate()) %>
                                    </div>
                                    <div class="table-cell" data-label="Expiration">
                                        <%= dateFormat.format(batch.getExpirationDate()) %>
                                    </div>
                                    <div class="table-cell" data-label="Current Stock">
                                        <%= currentStock %> units
                                    </div>
                                    <div class="table-cell" data-label="Status">
                                        <span class="status-badge <%= statusClass %>">
                                            <%= statusText %>
                                        </span>
                                    </div>
                                    <div class="table-cell" data-label="Actions">
                                        <div class="action-buttons">
                                            <a href="${pageContext.request.contextPath}/batches/view?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="View Details">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                                    <circle cx="12" cy="12" r="3"/>
                                                </svg>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/batches/edit?id=<%= batch.getBatchID() %>" 
                                               class="btn-icon" title="Edit">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
                                                    <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
                                                </svg>
                                            </a>
                                        </div>
                                    </div>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    <% } %>
                <% } else { %>
                    <div class="empty-state">
                        <div class="empty-state-icon">
                            <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                            </svg>
                        </div>
                        <h3>Search Batches</h3>
                        <p>Enter a search term above to find batches by batch number, product name, or item code.</p>
                    </div>
                <% } %>
            </div>
        </main>
    </div>
    
    <script>
        // Focus search input on page load
        document.getElementById('searchInput').focus();
        
        // Handle Enter key for search
        document.getElementById('searchInput').addEventListener('keyup', function(event) {
            if (event.key === 'Enter') {
                const searchTerm = this.value.trim();
                if (searchTerm.length > 0) {
                    document.getElementById('searchForm').submit();
                }
            }
        });
        
        // Auto-select search text when input is focused
        document.getElementById('searchInput').addEventListener('focus', function() {
            this.select();
        });
        
        // Debounced search for real-time suggestions (optional enhancement)
        let searchTimeout;
        document.getElementById('searchInput').addEventListener('input', function() {
            clearTimeout(searchTimeout);
            
            const searchTerm = this.value.trim();
            if (searchTerm.length >= 2) {
                searchTimeout = setTimeout(() => {
                    // Could implement real-time search suggestions here
                    // fetch(`${pageContext.request.contextPath}/batches/search/suggest?q=${encodeURIComponent(searchTerm)}`)
                    //     .then(response => response.json())
                    //     .then(suggestions => showSuggestions(suggestions));
                }, 300);
            }
        });
        
        // Clear search button functionality
        function clearSearch() {
            document.getElementById('searchInput').value = '';
            document.getElementById('searchInput').focus();
            window.location.href = '${pageContext.request.contextPath}/batches/search';
        }
        
        // Keyboard shortcuts
        document.addEventListener('keydown', function(event) {
            // Focus search with Ctrl/Cmd + K
            if ((event.ctrlKey || event.metaKey) && event.key === 'k') {
                event.preventDefault();
                document.getElementById('searchInput').focus();
                document.getElementById('searchInput').select();
            }
            
            // Clear search with Escape when focused
            if (event.key === 'Escape' && document.activeElement === document.getElementById('searchInput')) {
                document.getElementById('searchInput').value = '';
                document.getElementById('searchInput').focus();
            }
        });
        
        // Add search history (optional enhancement)
        function addToSearchHistory(searchTerm) {
            if (searchTerm && searchTerm.trim().length > 0) {
                let searchHistory = JSON.parse(localStorage.getItem('batchSearchHistory') || '[]');
                searchHistory = searchHistory.filter(term => term !== searchTerm);
                searchHistory.unshift(searchTerm);
                searchHistory = searchHistory.slice(0, 10); // Keep only last 10 searches
                localStorage.setItem('batchSearchHistory', JSON.stringify(searchHistory));
            }
        }
        
        // Load search history on page load
        window.addEventListener('DOMContentLoaded', function() {
            const searchHistory = JSON.parse(localStorage.getItem('batchSearchHistory') || '[]');
            if (searchHistory.length > 0) {
                // Could show recent searches dropdown
            }
        });
    </script>
</body>
</html>