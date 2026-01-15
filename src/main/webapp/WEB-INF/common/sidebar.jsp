<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<aside class="sidebar">
    <div class="sidebar-header">
        <div class="sidebar-logo">
            <svg width="32" height="32" viewBox="0 0 32 32" fill="none">
                <path d="M16 2L2 10L16 18L30 10L16 2Z" fill="currentColor"/>
                <path d="M2 10V22L16 30L30 22V10L16 18L2 10Z" fill="currentColor" fill-opacity="0.7"/>
                <path d="M16 18V30" stroke="currentColor" stroke-width="2"/>
                <path d="M8 14L16 18L24 14" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
            </svg>
        </div>
        <div class="sidebar-brand">
            <h2>StockFlow</h2>
            <p>Perishable Goods Management</p>
        </div>
    </div>

    <nav>
        <ul class="nav-menu">
            <!-- Dashboard -->
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/dashboard" class="nav-link">
                    <span class="nav-icon">
                        <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                            <path d="M3 3H8V10H3V3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                            <path d="M3 14H8V17H3V14Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                            <path d="M12 3H17V8H12V3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                            <path d="M12 12H17V17H12V12Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                        </svg>
                    </span>
                    <span>Dashboard</span>
                </a>
            </li>
            
            <!-- Inventory Management Group -->
            <div class="nav-section">
                <div class="nav-section-title">Inventory</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/categories" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M3 6L10 10L17 6M10 18V10" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <path d="M3 14V6L10 10L17 6V14L10 18L3 14Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                            </svg>
                        </span>
                        <span>Categories</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/items" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <rect x="3" y="5" width="14" height="12" rx="2" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M7 3C7 2.44772 7.44772 2 8 2H12C12.5523 2 13 2.44772 13 3V5H7V3Z" stroke="currentColor" stroke-width="1.5"/>
                                <circle cx="10" cy="11" r="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Items</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/items/low-stock" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M10 5V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M10 6V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="2 2"/>
                            </svg>
                        </span>
                        <span>Low Stock</span>
                    </a>
                </li>
            </div>
            
            <!-- Batches Management Group -->
            <div class="nav-section">
                <div class="nav-section-title">Batches</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M6 5H14M6 9H14M6 13H11" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>All Batches</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/add" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M10 4V16M4 10H16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>New Batch</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/expiring" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M10 5V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Expiring Soon</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/expired" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M6 6L14 14" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <path d="M14 6L6 14" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span>Expired</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/analytics" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M4 15L8 9L12 11L16 5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Analytics</span>
                    </a>
                </li>
            </div>
            
            <!-- Stock Operations Group -->
            <div class="nav-section">
                <div class="nav-section-title">Stock Operations</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/entries" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M5 8L10 5L15 8V13L10 16L5 13V8Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                                <path d="M10 5V16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span>Stock Entries</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/dispatches" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M4 12L10 16L16 12M10 4V16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                        </span>
                        <span>Stock Dispatches</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/movements" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M4 8H16M16 8L12 4M16 8L12 12" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <path d="M16 12H4M4 12L8 16M4 12L8 8" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                        </span>
                        <span>Stock Movements</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/adjustments" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M10 4V16M4 10H16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Adjustments</span>
                    </a>
                </li>
            </div>
            
            <!-- Locations Management Group -->
            <div class="nav-section">
                <div class="nav-section-title">Locations</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/locations" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M15 8C15 11.866 10 17 10 17C10 17 5 11.866 5 8C5 4.13401 7.23858 2 10 2C12.7614 2 15 4.13401 15 8Z" stroke="currentColor" stroke-width="1.5"/>
                                <circle cx="10" cy="8" r="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>All Locations</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/locations/stock-summary" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M6 8H14M6 12H11" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Stock Summary</span>
                    </a>
                </li>
            </div>
            
            <!-- Procurement Group -->
            <div class="nav-section">
                <div class="nav-section-title">Procurement</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/suppliers" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M16 8C16 11.3137 13.3137 14 10 14C6.68629 14 4 11.3137 4 8C4 4.68629 6.68629 2 10 2C13.3137 2 16 4.68629 16 8Z" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M3 17C3 14.2386 5.23858 12 8 12H12C14.7614 12 17 14.2386 17 17" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Suppliers</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/purchase-orders" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M4 6H16M6 10H14M8 14H12" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Purchase Orders</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/purchase-orders/create" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M10 4V16M4 10H16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>New Purchase</span>
                    </a>
                </li>
            </div>
            
            <!-- Sales & Customers Group -->
            <div class="nav-section">
                <div class="nav-section-title">Sales & Customers</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/sales" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M4 7L7 4H13L16 7V15L13 18H7L4 15V7Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                                <circle cx="10" cy="11" r="2" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M10 7V9" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span>Sales</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/customers" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M14 7C14 9.20914 12.2091 11 10 11C7.79086 11 6 9.20914 6 7C6 4.79086 7.79086 3 10 3C12.2091 3 14 4.79086 14 7Z" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M17 16C17 13.2386 14.7614 11 12 11H8C5.23858 11 3 13.2386 3 16" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Customers</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/customers/outstanding" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M10 6V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M10 7V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="2 2"/>
                            </svg>
                        </span>
                        <span>Outstanding</span>
                    </a>
                </li>
            </div>
            
            <!-- Administration Group -->
            <div class="nav-section">
                <div class="nav-section-title">Administration</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/admin/manage" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M16 7C16 9.76142 13.7614 12 11 12C8.23858 12 6 9.76142 6 7C6 4.23858 8.23858 2 11 2C13.7614 2 16 4.23858 16 7Z" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M3 17C3 14.2386 5.23858 12 8 12H14C16.7614 12 19 14.2386 19 17" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Administrators</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/admin/profile" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <circle cx="10" cy="7" r="3" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M17 17C17 13.134 13.866 10 10 10C6.13401 10 3 13.134 3 17" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>My Profile</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/suppliers/analytics" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M4 15L8 9L12 11L16 5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Analytics</span>
                    </a>
                </li>
            </div>
            
            <!-- Session -->
            <div class="nav-section">
                <div class="nav-section-title">Session</div>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/logout" class="nav-link">
                        <span class="nav-icon">
                            <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
                                <path d="M7 7L3 10L7 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <path d="M3 10H13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <path d="M13 4V16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span>Logout</span>
                    </a>
                </li>
            </div>
        </ul>
    </nav>
</aside>

<style>
/* Updated Sidebar Styles */
.sidebar {
    width: 260px;
    background: var(--surface);
    border-right: 1px solid var(--border);
    display: flex;
    flex-direction: column;
    position: fixed;
    height: 100vh;
    overflow-y: auto;
    z-index: 100;
}

.sidebar-header {
    padding: 24px 20px;
    border-bottom: 1px solid var(--border);
    display: flex;
    align-items: center;
    gap: 12px;
    flex-shrink: 0;
}

.sidebar-logo {
    width: 40px;
    height: 40px;
    background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
    border-radius: 10px;
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
}

.sidebar-logo svg {
    width: 24px;
    height: 24px;
}

.sidebar-brand h2 {
    font-family: 'Crimson Pro', serif;
    font-size: 18px;
    font-weight: 600;
    color: var(--text);
    margin-bottom: 2px;
}

.sidebar-brand p {
    font-size: 11px;
    color: var(--text-muted);
    letter-spacing: 0.3px;
}

.nav-menu {
    list-style: none;
    padding: 0;
    margin: 0;
    flex-grow: 1;
    overflow-y: auto;
}

.nav-section {
    padding: 20px 0 8px;
}

.nav-section-title {
    font-size: 11px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    color: var(--text-muted);
    padding: 0 20px 8px;
    border-bottom: 1px solid var(--border);
    margin-bottom: 8px;
}

.nav-item {
    margin: 2px 0;
}

.nav-link {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px 20px;
    color: var(--text-muted);
    text-decoration: none;
    font-size: 14px;
    font-weight: 500;
    transition: all 0.2s ease;
    border-left: 3px solid transparent;
}

.nav-link:hover {
    background: rgba(44, 95, 93, 0.04);
    color: var(--primary);
    border-left-color: var(--primary-light);
}

.nav-link.active {
    background: rgba(44, 95, 93, 0.08);
    color: var(--primary);
    border-left-color: var(--primary);
    font-weight: 600;
}

.nav-icon {
    width: 20px;
    height: 20px;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}

.nav-icon svg {
    width: 18px;
    height: 18px;
}

/* Scrollbar styling for sidebar */
.sidebar::-webkit-scrollbar {
    width: 4px;
}

.sidebar::-webkit-scrollbar-track {
    background: transparent;
}

.sidebar::-webkit-scrollbar-thumb {
    background: var(--border);
    border-radius: 2px;
}

.sidebar::-webkit-scrollbar-thumb:hover {
    background: var(--text-muted);
}

/* Responsive */
@media (max-width: 1024px) {
    .sidebar {
        width: 240px;
    }
}

@media (max-width: 768px) {
    .sidebar {
        transform: translateX(-100%);
        transition: transform 0.3s ease;
    }
    
    .sidebar.open {
        transform: translateX(0);
    }
}
</style>