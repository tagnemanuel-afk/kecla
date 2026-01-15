<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<aside class="sidebar">
    <div class="sidebar-header">
        <div class="sidebar-logo">MS</div>
        <div class="sidebar-brand">
            <h2>StockFlow</h2>
            <p>Perishable Goods Management</p>
        </div>
    </div>

    <nav>
        <ul class="nav-menu">
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/dashboard" class="nav-link">
                    <span class="nav-icon">📊</span>
                    <span>Dashboard</span>
                </a>
            </li>
            
            <div class="nav-section">
                <div class="nav-section-title">Admin Management</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/admin/manage" class="nav-link">
                        <span>Manage Administrators</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/admin/profile" class="nav-link">
                        <span>My Profile</span>
                    </a>
                </li>
            </div>
            
            <div class="nav-section">
                <div class="nav-section-title">Batches Management</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches" class="nav-link">
                        <span>All Batches</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/add" class="nav-link">
                        <span>Add New Batch</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/expiring" class="nav-link">
                        <span>Expiring Soon</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/expired" class="nav-link">
                        <span>Expired Batches</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/search" class="nav-link">
                        <span>Search Batches</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/analytics" class="nav-link">
                        <span>Batch Analytics</span>
                    </a>
                </li>
            </div>
            
            <div class="nav-section">
                <div class="nav-section-title">Inventory Catalog</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/categories" class="nav-link">
                        <span>Categories</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/items" class="nav-link">
                        <span>Items</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/items/low-stock" class="nav-link">
                        <span>Low Stock Items</span>
                    </a>
                </li>
            </div>
            
            <div class="nav-section">
                <div class="nav-section-title">Location Management</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/locations" class="nav-link">
                        <span>All Locations</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/locations/stock-summary" class="nav-link">
                        <span>Location Summary</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/locations/compare" class="nav-link">
                        <span>Compare Locations</span>
                    </a>
                </li>
            </div>
            
            <div class="nav-section">
                <div class="nav-section-title">Stock Operations</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/entries" class="nav-link">
                        <span>Stock Entries</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/dispatches" class="nav-link">
                        <span>Stock Dispatches</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/movements" class="nav-link">
                        <span>Stock Movements</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/adjustments" class="nav-link">
                        <span>Stock Adjustments</span>
                    </a>
                </li>
            </div>
            <div class="nav-section">
    <div class="nav-section-title">Customer Management</div>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/customers" class="nav-link">
            <span>Customers</span>
        </a>
    </li>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/customers/outstanding" class="nav-link">
            <span>Outstanding Balances</span>
        </a>
    </li>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/customers/over-limit" class="nav-link">
            <span>Credit Over Limits</span>
        </a>
    </li>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/customers/analytics" class="nav-link">
            <span>Customer Analytics</span>
        </a>
    </li>
</div>
            
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/sales" class="nav-link">
                    <span>Sales Management</span>
                </a>
            </li>
            
            <div class="nav-section">
                <div class="nav-section-title">Session</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/logout" class="nav-link">
                        <span>Logout</span>
                    </a>
                </li>
            </div>
            <div class="nav-section">
    <div class="nav-section-title">Supplier Management</div>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/suppliers" class="nav-link">
            <span>Suppliers</span>
        </a>
    </li>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/suppliers/top-suppliers" class="nav-link">
            <span>Top Suppliers</span>
        </a>
    </li>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/suppliers/analytics" class="nav-link">
            <span>Supplier Analytics</span>
        </a>
    </li>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/suppliers/performance" class="nav-link">
            <span>Performance Report</span>
        </a>
    </li>
</div>
  <div class="nav-section">
    <div class="nav-section-title">Purchase Management</div>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/purchase-orders" class="nav-link">
            <span>Purchase List </span>
        </a>
    </li>
    <li class="nav-item">
        <a href="${pageContext.request.contextPath}/purchase-orders/create" class="nav-link">
            <span>Register Purchase</span>
        </a>
    </li>

</div>
        </ul>
    </nav>
    
</aside>