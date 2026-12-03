<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#245B58">
    <link rel="manifest" href="${pageContext.request.contextPath}/manifest.json">
    <title>Créer un compte — KeclaSARL Yaoundé Jouvence</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../../common/auth.css" %>
    </style>
</head>
<body class="auth-page">
    <div class="auth-shell">
        <aside class="auth-aside">
            <a class="auth-brand" href="${pageContext.request.contextPath}/login" aria-label="KeclaSARL">
                <span class="auth-brand-logo" aria-hidden="true">
                    <svg width="24" height="24" viewBox="0 0 32 32" fill="none">
                        <path d="M16 2L2 10L16 18L30 10L16 2Z" fill="currentColor"/>
                        <path d="M2 10V22L16 30L30 22V10L16 18L2 10Z" fill="currentColor" fill-opacity="0.65"/>
                        <path d="M16 18V30" stroke="currentColor" stroke-width="2"/>
                    </svg>
                </span>
                <span class="auth-brand-text">
                    <span class="auth-brand-name">KeclaSARL</span>
                    <span class="auth-brand-sub">Dépôt de Boissons · Yaoundé, Jouvence</span>
                </span>
            </a>

            <div class="auth-aside-content">
                <span class="auth-eyebrow">Nouveau compte</span>
                <h1>Rejoignez la gestion de votre dépôt.</h1>
                <p>
                    Créez un accès administrateur pour collaborer sur le suivi du stock,
                    des achats, des ventes et de la facturation.
                </p>
                <ul class="auth-points">
                    <li>
                        <svg width="16" height="16" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M4 10.5L8 14.5L16 5.5"/>
                        </svg>
                        Un espace de travail partagé et sécurisé
                    </li>
                    <li>
                        <svg width="16" height="16" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M4 10.5L8 14.5L16 5.5"/>
                        </svg>
                        Accès aux stocks, lots et mouvements
                    </li>
                    <li>
                        <svg width="16" height="16" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M4 10.5L8 14.5L16 5.5"/>
                        </svg>
                        Suivi des clients et des créances
                    </li>
                </ul>
            </div>

            <div class="auth-aside-footer">© 2026 KeclaSARL · Yaoundé, Jouvence</div>
        </aside>

        <main class="auth-main">
            <section class="auth-card" aria-labelledby="registerTitle">
                <div class="auth-card-head">
                    <span class="auth-logo" aria-hidden="true">
                        <svg width="22" height="22" viewBox="0 0 32 32" fill="none">
                            <path d="M16 2L2 10L16 18L30 10L16 2Z" fill="currentColor"/>
                            <path d="M2 10V22L16 30L30 22V10L16 18L2 10Z" fill="currentColor" fill-opacity="0.65"/>
                            <path d="M16 18V30" stroke="currentColor" stroke-width="2"/>
                        </svg>
                    </span>
                    <h2 id="registerTitle">Créer un compte</h2>
                    <p>Renseignez les informations de l'administrateur.</p>
                </div>

                <% if (request.getAttribute("error") != null) { %>
                    <div class="auth-alert" role="alert">
                        <svg width="16" height="16" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                            <circle cx="10" cy="10" r="8"/>
                            <path d="M10 6V11M10 14H10.01"/>
                        </svg>
                        <span><%= request.getAttribute("error") %></span>
                    </div>
                <% } %>

                <form method="post" action="${pageContext.request.contextPath}/register" id="registerForm">
                    <div class="auth-field">
                        <label for="name" class="auth-label">Nom complet</label>
                        <div class="auth-input-wrap">
                            <input
                                type="text"
                                id="name"
                                name="name"
                                class="auth-input"
                                placeholder="Ex. Jean Mbarga"
                                value="<%= request.getAttribute("name") != null ? request.getAttribute("name") : "" %>"
                                autocomplete="name"
                                required
                            >
                        </div>
                    </div>

                    <div class="auth-field">
                        <label for="userID" class="auth-label">Identifiant de connexion</label>
                        <div class="auth-input-wrap">
                            <input
                                type="text"
                                id="userID"
                                name="userID"
                                class="auth-input"
                                placeholder="Ex. kecla_admin"
                                value="<%= request.getAttribute("userID") != null ? request.getAttribute("userID") : "" %>"
                                autocomplete="username"
                                required
                            >
                        </div>
                    </div>

                    <div class="auth-field">
                        <label for="email" class="auth-label">Adresse email</label>
                        <div class="auth-input-wrap">
                            <input
                                type="email"
                                id="email"
                                name="email"
                                class="auth-input"
                                placeholder="Ex. contact@keclasarl.cm"
                                value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>"
                                autocomplete="email"
                                required
                            >
                        </div>
                    </div>

                    <div class="auth-field">
                        <label for="password" class="auth-label">Mot de passe</label>
                        <div class="auth-input-wrap">
                            <input
                                type="password"
                                id="password"
                                name="password"
                                class="auth-input has-toggle"
                                placeholder="6 caractères minimum"
                                autocomplete="new-password"
                                minlength="6"
                                required
                            >
                            <button type="button" class="auth-toggle" data-toggle-password="password" aria-label="Afficher le mot de passe" aria-pressed="false">
                                <svg class="icon-eye" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                    <path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12Z"/>
                                    <circle cx="12" cy="12" r="3"/>
                                </svg>
                                <svg class="icon-eye-off" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
                                    <path d="M3 3l18 18"/>
                                    <path d="M10.6 5.2A10.9 10.9 0 0 1 12 5c6.4 0 10 7 10 7a18.6 18.6 0 0 1-3.2 4.2M6.3 6.3C3.6 8.1 2 12 2 12s3.6 7 10 7a10.8 10.8 0 0 0 4.6-1"/>
                                    <path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/>
                                </svg>
                            </button>
                        </div>
                        <p class="auth-hint">Utilisez au moins 6 caractères.</p>
                    </div>

                    <div class="auth-field">
                        <label for="confirmPassword" class="auth-label">Confirmer le mot de passe</label>
                        <div class="auth-input-wrap">
                            <input
                                type="password"
                                id="confirmPassword"
                                name="confirmPassword"
                                class="auth-input has-toggle"
                                placeholder="Répétez le mot de passe"
                                autocomplete="new-password"
                                minlength="6"
                                required
                            >
                            <button type="button" class="auth-toggle" data-toggle-password="confirmPassword" aria-label="Afficher le mot de passe" aria-pressed="false">
                                <svg class="icon-eye" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                                    <path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12Z"/>
                                    <circle cx="12" cy="12" r="3"/>
                                </svg>
                                <svg class="icon-eye-off" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
                                    <path d="M3 3l18 18"/>
                                    <path d="M10.6 5.2A10.9 10.9 0 0 1 12 5c6.4 0 10 7 10 7a18.6 18.6 0 0 1-3.2 4.2M6.3 6.3C3.6 8.1 2 12 2 12s3.6 7 10 7a10.8 10.8 0 0 0 4.6-1"/>
                                    <path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/>
                                </svg>
                            </button>
                        </div>
                    </div>

                    <button type="submit" class="auth-submit">
                        Créer mon compte
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M5 12h14M13 6l6 6-6 6"/>
                        </svg>
                    </button>
                </form>

                <div class="auth-foot">
                    Déjà un compte ? <a href="${pageContext.request.contextPath}/login">Se connecter</a>
                </div>
            </section>

            <p class="auth-legal">En créant un compte, vous confirmez être autorisé à gérer ce dépôt.</p>
        </main>
    </div>

    <script>
        document.querySelectorAll('[data-toggle-password]').forEach(function (btn) {
            var input = document.getElementById(btn.getAttribute('data-toggle-password'));
            if (!input) return;
            btn.addEventListener('click', function () {
                var show = input.type === 'password';
                input.type = show ? 'text' : 'password';
                btn.setAttribute('aria-pressed', show ? 'true' : 'false');
                btn.setAttribute('aria-label', show ? 'Masquer le mot de passe' : 'Afficher le mot de passe');
                input.focus();
            });
        });

        (function () {
            var form = document.getElementById('registerForm');
            var password = document.getElementById('password');
            var confirm = document.getElementById('confirmPassword');
            if (!form || !password || !confirm) return;

            function validateMatch() {
                confirm.setCustomValidity(
                    confirm.value && password.value !== confirm.value
                        ? 'Les mots de passe ne correspondent pas.'
                        : ''
                );
            }

            password.addEventListener('input', validateMatch);
            confirm.addEventListener('input', validateMatch);
            form.addEventListener('submit', function (event) {
                validateMatch();
                if (!form.checkValidity()) {
                    event.preventDefault();
                    form.reportValidity();
                }
            });
        })();
    </script>
</body>
</html>
