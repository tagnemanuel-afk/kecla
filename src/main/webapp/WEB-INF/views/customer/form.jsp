<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="model.Customer" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= "edit".equals(request.getAttribute("formAction")) ? "Edit Customer" : "New Customer" %> - KeclaSARL</title>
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
        
        .customer-type-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 12px;
            margin-top: 8px;
        }
        
        .customer-type-option {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 12px;
            border: 2px solid var(--border);
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .customer-type-option:hover {
            border-color: var(--primary-light);
        }
        
        .customer-type-option.selected {
            border-color: var(--primary);
            background: rgba(44, 95, 93, 0.05);
        }
        
        .customer-type-radio {
            display: none;
        }
        
        .customer-type-label {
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
                            <%= "edit".equals(request.getAttribute("formAction")) ? "Edit Customer" : "Create New Customer" %>
                        </h1>
                        <p class="form-subtitle">
                            <%= "edit".equals(request.getAttribute("formAction")) ? 
                                "Update customer information and settings" : 
                                "Add a new customer to the system" %>
                        </p>
                    </div>
                    
                    <% if (request.getAttribute("error") != null) { %>
                        <div class="alert-error">
                            <%= request.getAttribute("error") %>
                        </div>
                    <% } %>
                    
                    <form method="post" action="${pageContext.request.contextPath}/customers/<%= "edit".equals(request.getAttribute("formAction")) ? "update" : "create" %>">
                        <% if ("edit".equals(request.getAttribute("formAction"))) { 
                            Customer customer = (Customer) request.getAttribute("customer"); %>
                            <input type="hidden" name="customerID" value="<%= customer.getCustomerID() %>">
                        <% } %>
                        
                        <div class="form-grid">
                            <div class="form-group">
                                <label class="form-label required">Customer Name</label>
                                <input type="text" name="customerName" class="form-input" 
                                       value="${customer != null ? customer.customerName : param.customerName}" 
                                       required maxlength="200">
                                <div class="form-hint">Official business or individual name (2-200 characters)</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">Contact Person</label>
                                <input type="text" name="contactPerson" class="form-input" 
                                       value="${customer != null ? customer.contactPerson : param.contactPerson}" 
                                       maxlength="100">
                                <div class="form-hint">Primary contact for this account</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label required">Phone Number</label>
                                <input type="tel" name="phone" class="form-input" 
                                       value="${customer != null ? customer.phone : param.phone}" 
                                       required pattern="[\+\d\s\-\(\)]{8,20}">
                                <div class="form-hint">Format: +1234567890 or 123-456-7890</div>
                            </div>
                            
                            <div class="form-group">
                                <label class="form-label">Email Address</label>
                                <input type="email" name="email" class="form-input" 
                                       value="${customer != null ? customer.email : param.email}" 
                                       maxlength="100">
                                <div class="form-hint">Optional email for communications</div>
                            </div>
                            
                          <div class="form-group full-width">
    <label class="form-label">Customer Type</label>

    <c:set var="customerTypes"
           value="Individual,Hospital,Clinic,Pharmacy,Wholesale,Corporate,Government,NGO" />

    <c:set var="currentType"
           value="${customer != null ? customer.customerType : param.customerType}" />

    <c:if test="${empty currentType}">
        <c:set var="currentType" value="Individual" />
    </c:if>

    <div class="customer-type-grid">
        <c:forEach var="type" items="${customerTypes}">
            <label class="customer-type-option ${type == currentType ? 'selected' : ''}">
                <input type="radio"
                       name="customerType"
                       value="${type}"
                       class="customer-type-radio"
                       ${type == currentType ? 'checked' : ''}>
                <span class="customer-type-label">${type}</span>
            </label>
        </c:forEach>
    </div>
</div>

<div class="form-group">
    <label class="form-label required">Credit Limit</label>
    <input type="number"
           name="creditLimit"
           class="form-input"
           value="${customer != null 
                    ? customer.creditLimit 
                    : (empty param.creditLimit ? '0.00' : param.creditLimit)}"
           required
           min="0"
           max="10000000"
           step="0.01">
    <div class="form-hint">Maximum credit allowed (0-10,000,000)</div>
</div>

<div class="form-group">
    <label class="form-label">Payment Terms</label>
    <select name="paymentTerms" class="form-select">
        <option value="">Select terms...</option>

        <option value="Net 15"
            ${ (customer != null && customer.paymentTerms == 'Net 15')
               || param.paymentTerms == 'Net 15' ? 'selected' : '' }>
            Net 15
        </option>

        <option value="Net 30"
            ${ (customer != null && customer.paymentTerms == 'Net 30')
               || param.paymentTerms == 'Net 30' ? 'selected' : '' }>
            Net 30
        </option>

        <option value="Net 45"
            ${ (customer != null && customer.paymentTerms == 'Net 45')
               || param.paymentTerms == 'Net 45' ? 'selected' : '' }>
            Net 45
        </option>

        <option value="Net 60"
            ${ (customer != null && customer.paymentTerms == 'Net 60')
               || param.paymentTerms == 'Net 60' ? 'selected' : '' }>
            Net 60
        </option>

        <option value="Due on Receipt"
            ${ (customer != null && customer.paymentTerms == 'Due on Receipt')
               || param.paymentTerms == 'Due on Receipt' ? 'selected' : '' }>
            Due on Receipt
        </option>

        <option value="Custom"
            ${ (customer != null && customer.paymentTerms == 'Custom')
               || param.paymentTerms == 'Custom' ? 'selected' : '' }>
            Custom
        </option>
    </select>
</div>

<div class="form-group full-width">
    <label class="form-label">Address</label>
    <textarea name="address"
              class="form-textarea"
              rows="3"
              maxlength="500">${customer != null ? customer.address : param.address}</textarea>
    <div class="form-hint">Full business or delivery address</div>
</div>

                        
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/customers" class="btn btn-secondary">
                                Cancel
                            </a>
                            <button type="submit" class="btn btn-primary">
                                <%= "edit".equals(request.getAttribute("formAction")) ? "Update Customer" : "Create Customer" %>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        // Handle customer type selection
        document.querySelectorAll('.customer-type-option').forEach(option => {
            option.addEventListener('click', function() {
                document.querySelectorAll('.customer-type-option').forEach(opt => {
                    opt.classList.remove('selected');
                });
                this.classList.add('selected');
                this.querySelector('input[type="radio"]').checked = true;
            });
        });
        
        // Form validation
        document.querySelector('form').addEventListener('submit', function(event) {
            const customerName = document.querySelector('input[name="customerName"]');
            const phone = document.querySelector('input[name="phone"]');
            const creditLimit = document.querySelector('input[name="creditLimit"]');
            const email = document.querySelector('input[name="email"]');
            
            // Validate name length
            if (customerName.value.trim().length < 2 || customerName.value.trim().length > 200) {
                alert('Customer name must be between 2 and 200 characters.');
                customerName.focus();
                event.preventDefault();
                return;
            }
            
            // Validate phone (basic)
            const phoneRegex = /^[\+\d\s\-\(\)]{8,20}$/;
            if (!phoneRegex.test(phone.value)) {
                alert('Please enter a valid phone number (8-20 digits).');
                phone.focus();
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
            
            // Validate credit limit
            const limit = parseFloat(creditLimit.value);
            if (isNaN(limit) || limit < 0 || limit > 10000000) {
                alert('Credit limit must be between 0 and 10,000,000.');
                creditLimit.focus();
                event.preventDefault();
                return;
            }
        });
    </script>
</body>
</html>