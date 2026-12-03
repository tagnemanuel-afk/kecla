<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.time.LocalDate, java.time.format.DateTimeFormatter, java.util.Locale" %>
<%
    String topbarUri = request.getRequestURI();
    String topbarCtx = request.getContextPath();
    String topbarPath = topbarUri.substring(topbarCtx.length());
    int topbarSemicolon = topbarPath.indexOf(';');
    if (topbarSemicolon >= 0) {
        topbarPath = topbarPath.substring(0, topbarSemicolon);
    }
    String topbarLabel = "Dépôt";

    if (topbarPath.equals("/dashboard") || topbarPath.equals("/")) {
        topbarLabel = "Tableau de bord";
    } else if (topbarPath.startsWith("/items/lowstock")) {
        topbarLabel = "Stock faible";
    } else if (topbarPath.startsWith("/items/add")) {
        topbarLabel = "Nouveau produit";
    } else if (topbarPath.startsWith("/items/edit")) {
        topbarLabel = "Modifier le produit";
    } else if (topbarPath.startsWith("/items/view")) {
        topbarLabel = "Fiche produit";
    } else if (topbarPath.startsWith("/items")) {
        topbarLabel = "Produits & boissons";
    } else if (topbarPath.startsWith("/categories")) {
        topbarLabel = "Catégories";
    } else if (topbarPath.startsWith("/batches/expiring")) {
        topbarLabel = "Lots expirant bientôt";
    } else if (topbarPath.startsWith("/batches/expired")) {
        topbarLabel = "Lots expirés";
    } else if (topbarPath.startsWith("/batches/analytics")) {
        topbarLabel = "Statistiques des lots";
    } else if (topbarPath.startsWith("/batches/add")) {
        topbarLabel = "Nouveau lot";
    } else if (topbarPath.startsWith("/batches/by-item")) {
        topbarLabel = "Lots par produit";
    } else if (topbarPath.startsWith("/batches/view")) {
        topbarLabel = "Détail du lot";
    } else if (topbarPath.startsWith("/batches/edit")) {
        topbarLabel = "Modifier le lot";
    } else if (topbarPath.startsWith("/batches")) {
        topbarLabel = "Lots & péremption";
    } else if (topbarPath.startsWith("/stock/entries")) {
        topbarLabel = "Entrées de stock";
    } else if (topbarPath.startsWith("/stock/dispatches")) {
        topbarLabel = "Sorties de stock";
    } else if (topbarPath.startsWith("/stock/movements")) {
        topbarLabel = "Mouvements de stock";
    } else if (topbarPath.startsWith("/stock/adjustments")) {
        topbarLabel = "Ajustements de stock";
    } else if (topbarPath.startsWith("/stock")) {
        topbarLabel = "Stock";
    } else if (topbarPath.startsWith("/locations/stock-summary")) {
        topbarLabel = "Résumé du stock";
    } else if (topbarPath.startsWith("/locations")) {
        topbarLabel = "Emplacements";
    } else if (topbarPath.startsWith("/suppliers/analytics")) {
        topbarLabel = "Analytiques fournisseurs";
    } else if (topbarPath.startsWith("/suppliers")) {
        topbarLabel = "Fournisseurs";
    } else if (topbarPath.startsWith("/purchase-orders/create")) {
        topbarLabel = "Nouvel achat";
    } else if (topbarPath.startsWith("/purchase-orders")) {
        topbarLabel = "Commandes d'achat";
    } else if (topbarPath.startsWith("/sales/list")) {
        topbarLabel = "Historique des factures";
    } else if (topbarPath.startsWith("/sales/order/view")) {
        topbarLabel = "Détail de la commande";
    } else if (topbarPath.startsWith("/sales/receipt")) {
        topbarLabel = "Reçu de vente";
    } else if (topbarPath.startsWith("/sales")) {
        topbarLabel = "Caisse & facturation";
    } else if (topbarPath.startsWith("/customers/outstanding")) {
        topbarLabel = "Créances clients";
    } else if (topbarPath.startsWith("/customers")) {
        topbarLabel = "Clients";
    } else if (topbarPath.startsWith("/admin/manage")) {
        topbarLabel = "Administrateurs";
    } else if (topbarPath.startsWith("/admin/profile")) {
        topbarLabel = "Mon profil";
    }

    String topbarName = (String) session.getAttribute("name");
    String topbarRole = (String) session.getAttribute("role");
    String topbarInitial = (topbarName != null && !topbarName.isEmpty())
            ? topbarName.substring(0, 1).toUpperCase()
            : "K";
    if (topbarRole == null || topbarRole.isEmpty()) {
        topbarRole = "Administrateur";
    }

    String topbarToday = LocalDate.now().format(DateTimeFormatter.ofPattern("EEEE d MMMM yyyy", Locale.FRENCH));
    topbarToday = topbarToday.substring(0, 1).toUpperCase() + topbarToday.substring(1);
%>
<style>
    <%@ include file="ui-refresh.css" %>
</style>

<div class="top-bar">
    <div class="top-bar-left">
        <button type="button" class="mobile-menu-btn" onclick="toggleMobileSidebar()" aria-label="Ouvrir le menu" aria-controls="sidebarBackdrop" aria-expanded="false">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                <line x1="3" y1="6" x2="21" y2="6"></line>
                <line x1="3" y1="12" x2="21" y2="12"></line>
                <line x1="3" y1="18" x2="21" y2="18"></line>
            </svg>
        </button>
        <span class="mobile-brand-title">KeclaSARL</span>
        <nav class="breadcrumb" aria-label="Fil d'Ariane">
            <a href="${pageContext.request.contextPath}/dashboard">Dépôt</a>
            <span class="breadcrumb-sep" aria-hidden="true">/</span>
            <span class="breadcrumb-current"><%= topbarLabel %></span>
        </nav>
    </div>

    <div class="top-bar-actions">
        <div class="topbar-date" title="Date du jour">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
                <rect x="3" y="4" width="18" height="17" rx="3"/>
                <path d="M8 2v4M16 2v4M3 10h18"/>
            </svg>
            <span><%= topbarToday %></span>
        </div>

        <div class="user-menu-wrap">
            <button type="button" class="user-menu" id="userMenuBtn" aria-haspopup="true" aria-expanded="false" aria-controls="userDropdown">
                <span class="user-avatar" aria-hidden="true"><%= topbarInitial %></span>
                <span class="user-info">
                    <span class="user-name"><%= topbarName != null && !topbarName.isEmpty() ? topbarName : "Utilisateur" %></span>
                    <span class="user-role"><%= topbarRole %></span>
                </span>
                <svg class="user-chevron" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                    <path d="M6 9l6 6 6-6"/>
                </svg>
            </button>

            <div class="user-dropdown" id="userDropdown" role="menu" aria-labelledby="userMenuBtn">
                <div class="dropdown-header">
                    <span class="dropdown-name"><%= topbarName != null && !topbarName.isEmpty() ? topbarName : "Utilisateur" %></span>
                    <span class="dropdown-role"><%= topbarRole %></span>
                </div>
                <a href="${pageContext.request.contextPath}/admin/profile" role="menuitem">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                        <circle cx="12" cy="8" r="4"/>
                        <path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/>
                    </svg>
                    Mon profil
                </a>
                <a href="${pageContext.request.contextPath}/admin/manage" role="menuitem">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                        <circle cx="9" cy="7" r="4"/>
                        <path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>
                    </svg>
                    Administrateurs
                </a>
                <div class="dropdown-divider" role="separator"></div>
                <a href="${pageContext.request.contextPath}/logout" class="dropdown-danger" role="menuitem">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                        <path d="M16 17l5-5-5-5M21 12H9"/>
                    </svg>
                    Déconnexion
                </a>
            </div>
        </div>
    </div>
</div>

<style>
    .top-bar {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 16px;
        margin-bottom: 26px;
    }

    .top-bar-left {
        display: flex;
        align-items: center;
        gap: 12px;
        min-width: 0;
    }

    .mobile-menu-btn {
        display: none;
        align-items: center;
        justify-content: center;
        width: 40px;
        height: 40px;
        padding: 0;
        flex-shrink: 0;
        color: var(--text);
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius);
        cursor: pointer;
    }

    .mobile-menu-btn:hover {
        border-color: var(--border-strong);
    }

    .mobile-brand-title {
        display: none;
        font-size: 14px;
        font-weight: 700;
        color: var(--text);
        white-space: nowrap;
    }

    .breadcrumb {
        display: flex;
        align-items: center;
        gap: 8px;
        min-width: 0;
        font-size: 12.5px;
        line-height: 1;
        color: var(--text-muted);
    }

    .breadcrumb a {
        font-weight: 500;
        color: var(--text-muted);
        text-decoration: none;
        white-space: nowrap;
    }

    .breadcrumb a:hover {
        color: var(--primary);
    }

    .breadcrumb-sep {
        color: #C4CCC9;
    }

    .breadcrumb-current {
        min-width: 0;
        font-weight: 600;
        color: var(--text);
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .top-bar-actions {
        display: flex;
        align-items: center;
        gap: 10px;
        flex-shrink: 0;
    }

    .topbar-date {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        height: 36px;
        padding: 0 11px;
        font-size: 12px;
        font-weight: 500;
        color: var(--text-muted);
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius);
        white-space: nowrap;
    }

    .topbar-date svg {
        color: var(--text-subtle);
    }

    .user-menu-wrap {
        position: relative;
    }

    .user-menu {
        display: flex;
        align-items: center;
        gap: 9px;
        height: 44px;
        padding: 4px 8px 4px 4px;
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius);
        cursor: pointer;
        transition: border-color 0.16s var(--ease), box-shadow 0.16s var(--ease);
    }

    .user-menu:hover {
        border-color: var(--border-strong);
        box-shadow: var(--shadow-xs);
    }

    .user-avatar {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 34px;
        height: 34px;
        flex-shrink: 0;
        font-size: 13px;
        font-weight: 700;
        color: var(--primary);
        background: rgba(36, 91, 88, 0.1);
        border-radius: 8px;
    }

    .user-info {
        display: flex;
        flex-direction: column;
        align-items: flex-start;
        min-width: 0;
        line-height: 1.25;
    }

    .user-name {
        max-width: 140px;
        overflow: hidden;
        text-overflow: ellipsis;
        white-space: nowrap;
        font-size: 12.5px;
        font-weight: 600;
        color: var(--text);
    }

    .user-role {
        font-size: 10.5px;
        color: var(--text-muted);
    }

    .user-chevron {
        color: var(--text-subtle);
        transition: transform 0.16s var(--ease);
    }

    .user-menu[aria-expanded="true"] .user-chevron {
        transform: rotate(180deg);
    }

    .user-dropdown {
        position: absolute;
        top: calc(100% + 8px);
        right: 0;
        z-index: 60;
        display: none;
        min-width: 224px;
        padding: 6px;
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: 12px;
        box-shadow: var(--shadow-lg);
    }

    .user-dropdown.open {
        display: block;
    }

    .dropdown-header {
        display: flex;
        flex-direction: column;
        padding: 8px 10px 10px;
        margin-bottom: 2px;
        border-bottom: 1px solid var(--border);
    }

    .dropdown-name {
        font-size: 13px;
        font-weight: 600;
        color: var(--text);
    }

    .dropdown-role {
        font-size: 11px;
        color: var(--text-muted);
    }

    .user-dropdown a {
        display: flex;
        align-items: center;
        gap: 9px;
        padding: 9px 10px;
        font-size: 13px;
        font-weight: 500;
        color: var(--text);
        text-decoration: none;
        border-radius: 8px;
    }

    .user-dropdown a:hover {
        background: var(--surface-muted);
        color: var(--primary);
    }

    .dropdown-divider {
        height: 1px;
        margin: 5px 6px;
        background: var(--border);
    }

    .user-dropdown .dropdown-danger {
        color: var(--error);
    }

    .user-dropdown .dropdown-danger:hover {
        background: rgba(192, 57, 43, 0.07);
        color: var(--error);
    }

    @media (max-width: 1100px) {
        .topbar-date {
            display: none;
        }
    }

    @media (max-width: 768px) {
        .top-bar {
            margin-bottom: 18px;
        }

        .mobile-menu-btn {
            display: inline-flex;
        }

        .mobile-brand-title {
            display: inline;
        }

        .breadcrumb {
            display: none;
        }

        .user-name {
            max-width: 96px;
        }
    }

    @media (max-width: 460px) {
        .user-info,
        .user-chevron {
            display: none;
        }

        .user-menu {
            padding: 4px;
        }
    }
</style>

<script>
    (function () {
        window.toggleMobileSidebar = function (force) {
            var sidebar = document.querySelector('.sidebar');
            var backdrop = document.getElementById('sidebarBackdrop');
            var trigger = document.querySelector('.mobile-menu-btn');
            if (!sidebar) return;

            var shouldOpen = typeof force === 'boolean' ? force : !sidebar.classList.contains('open');
            sidebar.classList.toggle('open', shouldOpen);
            if (backdrop) backdrop.classList.toggle('open', shouldOpen);
            if (trigger) trigger.setAttribute('aria-expanded', shouldOpen ? 'true' : 'false');
            if (window.innerWidth <= 768) {
                document.body.style.overflow = shouldOpen ? 'hidden' : '';
            }
        };

        var menuBtn = document.getElementById('userMenuBtn');
        var dropdown = document.getElementById('userDropdown');

        function closeUserMenu() {
            if (!menuBtn || !dropdown) return;
            dropdown.classList.remove('open');
            menuBtn.setAttribute('aria-expanded', 'false');
        }

        if (menuBtn && dropdown) {
            menuBtn.addEventListener('click', function (event) {
                event.stopPropagation();
                var isOpen = dropdown.classList.toggle('open');
                menuBtn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
            });

            document.addEventListener('click', function (event) {
                if (!dropdown.contains(event.target) && event.target !== menuBtn) {
                    closeUserMenu();
                }
            });

            document.addEventListener('keydown', function (event) {
                if (event.key === 'Escape') {
                    closeUserMenu();
                }
            });
        }

        window.addEventListener('resize', function () {
            if (window.innerWidth > 768) {
                document.body.style.overflow = '';
            }
        });

        var ctx = '${pageContext.request.contextPath}';
        if (!document.querySelector('link[rel="manifest"]')) {
            var manifest = document.createElement('link');
            manifest.rel = 'manifest';
            manifest.href = ctx + '/manifest.json';
            document.head.appendChild(manifest);
        }
        if (!document.querySelector('meta[name="theme-color"]')) {
            var theme = document.createElement('meta');
            theme.name = 'theme-color';
            theme.content = '#245B58';
            document.head.appendChild(theme);
        }
        if ('serviceWorker' in navigator) {
            navigator.serviceWorker.register(ctx + '/sw.js').catch(function () {});
        }
    })();
</script>
