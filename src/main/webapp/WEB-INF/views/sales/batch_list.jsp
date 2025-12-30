<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div class="list-group">
    <c:forEach var="batch" items="${batches}">
        <label class="list-group-item">
            <div class="form-check">
                <input class="form-check-input" type="radio" name="batchId" 
                       value="${batch.batchID}" 
                       data-quantity="${batch.availableQuantity}"
                       onchange="updateMaxQuantity(this)">
                <div class="form-check-label w-100">
                    <div class="d-flex justify-content-between">
                        <strong>${batch.batchNumber}</strong>
                        <span class="badge bg-info">Qty: ${batch.availableQuantity}</span>
                    </div>
                    <small class="text-muted">
                        Expiry: ${batch.expiryDate != null ? batch.expiryDate : 'N/A'}
                    </small>
                </div>
            </div>
        </label>
    </c:forEach>
    <c:if test="${empty batches}">
        <div class="text-center text-muted py-3">
            No batches available for this location
        </div>
    </c:if>
</div>
<script>
    function updateMaxQuantity(radio) {
        const maxQty = parseInt(radio.dataset.quantity);
        document.getElementById('quantity').max = maxQty;
        if (parseInt(document.getElementById('quantity').value) > maxQty) {
            document.getElementById('quantity').value = maxQty;
            calculateItemTotal();
        }
    }
</script>