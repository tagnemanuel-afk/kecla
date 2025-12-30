<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<div class="list-group">
    <c:forEach var="customer" items="${customers}">
        <a href="#" class="list-group-item list-group-item-action customer-card"
           onclick="selectCustomer(${customer.id}, '${customer.name}', '${customer.phone}', ${customer.availableCredit})">
            <div class="d-flex w-100 justify-content-between">
                <h6 class="mb-1">${customer.name}</h6>
                <small>${customer.type}</small>
            </div>
            <p class="mb-1">${customer.phone}</p>
            <small>Available Credit: $${customer.availableCredit}</small>
        </a>
    </c:forEach>
    <c:if test="${empty customers}">
        <div class="text-center text-muted py-3">
            No customers found
        </div>
    </c:if>
</div>