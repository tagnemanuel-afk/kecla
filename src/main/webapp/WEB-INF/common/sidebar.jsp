<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div id="sidebarBackdrop" class="sidebar-backdrop" onclick="toggleMobileSidebar(false)"></div>
<aside class="sidebar" aria-label="Navigation principale">
    <div class="sidebar-header">
        <a class="sidebar-brand-link" href="${pageContext.request.contextPath}/dashboard" aria-label="KeclaSARL — Tableau de bord">
            <span class="sidebar-logo" aria-hidden="true">
                <svg width="22" height="22" viewBox="0 0 32 32" fill="none">
                    <path d="M16 2L2 10L16 18L30 10L16 2Z" fill="currentColor"/>
                    <path d="M2 10V22L16 30L30 22V10L16 18L2 10Z" fill="currentColor" fill-opacity="0.65"/>
                    <path d="M16 18V30" stroke="currentColor" stroke-width="2"/>
                </svg>
            </span>
            <span class="sidebar-brand">
                <span class="brand-name">KeclaSARL</span>
                <span class="brand-sub">Dépôt de Boissons · Jouvence</span>
            </span>
        </a>
        <button type="button" class="sidebar-close" onclick="toggleMobileSidebar(false)" aria-label="Fermer le menu">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <path d="M18 6L6 18M6 6l12 12"/>
            </svg>
        </button>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-section">
            <div class="nav-section-title">Vue d'ensemble</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/dashboard" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M3 3H8V10H3V3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                                <path d="M3 14H8V17H3V14Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                                <path d="M12 3H17V8H12V3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                                <path d="M12 12H17V17H12V12Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                            </svg>
                        </span>
                        <span>Tableau de bord</span>
                    </a>
                </li>
            </ul>
        </div>

        <div class="nav-section">
            <div class="nav-section-title">Magasin &amp; Boissons</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/categories" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M3 6L10 10L17 6M10 18V10" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <path d="M3 14V6L10 10L17 6V14L10 18L3 14Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                            </svg>
                        </span>
                        <span>Catégories</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/items" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <rect x="3" y="5" width="14" height="12" rx="2" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M7 3C7 2.44772 7.44772 2 8 2H12C12.5523 2 13 2.44772 13 3V5H7V3Z" stroke="currentColor" stroke-width="1.5"/>
                                <circle cx="10" cy="11" r="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Produits &amp; boissons</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/items/lowstock" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M10 5V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Stock faible</span>
                    </a>
                </li>
            </ul>
        </div>

        <div class="nav-section">
            <div class="nav-section-title">Lots &amp; Péremption</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M6 5H14M6 9H14M6 13H11" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Tous les lots</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/add" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M10 4V16M4 10H16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Nouveau lot</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/expiring" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M10 5V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Expire bientôt</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/expired" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M6 6L14 14M14 6L6 14" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span>Lots expirés</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/batches/analytics" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M4 15L8 9L12 11L16 5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Statistiques lots</span>
                    </a>
                </li>
            </ul>
        </div>

        <div class="nav-section">
            <div class="nav-section-title">Opérations Stock</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/entries" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M5 8L10 5L15 8V13L10 16L5 13V8Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                                <path d="M10 5V16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span>Entrées de stock</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/dispatches" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M4 12L10 16L16 12M10 4V16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                        </span>
                        <span>Sorties de stock</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/movements" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M4 8H16M16 8L12 4M16 8L12 12" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <path d="M16 12H4M4 12L8 16M4 12L8 8" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>
                        </span>
                        <span>Mouvements</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/stock/adjustments" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M10 4V16M4 10H16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Ajustements</span>
                    </a>
                </li>
            </ul>
        </div>

        <div class="nav-section">
            <div class="nav-section-title">Emplacements</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/locations" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M15 8C15 11.866 10 17 10 17C10 17 5 11.866 5 8C5 4.13401 7.23858 2 10 2C12.7614 2 15 4.13401 15 8Z" stroke="currentColor" stroke-width="1.5"/>
                                <circle cx="10" cy="8" r="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Zones du dépôt</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/locations/stock-summary" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M6 8H14M6 12H11" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Résumé du stock</span>
                    </a>
                </li>
            </ul>
        </div>

        <div class="nav-section">
            <div class="nav-section-title">Fournisseurs &amp; Achats</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/suppliers" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M16 8C16 11.3137 13.3137 14 10 14C6.68629 14 4 11.3137 4 8C4 4.68629 6.68629 2 10 2C13.3137 2 16 4.68629 16 8Z" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M3 17C3 14.2386 5.23858 12 8 12H12C14.7614 12 17 14.2386 17 17" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Fournisseurs</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/purchase-orders" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M4 6H16M6 10H14M8 14H12" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Commandes d'achat</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/purchase-orders/create" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M10 4V16M4 10H16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Nouvel achat</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/suppliers/analytics" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M4 15L8 9L12 11L16 5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Analytiques fournisseurs</span>
                    </a>
                </li>
            </ul>
        </div>

        <div class="nav-section">
            <div class="nav-section-title">Ventes &amp; Facturation</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/sales" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M4 7L7 4H13L16 7V15L13 18H7L4 15V7Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
                                <circle cx="10" cy="11" r="2" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M10 7V9" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                            </svg>
                        </span>
                        <span>Caisse &amp; facturation</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/sales/list" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M6 5H14M6 9H14M6 13H11" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                                <rect x="3" y="3" width="14" height="14" rx="2" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Historique factures</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/customers" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M14 7C14 9.20914 12.2091 11 10 11C7.79086 11 6 9.20914 6 7C6 4.79086 7.79086 3 10 3C12.2091 3 14 4.79086 14 7Z" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M17 16C17 13.2386 14.7614 11 12 11H8C5.23858 11 3 13.2386 3 16" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Clients</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/customers/outstanding" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M10 6V10L13 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <circle cx="10" cy="10" r="8" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Créances clients</span>
                    </a>
                </li>
            </ul>
        </div>

        <div class="nav-section">
            <div class="nav-section-title">Administration</div>
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/admin/manage" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <path d="M16 7C16 9.76142 13.7614 12 11 12C8.23858 12 6 9.76142 6 7C6 4.23858 8.23858 2 11 2C13.7614 2 16 4.23858 16 7Z" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M3 17C3 14.2386 5.23858 12 8 12H14C16.7614 12 19 14.2386 19 17" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Administrateurs</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="${pageContext.request.contextPath}/admin/profile" class="nav-link">
                        <span class="nav-icon" aria-hidden="true">
                            <svg viewBox="0 0 20 20" fill="none">
                                <circle cx="10" cy="7" r="3" stroke="currentColor" stroke-width="1.5"/>
                                <path d="M17 17C17 13.134 13.866 10 10 10C6.13401 10 3 13.134 3 17" stroke="currentColor" stroke-width="1.5"/>
                            </svg>
                        </span>
                        <span>Mon profil</span>
                    </a>
                </li>
            </ul>
        </div>
    </nav>

    <div class="sidebar-footer">
        <a class="sidebar-user" href="${pageContext.request.contextPath}/admin/profile" title="Mon profil">
            <span class="sidebar-user-avatar" aria-hidden="true">
                <%
                    String sidebarName = (String) session.getAttribute("name");
                    if (sidebarName != null && !sidebarName.isEmpty()) {
                        out.print(sidebarName.substring(0, 1).toUpperCase());
                    } else {
                        out.print("K");
                    }
                %>
            </span>
            <span class="sidebar-user-info">
                <span class="sidebar-user-name">
                    <%
                        if (sidebarName != null && !sidebarName.isEmpty()) {
                            out.print(sidebarName);
                        } else {
                            out.print("Utilisateur");
                        }
                    %>
                </span>
                <span class="sidebar-user-role">
                    <%
                        String sidebarRole = (String) session.getAttribute("role");
                        out.print(sidebarRole != null && !sidebarRole.isEmpty() ? sidebarRole : "Administrateur");
                    %>
                </span>
            </span>
        </a>
        <a class="sidebar-logout" href="${pageContext.request.contextPath}/logout" title="Déconnexion" aria-label="Déconnexion">
            <svg width="17" height="17" viewBox="0 0 20 20" fill="none" aria-hidden="true">
                <path d="M7 7L3 10L7 13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                <path d="M3 10H13" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                <path d="M13 4V16" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
            </svg>
        </a>
    </div>
</aside>

<style>
    .sidebar {
        position: fixed;
        top: 0;
        left: 0;
        bottom: 0;
        z-index: 100;
        display: flex;
        flex-direction: column;
        width: var(--sidebar-width, 264px);
        height: 100vh;
        background: var(--surface, #FFFFFF);
        border-right: 1px solid var(--border, #E3E7E5);
    }

    .sidebar-header {
        display: flex;
        align-items: center;
        gap: 10px;
        padding: 20px 18px;
        border-bottom: 1px solid var(--border, #E3E7E5);
        flex-shrink: 0;
    }

    .sidebar-brand-link {
        display: flex;
        align-items: center;
        gap: 11px;
        min-width: 0;
        text-decoration: none;
        color: inherit;
        border-radius: 8px;
    }

    .sidebar-brand-link:hover {
        color: inherit;
    }

    .sidebar-logo {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 38px;
        height: 38px;
        flex-shrink: 0;
        color: #FFFFFF;
        background: var(--primary, #245B58);
        border-radius: 10px;
        box-shadow: 0 2px 6px rgba(36, 91, 88, 0.22);
    }

    .sidebar-brand {
        display: flex;
        flex-direction: column;
        min-width: 0;
    }

    .sidebar-brand .brand-name {
        font-family: var(--font-display, 'Crimson Pro', serif);
        font-size: 18px;
        font-weight: 600;
        line-height: 1.2;
        color: var(--text, #182220);
        letter-spacing: 0.01em;
    }

    .sidebar-brand .brand-sub {
        margin-top: 2px;
        font-size: 10.5px;
        font-weight: 500;
        line-height: 1.3;
        color: var(--text-muted, #66736F);
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .sidebar-close {
        display: none;
        align-items: center;
        justify-content: center;
        width: 32px;
        height: 32px;
        margin-left: auto;
        padding: 0;
        color: var(--text-muted, #66736F);
        background: transparent;
        border: 1px solid transparent;
        border-radius: 8px;
        cursor: pointer;
    }

    .sidebar-close:hover {
        background: var(--surface-muted, #F8FAF9);
        color: var(--text, #182220);
    }

    .sidebar-nav {
        flex: 1;
        overflow-y: auto;
        overflow-x: hidden;
        padding: 8px 12px 18px;
    }

    .nav-section {
        padding: 12px 0 2px;
    }

    .nav-section-title {
        padding: 0 10px 6px;
        font-size: 10px;
        font-weight: 700;
        letter-spacing: 0.09em;
        text-transform: uppercase;
        color: var(--text-subtle, #8A9692);
    }

    .nav-menu {
        display: flex;
        flex-direction: column;
        gap: 2px;
        list-style: none;
        margin: 0;
        padding: 0;
    }

    .nav-item {
        margin: 0;
    }

    .nav-link {
        position: relative;
        display: flex;
        align-items: center;
        gap: 10px;
        padding: 9px 10px;
        font-size: 13px;
        font-weight: 500;
        line-height: 1.35;
        color: #4F5C58;
        text-decoration: none;
        border-radius: 8px;
        transition: background-color 0.16s var(--ease, ease), color 0.16s var(--ease, ease);
    }

    .nav-link:hover {
        background: #F3F6F5;
        color: var(--primary, #245B58);
    }

    .nav-link:hover .nav-icon {
        color: var(--primary, #245B58);
    }

    .nav-link.active {
        background: rgba(36, 91, 88, 0.08);
        color: var(--primary, #245B58);
        font-weight: 600;
    }

    .nav-link.active .nav-icon {
        color: var(--primary, #245B58);
    }

    .nav-link.active::before {
        content: '';
        position: absolute;
        top: 8px;
        bottom: 8px;
        left: 0;
        width: 3px;
        border-radius: 3px;
        background: var(--primary, #245B58);
    }

    .nav-icon {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 18px;
        height: 18px;
        flex-shrink: 0;
        color: #7C8985;
        transition: color 0.16s var(--ease, ease);
    }

    .nav-icon svg {
        width: 18px;
        height: 18px;
    }

    .sidebar-footer {
        display: flex;
        align-items: center;
        gap: 6px;
        padding: 10px;
        border-top: 1px solid var(--border, #E3E7E5);
        background: var(--surface, #FFFFFF);
        flex-shrink: 0;
    }

    .sidebar-user {
        display: flex;
        align-items: center;
        gap: 9px;
        flex: 1;
        min-width: 0;
        padding: 7px 8px;
        text-decoration: none;
        color: inherit;
        border-radius: 9px;
        transition: background-color 0.16s var(--ease, ease);
    }

    .sidebar-user:hover {
        background: var(--surface-muted, #F8FAF9);
        color: inherit;
    }

    .sidebar-user-avatar {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 31px;
        height: 31px;
        flex-shrink: 0;
        font-size: 12px;
        font-weight: 700;
        color: var(--primary, #245B58);
        background: rgba(36, 91, 88, 0.1);
        border-radius: 8px;
    }

    .sidebar-user-info {
        display: flex;
        flex-direction: column;
        min-width: 0;
    }

    .sidebar-user-name {
        font-size: 12.5px;
        font-weight: 600;
        line-height: 1.3;
        color: var(--text, #182220);
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .sidebar-user-role {
        font-size: 10.5px;
        line-height: 1.3;
        color: var(--text-muted, #66736F);
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .sidebar-logout {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 32px;
        height: 32px;
        flex-shrink: 0;
        color: var(--text-muted, #66736F);
        border-radius: 8px;
        text-decoration: none;
        transition: background-color 0.16s var(--ease, ease), color 0.16s var(--ease, ease);
    }

    .sidebar-logout:hover {
        background: rgba(192, 57, 43, 0.08);
        color: var(--error, #C0392B);
    }

    .sidebar-nav::-webkit-scrollbar {
        width: 4px;
    }

    .sidebar-nav::-webkit-scrollbar-thumb {
        background: var(--border-strong, #D2D9D6);
        border-radius: 4px;
    }

    .sidebar-backdrop {
        display: none;
        position: fixed;
        inset: 0;
        z-index: 99;
        background: rgba(12, 24, 21, 0.45);
        backdrop-filter: blur(2px);
    }

    .sidebar-backdrop.open {
        display: block;
    }

    @media (max-width: 1024px) and (min-width: 769px) {
        .sidebar {
            width: 240px;
        }
    }

    @media (max-width: 768px) {
        .sidebar {
            width: 280px;
            max-width: 86vw;
            transform: translateX(-100%);
            box-shadow: none;
            transition: transform 0.28s var(--ease, ease), box-shadow 0.28s var(--ease, ease);
        }

        .sidebar.open {
            transform: translateX(0);
            box-shadow: 0 18px 48px rgba(0, 0, 0, 0.18);
        }

        .sidebar-close {
            display: inline-flex;
        }
    }

    @media (prefers-reduced-motion: reduce) {
        .sidebar {
            transition: none;
        }
    }
</style>

<script>
    (function () {
        function normalize(path) {
            if (!path) return '/';
            path = path.split(';')[0];
            return path.replace(/\/+$/, '') || '/';
        }

        function markActiveNav() {
            var current = normalize(window.location.pathname);
            var links = document.querySelectorAll('.sidebar-nav .nav-link[href]');
            var best = null;
            var bestLength = -1;

            links.forEach(function (link) {
                var url;
                try {
                    url = new URL(link.getAttribute('href'), window.location.href);
                } catch (e) {
                    return;
                }
                var target = normalize(url.pathname);
                var matches = current === target || current.indexOf(target + '/') === 0;
                if (matches && target.length > bestLength) {
                    best = link;
                    bestLength = target.length;
                }
            });

            if (best) {
                best.classList.add('active');
                best.setAttribute('aria-current', 'page');
            }
        }

        function closeSidebarOnNavigation() {
            if (window.innerWidth > 768) return;
            window.setTimeout(function () {
                if (typeof window.toggleMobileSidebar === 'function') {
                    window.toggleMobileSidebar(false);
                }
            }, 0);
        }

        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', markActiveNav);
        } else {
            markActiveNav();
        }

        document.querySelectorAll('.sidebar-nav .nav-link').forEach(function (link) {
            link.addEventListener('click', closeSidebarOnNavigation);
        });
    })();
</script>
