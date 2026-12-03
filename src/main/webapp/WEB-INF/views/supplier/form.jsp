<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="model.Supplier" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= "edit".equals(request.getAttribute("formAction")) ? "Edit Supplier" : "New Supplier" %> - KeclaSARL</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/styles.css" %>
        
        .form-container {
            max-width: 800px;
            margin: 0 auto;
        }
        
        .form-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 32px;
        }
        
        .form-header {
            margin-bottom: 32px;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--border);
        }
        
        .form-title {
            font-size: 24px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }
        
        .form-subtitle {
            color: var(--text-muted);
            font-size: 14px;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 32px;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        
        .form-group.full-width {
            grid-column: span 2;
        }
        
        .form-label {
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
        }
        
        .form-label.required:after {
            content: " *";
            color: var(--error);
        }
        
        .form-input, .form-select, .form-textarea {
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'DM Sans', sans-serif;
            background: white;
            transition: all 0.3s ease;
        }
        
        .form-input:focus, .form-select:focus, .form-textarea:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(44, 95, 93, 0.08);
        }
        
        .form-textarea {
            min-height: 100px;
            resize: vertical;
        }
        
        .form-hint {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 4px;
        }
        
        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 16px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--error);
            padding: 16px 20px;
            border-radius: 12px;
            margin-bottom: 24px;
            border: 1px solid rgba(220, 38, 38, 0.2);
            font-size: 14px;
        }
        
        .rating-input {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-top: 8px;
        }
        
        .rating-stars {
            display: flex;
            gap: 4px;
        }
        
        .rating-star {
            font-size: 24px;
            cursor: pointer;
            color: var(--border);
            transition: color 0.2s ease;
        }
        
        .rating-star.active {
            color: var(--warning);
        }
        
        .rating-value-display {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
            min-width: 40px;
        }
        
        .payment-terms-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
            gap: 12px;
            margin-top: 8px;
        }
        
        .payment-term-option {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 12px;
            border: 2px solid var(--border);
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .payment-term-option:hover {
            border-color: var(--primary-light);
        }
        
        .payment-term-option.selected {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.05);
        }
        
        .payment-term-radio {
            display: none;
        }
        
        .payment-term-label {
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            flex-grow: 1;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="form-container">
                <div class="form-card">
                    <div class="form-header">
                        <h1 class="form-title">
                            <%= "edit".equals(request.getAttribute("formAction")) ? "Edit Supplier" : "Create New Supplier" %>
                        </h1>
                        <p class="form-subtitle">
                            <%= "edit".equals(request.getAttribute("formAction")) ? 
                                "Update supplier information and terms" : 
                                "Add a new supplier to the system" %>
                        </p>
                    </div>
                    
                    <% if (request.getAttribute("error") != null) { %>
                        <div class="alert-error">
                            <%= request.getAttribute("error") %>
                        </div>
                    <% } %>
                    
                    <form method="post" action="${pageContext.request.contextPath}/suppliers/<%= "edit".equals(request.getAttribute("formAction")) ? "update" : "create" %>">
                        <% if ("edit".equals(request.getAttribute("formAction"))) { 
                            Supplier supplier = (Supplier) request.getAttribute("supplier"); %>
                            <input type="hidden" name="supplierID" value="<%= supplier.getSupplierID() %>">
                        <% } %>
                        
                        <div class="form-grid">
                            <div class="form-group">
                                <label class="form-label required">Supplier Name</label>
                                <input type="text" name="supplierName" class="form-input" 
                                       value="${supplier != null ? supplier.supplierName : param.supplierName}" 
                                       required maxlength="200">
                                <div class="form-hint">Official business or company name (2-200 characters)</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">Contact Person</label>
                                <input type="text" name="contactPerson" class="form-input" 
                                       value="${supplier != null ? supplier.contactPerson : param.contactPerson}" 
                                       maxlength="100">
                                <div class="form-hint">Primary contact for orders and communication</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">Phone Number</label>
                                <input type="tel" name="phone" class="form-input" 
                                       value="${supplier != null ? supplier.phone : param.phone}" 
                                       pattern="[\+\d\s\-\(\)]{8,20}">
                                <div class="form-hint">Format: +1234567890 or 123-456-7890</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">Email Address</label>
                                <input type="email" name="email" class="form-input" 
                                       value="${supplier != null ? supplier.email : param.email}" 
                                       maxlength="100">
                                <div class="form-hint">For order confirmations and communications</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">Lead Time (Days)</label>
                                <input type="number" name="leadTimeDays" class="form-input" 
                                       value="${supplier != null ? supplier.leadTimeDays : (param.leadTimeDays != null ? param.leadTimeDays : '0')}" 
                                       min="0" max="365">
                                <div class="form-hint">Average delivery time after order placement</div>
                            </div>
                       <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<div class="form-group">
    <label class="form-label">Supplier Rating</label>
    <div class="rating-input">
        <div class="rating-stars" id="ratingStars">
            <c:set var="currentRating" value="${supplier != null ? supplier.rating : 0.0}" />
            <c:if test="${not empty param.rating}">
                <c:catch var="parseError">
                    <c:set var="currentRating" value="${Double.parseDouble(param.rating)}" />
                </c:catch>
            </c:if>
            
            <c:forEach begin="1" end="5" var="i">
                <span class="rating-star ${i <= currentRating ? 'active' : ''}" 
                      data-value="${i}">★</span>
            </c:forEach>
        </div>
        <div class="rating-value-display" id="ratingValue">
            <fmt:formatNumber value="${currentRating}" pattern="0.0" />
        </div>
        <input type="hidden" name="rating" id="ratingInput" value="${currentRating}">
    </div>
</div>
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/suppliers" class="btn btn-secondary">
                                Cancel
                            </a>
                            <button type="submit" class="btn btn-primary">
                                <%= "edit".equals(request.getAttribute("formAction")) ? "Update Supplier" : "Create Supplier" %>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Rating stars interaction
        const ratingStars = document.querySelectorAll('.rating-star');
        const ratingValue = document.getElementById('ratingValue');
        const ratingInput = document.getElementById('ratingInput');
        
        ratingStars.forEach(star => {
            star.addEventListener('click', function() {
                const value = parseFloat(this.getAttribute('data-value'));
                ratingInput.value = value;
                
                // Update star display
                ratingStars.forEach(s => {
                    const starValue = parseFloat(s.getAttribute('data-value'));
                    s.classList.toggle('active', starValue <= value);
                });
                
                // Update displayed value
                ratingValue.textContent = value.toFixed(1);
            });
            
            star.addEventListener('mouseover', function() {
                const value = parseFloat(this.getAttribute('data-value'));
                
                // Preview rating on hover
                ratingStars.forEach(s => {
                    const starValue = parseFloat(s.getAttribute('data-value'));
                    s.style.color = starValue <= value ? 'var(--warning)' : 'var(--border)';
                });
            });
            
            star.addEventListener('mouseout', function() {
                // Reset to current rating
                const currentValue = parseFloat(ratingInput.value);
                ratingStars.forEach(s => {
                    const starValue = parseFloat(s.getAttribute('data-value'));
                    s.style.color = starValue <= currentValue ? 'var(--warning)' : 'var(--border)';
                });
            });
        });
        
        // Payment terms selection
        document.querySelectorAll('.payment-term-option').forEach(option => {
            option.addEventListener('click', function() {
                document.querySelectorAll('.payment-term-option').forEach(opt => {
                    opt.classList.remove('selected');
                });
                this.classList.add('selected');
                this.querySelector('input[type="radio"]').checked = true;
            });
        });
        
        // Form validation
        document.querySelector('form').addEventListener('submit', function(event) {
            const supplierName = document.querySelector('input[name="supplierName"]');
            const leadTimeDays = document.querySelector('input[name="leadTimeDays"]');
            const rating = document.querySelector('input[name="rating"]');
            const email = document.querySelector('input[name="email"]');
            const phone = document.querySelector('input[name="phone"]');
            
            // Validate name length
            if (supplierName.value.trim().length < 2 || supplierName.value.trim().length > 200) {
                alert('Supplier name must be between 2 and 200 characters.');
                supplierName.focus();
                event.preventDefault();
                return;
            }
            
            // Validate lead time
            const leadTime = parseInt(leadTimeDays.value);
            if (isNaN(leadTime) || leadTime < 0 || leadTime > 365) {
                alert('Lead time must be between 0 and 365 days.');
                leadTimeDays.focus();
                event.preventDefault();
                return;
            }
            
            // Validate rating
            const ratingValue = parseFloat(rating.value);
            if (isNaN(ratingValue) || ratingValue < 0 || ratingValue > 5) {
                alert('Rating must be between 0.0 and 5.0.');
                event.preventDefault();
                return;
            }
            
            // Validate email if provided
            if (email.value && email.value.trim() !== '') {
                const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                if (!emailRegex.test(email.value)) {
                    alert('Please enter a valid email address.');
                    email.focus();
                    event.preventDefault();
                    return;
                }
            }
            
            // Validate phone if provided
            if (phone.value && phone.value.trim() !== '') {
                const phoneRegex = /^[\+\d\s\-\(\)]{8,20}$/;
                if (!phoneRegex.test(phone.value)) {
                    alert('Please enter a valid phone number (8-20 digits).');
                    phone.focus();
                    event.preventDefault();
                    return;
                }
            }
        });
    </script>
</body>
</html>