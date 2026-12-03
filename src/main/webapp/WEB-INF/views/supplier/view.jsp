<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Supplier, java.util.Map, java.text.SimpleDateFormat, java.text.NumberFormat" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier Details - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .details-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .page-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--primary);
            text-decoration: none;
            font-weight: 600;
        }
        
        .supplier-header {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
            margin-bottom: 24px;
        }
        
        .supplier-info-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 32px;
        }
        
        .supplier-basic h1 {
            font-size: 28px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .supplier-contact {
            margin-top: 24px;
        }
        
        .contact-item {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 12px;
            color: var(--text-muted);
        }
        
        .contact-label {
            font-weight: 600;
            min-width: 120px;
            color: var(--text);
        }
        
        .supplier-stats {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
        }
        
        .stat-item {
            margin-bottom: 20px;
        }
        
        .stat-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.3px;
            margin-bottom: 4px;
        }
        
        .stat-value {
            font-size: 20px;
            font-weight: 700;
            color: var(--text);
            font-family: 'Crimson Pro', serif;
        }
        
        .stat-value.highlight {
            color: var(--primary);
        }
        
        .rating-display-large {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 16px;
        }
        
        .rating-stars-large {
            display: flex;
            gap: 4px;
            font-size: 24px;
            color: var(--warning);
        }
        
        .rating-value-large {
            font-size: 24px;
            font-weight: 700;
            color: var(--warning);
        }
        
        .lead-time-badge {
            display: inline-block;
            padding: 8px 16px;
            background: rgba(44, 95, 93, 0.1);
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            color: var(--primary);
            margin-top: 8px;
        }
        
        .tabs-container {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 24px;
        }
        
        .tabs-header {
            display: flex;
            border-bottom: 1px solid var(--border);
            background: rgba(44, 95, 93, 0.02);
        }
        
        .tab-button {
            padding: 18px 32px;
            border: none;
            background: none;
            font-size: 15px;
            font-weight: 600;
            color: var(--text-muted);
            cursor: pointer;
            position: relative;
            transition: all 0.3s ease;
        }
        
        .tab-button:hover {
            color: var(--text);
        }
        
        .tab-button.active {
            color: var(--primary);
        }
        
        .tab-button.active:after {
            content: '';
            position: absolute;
            bottom: -1px;
            left: 0;
            right: 0;
            height: 3px;
            background: var(--primary);
        }
        
        .tab-content {
            padding: 32px;
        }
        
        .tab-pane {
            display: none;
        }
        
        .tab-pane.active {
            display: block;
        }
        
        .performance-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        
        .performance-card {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
            text-align: center;
        }
        
        .performance-value {
            font-size: 32px;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 8px;
            font-family: 'Crimson Pro', serif;
        }
        
        .performance-label {
            font-size: 14px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-weight: 600;
        }
        
        .status-badges {
            display: flex;
            gap: 12px;
            margin-top: 16px;
            flex-wrap: wrap;
        }
        
        .status-badge-small {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning);
        }
        
        .status-completed {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-cancelled {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
        }
        
        .rating-update-form {
            background: rgba(44, 95, 93, 0.03);
            border-radius: 12px;
            padding: 24px;
            margin-top: 24px;
        }
        
        .form-row {
            display: flex;
            gap: 16px;
            align-items: flex-end;
        }
        
        .form-group {
            flex: 1;
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="details-container">
                <div class="page-actions">
                    <a href="${pageContext.request.contextPath}/suppliers" class="back-link">
                        ← Back to Suppliers
                    </a>
                    <div>
                        <a href="${pageContext.request.contextPath}/suppliers/manage?view=form&formAction=edit&id=${param.id}" 
                           class="btn btn-primary">Edit Supplier</a>
                    </div>
                </div>
                
                <%
                    Map<String, Object> supplierData = (Map<String, Object>) request.getAttribute("supplierData");
                    if (supplierData == null || !(Boolean) supplierData.get("success")) {
                        response.sendRedirect(request.getContextPath() + "/suppliers?error=Supplier not found");
                        return;
                    }
                    
                    Supplier supplier = (Supplier) supplierData.get("supplier");
                    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                    SimpleDateFormat dateTimeFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm");
                    NumberFormat currencyFormat = NumberFormat.getCurrencyInstance();
                    NumberFormat ratingFormat = NumberFormat.getInstance();
                    ratingFormat.setMaximumFractionDigits(1);
                    
                    int totalOrders = (Integer) supplierData.get("totalOrders");
                    double totalPurchaseAmount = (Double) supplierData.get("totalPurchaseAmount");
                    double averageOrderValue = (Double) supplierData.get("averageOrderValue");
                    Map<String, Integer> ordersByStatus = (Map<String, Integer>) supplierData.get("ordersByStatus");
                    java.sql.Timestamp lastOrderDate = (java.sql.Timestamp) supplierData.get("lastOrderDate");
                    
                    String ratingStars = "";
                    for (int i = 1; i <= 5; i++) {
                        if (i <= Math.floor(supplier.getRating())) {
                            ratingStars += "★";
                        } else if (i == Math.ceil(supplier.getRating()) && supplier.getRating() % 1 >= 0.5) {
                            ratingStars += "½";
                        } else {
                            ratingStars += "☆";
                        }
                    }
                %>
                
                <% if (request.getParameter("success") != null) { %>
                    <div class="alert alert-success" style="margin-bottom: 24px;">
                        <% if ("rating_updated".equals(request.getParameter("success"))) { %>
                            Supplier rating updated successfully
                        <% } %>
                    </div>
                <% } %>
                
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-error" style="margin-bottom: 24px;">
                        <%= request.getParameter("error") %>
                    </div>
                <% } %>
                
                <div class="supplier-header">
                    <div class="supplier-info-grid">
                        <div class="supplier-basic">
                            <h1><%= supplier.getSupplierName() %></h1>
                            
                            <div class="rating-display-large">
                                <div class="rating-stars-large"><%= ratingStars %></div>
                                <div class="rating-value-large"><%= ratingFormat.format(supplier.getRating()) %></div>
                            </div>
                            
                            <% if (!supplier.isActive()) { %>
                                <div style="display: inline-block; background: rgba(220, 38, 38, 0.1); color: var(--error); padding: 6px 14px; border-radius: 8px; font-size: 14px; font-weight: 600; margin-bottom: 8px;">
                                    Inactive
                                </div>
                            <% } %>
                            
                            <% if (supplier.getLeadTimeDays() > 0) { %>
                                <div class="lead-time-badge">
                                    Lead Time: <%= supplier.getLeadTimeDays() %> days
                                </div>
                            <% } %>
                            
                            <div class="supplier-contact">
                                <% if (supplier.getContactPerson() != null && !supplier.getContactPerson().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Contact Person:</span>
                                        <span><%= supplier.getContactPerson() %></span>
                                    </div>
                                <% } %>
                                
                                <% if (supplier.getPhone() != null && !supplier.getPhone().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Phone:</span>
                                        <span><%= supplier.getPhone() %></span>
                                    </div>
                                <% } %>
                                
                                <% if (supplier.getEmail() != null && !supplier.getEmail().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Email:</span>
                                        <span><%= supplier.getEmail() %></span>
                                    </div>
                                <% } %>
                                
                                <% if (supplier.getAddress() != null && !supplier.getAddress().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Address:</span>
                                        <span><%= supplier.getAddress() %></span>
                                    </div>
                                <% } %>
                                
                                <% if (supplier.getPaymentTerms() != null && !supplier.getPaymentTerms().isEmpty()) { %>
                                    <div class="contact-item">
                                        <span class="contact-label">Payment Terms:</span>
                                        <span><%= supplier.getPaymentTerms() %></span>
                                    </div>
                                <% } %>
                                
                                <div class="contact-item">
                                    <span class="contact-label">Member Since:</span>
                                    <span><%= dateFormat.format(supplier.getCreatedDate()) %></span>
                                </div>
                            </div>
                        </div>
                        
                        <div class="supplier-stats">
                            <div class="stat-item">
                                <div class="stat-label">Total Orders</div>
                                <div class="stat-value highlight"><%= totalOrders %></div>
                            </div>
                            
                            <div class="stat-item">
                                <div class="stat-label">Total Purchase Amount</div>
                                <div class="stat-value highlight"><%= currencyFormat.format(totalPurchaseAmount) %></div>
                            </div>
                            
                            <div class="stat-item">
                                <div class="stat-label">Average Order Value</div>
                                <div class="stat-value highlight"><%= currencyFormat.format(averageOrderValue) %></div>
                            </div>
                            
                            <% if (lastOrderDate != null) { %>
                                <div class="stat-item">
                                    <div class="stat-label">Last Order Date</div>
                                    <div class="stat-value"><%= dateFormat.format(lastOrderDate) %></div>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>
                
                <div class="tabs-container">
                    <div class="tabs-header">
                        <button class="tab-button active" data-tab="overview">Overview</button>
                        <button class="tab-button" data-tab="performance">Performance</button>
                        <button class="tab-button" data-tab="orders">Order History</button>
                        <button class="tab-button" data-tab="rating">Rating Management</button>
                    </div>
                    
                    <div class="tab-content">
                        <!-- Overview Tab -->
                        <div id="overview" class="tab-pane active">
                            <h3 style="margin-bottom: 24px; font-size: 18px; font-weight: 600;">Supplier Summary</h3>
                            <p style="color: var(--text-muted); line-height: 1.6; margin-bottom: 32px;">
                                This supplier was added on <%= dateFormat.format(supplier.getCreatedDate()) %>. 
                                <% if (totalOrders > 0) { %>
                                    They have fulfilled <%= totalOrders %> order(s) with a total value of 
                                    <%= currencyFormat.format(totalPurchaseAmount) %>.
                                <% } else { %>
                                    They have not fulfilled any orders yet.
                                <% } %>
                            </p>
                            
                            <% if (ordersByStatus != null && !ordersByStatus.isEmpty()) { %>
                                <h4 style="margin-bottom: 16px; font-size: 16px; font-weight: 600;">Order Status Breakdown</h4>
                                <div class="status-badges">
                                    <% for (Map.Entry<String, Integer> entry : ordersByStatus.entrySet()) { 
                                        String statusClass = "status-pending";
                                        if ("Completed".equals(entry.getKey())) statusClass = "status-completed";
                                        else if ("Cancelled".equals(entry.getKey())) statusClass = "status-cancelled";
                                    %>
                                        <span class="status-badge-small <%= statusClass %>">
                                            <%= entry.getKey() %>: <%= entry.getValue() %>
                                        </span>
                                    <% } %>
                                </div>
                            <% } %>
                        </div>
                        
                        <!-- Performance Tab -->
                        <div id="performance" class="tab-pane">
                            <h3 style="margin-bottom: 24px; font-size: 18px; font-weight: 600;">Performance Metrics</h3>
                            
                            <div class="performance-grid">
                                <div class="performance-card">
                                    <div class="performance-value"><%= ratingFormat.format(supplier.getRating()) %></div>
                                    <div class="performance-label">Current Rating</div>
                                </div>
                                
                                <div class="performance-card">
                                    <div class="performance-value"><%= supplier.getLeadTimeDays() %></div>
                                    <div class="performance-label">Lead Time (Days)</div>
                                </div>
                                
                                <div class="performance-card">
                                    <div class="performance-value"><%= totalOrders %></div>
                                    <div class="performance-label">Total Orders</div>
                                </div>
                                
                                <div class="performance-card">
                                    <div class="performance-value"><%= currencyFormat.format(totalPurchaseAmount) %></div>
                                    <div class="performance-label">Total Revenue</div>
                                </div>
                            </div>
                            
                            <% if (supplier.getRating() < 3.0 && totalOrders > 5) { %>
                                <div style="margin-top: 32px; padding: 20px; background: rgba(245, 158, 11, 0.1); border-radius: 12px; border: 1px solid rgba(245, 158, 11, 0.2);">
                                    <h4 style="font-size: 16px; font-weight: 600; color: var(--warning); margin-bottom: 8px;">
                                        Performance Notice
                                    </h4>
                                    <p style="color: var(--warning); font-size: 14px;">
                                        This supplier has a rating below 3.0. Consider reviewing their performance and 
                                        discussing improvements or seeking alternative suppliers.
                                    </p>
                                </div>
                            <% } %>
                        </div>
                        
                        <!-- Rating Management Tab -->
                        <div id="rating" class="tab-pane">
                            <h3 style="margin-bottom: 24px; font-size: 18px; font-weight: 600;">Rating Management</h3>
                            
                            <div style="background: rgba(44, 95, 93, 0.03); border-radius: 12px; padding: 24px; margin-bottom: 24px;">
                                <div style="text-align: center; margin-bottom: 20px;">
                                    <div style="font-size: 48px; color: var(--warning); margin-bottom: 8px;">
                                        <%= ratingStars %>
                                    </div>
                                    <div style="font-size: 32px; font-weight: 700; color: var(--warning);">
                                        <%= ratingFormat.format(supplier.getRating()) %> / 5.0
                                    </div>
                                    <div style="color: var(--text-muted); margin-top: 8px;">
                                        Current supplier rating
                                    </div>
                                </div>
                            </div>
                            
                            <div class="rating-update-form">
                                <h4 style="margin-bottom: 16px; font-size: 16px; font-weight: 600;">Update Supplier Rating</h4>
                                <form method="post" action="${pageContext.request.contextPath}/suppliers/update-rating" 
                                      onsubmit="return validateRating()">
                                    <input type="hidden" name="supplierID" value="<%= supplier.getSupplierID() %>">
                                    
                                    <div class="form-row">
                                        <div class="form-group">
                                            <label style="display: block; font-size: 14px; font-weight: 600; margin-bottom: 8px;">
                                                New Rating (0.0 - 5.0)
                                            </label>
                                            <input type="number" name="rating" class="form-input" 
                                                   id="newRatingInput" value="<%= ratingFormat.format(supplier.getRating()) %>" 
                                                   min="0" max="5" step="0.1" required>
                                            <div style="display: flex; gap: 4px; margin-top: 8px;" id="ratingPreview">
                                                <% for (int i = 1; i <= 5; i++) { %>
                                                    <span style="font-size: 20px; color: var(--border);">★</span>
                                                <% } %>
                                            </div>
                                        </div>
                                        
                                        <div class="form-group">
                                            <label style="display: block; font-size: 14px; font-weight: 600; margin-bottom: 8px;">
                                                Reason for Change
                                            </label>
                                            <input type="text" name="reason" class="form-input" 
                                                   placeholder="E.g., Improved delivery time, Quality issues" required>
                                        </div>
                                        
                                        <button type="submit" class="btn btn-primary" style="height: fit-content;">
                                            Update Rating
                                        </button>
                                    </div>
                                </form>
                            </div>
                            
                            <div style="margin-top: 32px; padding: 20px; background: rgba(44, 95, 93, 0.05); border-radius: 12px;">
                                <h4 style="font-size: 16px; font-weight: 600; color: var(--text); margin-bottom: 12px;">
                                    Rating Guidelines
                                </h4>
                                <ul style="color: var(--text-muted); font-size: 14px; line-height: 1.6; padding-left: 20px;">
                                    <li><strong>5.0:</strong> Excellent performance, exceeds expectations</li>
                                    <li><strong>4.0-4.9:</strong> Very good performance, reliable</li>
                                    <li><strong>3.0-3.9:</strong> Acceptable performance, meets requirements</li>
                                    <li><strong>2.0-2.9:</strong> Needs improvement, frequent issues</li>
                                    <li><strong>1.0-1.9:</strong> Poor performance, consider replacement</li>
                                    <li><strong>0.0-0.9:</strong> Unacceptable performance</li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Tab switching
        document.querySelectorAll('.tab-button').forEach(button => {
            button.addEventListener('click', function() {
                const tabId = this.getAttribute('data-tab');
                
                // Update active tab button
                document.querySelectorAll('.tab-button').forEach(btn => {
                    btn.classList.remove('active');
                });
                this.classList.add('active');
                
                // Show active tab content
                document.querySelectorAll('.tab-pane').forEach(pane => {
                    pane.classList.remove('active');
                });
                document.getElementById(tabId).classList.add('active');
            });
        });
        
        // Rating preview
        const newRatingInput = document.getElementById('newRatingInput');
        const ratingPreview = document.getElementById('ratingPreview');
        const stars = ratingPreview.querySelectorAll('span');
        
        newRatingInput.addEventListener('input', function() {
            const value = parseFloat(this.value) || 0;
            
            stars.forEach((star, index) => {
                const starNumber = index + 1;
                if (starNumber <= Math.floor(value)) {
                    star.textContent = '★';
                    star.style.color = 'var(--warning)';
                } else if (starNumber === Math.ceil(value) && value % 1 >= 0.5) {
                    star.textContent = '½';
                    star.style.color = 'var(--warning)';
                } else {
                    star.textContent = '★';
                    star.style.color = 'var(--border)';
                }
            });
        });
        
        // Initialize rating preview
        newRatingInput.dispatchEvent(new Event('input'));
        
        function validateRating() {
            const newRating = parseFloat(newRatingInput.value);
            
            if (isNaN(newRating) || newRating < 0 || newRating > 5) {
                alert('Rating must be between 0.0 and 5.0.');
                newRatingInput.focus();
                return false;
            }
            
            if (newRating === <%= supplier.getRating() %>) {
                alert('New rating is the same as current rating.');
                newRatingInput.focus();
                return false;
            }
            
            return confirm('Are you sure you want to update the supplier rating?');
        }
    </script>
</body>
</html>