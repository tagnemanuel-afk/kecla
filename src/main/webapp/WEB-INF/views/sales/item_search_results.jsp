<%@ page contentType="text/html;charset=UTF-8" %>
<div class="row row-cols-1 row-cols-md-2 g-3">
    <c:forEach var="item" items="${items}">
        <div class="col">
            <div class="card item-card h-100" onclick="showItemDetails(${item.itemID})">
                <div class="card-body">
                    <h6 class="card-title">${item.itemName}</h6>
                    <p class="card-text mb-1">
                        <small class="text-muted">Code: ${item.itemCode}</small><br>
                        <small class="text-muted">Category: ${item.categoryName}</small>
                    </p>
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="text-success fw-bold">$${item.sellingPrice}</span>
                        <span class="badge ${item.availableStock > 10 ? 'bg-success' : item.availableStock > 0 ? 'bg-warning' : 'bg-danger'}">
                            Stock: ${item.availableStock}
                        </span>
                    </div>
                </div>
            </div>
        </div>
    </c:forEach>
    <c:if test="${empty items}">
        <div class="col-12 text-center text-muted py-4">
            <i class="bi bi-search display-6"></i>
            <p class="mt-2">No items found</p>
        </div>
    </c:if>
</div>