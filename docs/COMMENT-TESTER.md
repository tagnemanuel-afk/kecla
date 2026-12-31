# Comment tester KECLA (version redesign)

Adresses en ligne :

- Application : https://kecla-mobile-app1.vercel.app (ou https://kecla-mobile-app.vercel.app)
- Serveur : https://kecla-production.up.railway.app — santé : `/api/health` doit répondre « MySQL OK »

Si l'application affiche encore l'ancien écran : recharge complètement la page (Ctrl + Maj + R) ou ferme et rouvre l'application.

---

## 1. Les rôles

| Rôle | Qui | Ce qu'il voit / fait |
|---|---|---|
| Super admin | toi | Liste des dépôts, création des accès administrateurs, suspension. **Ne voit ni le stock ni les ventes.** |
| Administrateur | ta mère, ta tante… | Crée son dépôt à la 1ʳᵉ connexion, voit **uniquement** son dépôt, ajoute caissiers, magasiniers ou un autre administrateur. |
| Magasinier | employé | Produits et entrées/sorties de stock. Pas de caisse. |
| Caissier | employé | Caisse et historique. Ne modifie ni les produits ni le stock. |

---

## 2. Parcours à tester, dans l'ordre

### a) Super admin
1. Connecte-toi avec ton compte super admin.
2. Onglet **Administrateurs** → crée un accès pour un administrateur de test (ex. « Test Maman »).
3. Vérifie que tu vois la liste des dépôts, mais pas leur stock ni leurs ventes.

### b) Administrateur
1. Déconnecte-toi, connecte-toi avec l'accès créé.
2. Écran **« Créer mon dépôt »** : nom, adresse, téléphone.
3. Ajoute 3 ou 4 produits (Nouveau produit), avec un prix et un stock.
4. Onglet **Comptes** : ajoute un **caissier** et un **magasinier**.

### c) Caisse (avec le caissier ou l'administrateur)
1. Ouvre **Caisse**.
   - Sur ordinateur : boissons à gauche, panier à droite, total et « Encaisser » toujours visibles en bas.
   - Sur téléphone : grille de boissons, barre « N articles · total » en bas → « Voir le panier ».
2. Touche une boisson pour l'ajouter ; le badge « ×2 » et le stock restant se mettent à jour.
3. Teste la recherche (sur ordinateur : tape un nom puis **Entrée** ajoute la 1ʳᵉ boisson trouvée) et les filtres par catégorie.
4. Laisse le client vide → la vente part au nom de **« Client comptoir »**.
5. Choisis **Orange Money** ou **MTN MoMo**, puis **Encaisser**.
6. La facture s'ouvre : elle doit afficher le nom du dépôt et **« Payée · Orange Money »**. Teste le PDF.
7. Essaie une remise plus grande que le total → elle doit être refusée.
8. Essaie de vendre plus que le stock → la vente doit être refusée.

### d) Accueil
1. Les 4 indicateurs : **Ventes du jour**, **Valeur du stock**, **Produits en stock**, **Stock faible**.
2. Le graphique **Ventes des 7 derniers jours** : touche ou survole une barre pour voir le montant du jour.
3. **Dernières ventes** : touche une ligne → la facture se rouvre. « Tout voir » → historique.
4. **À réapprovisionner** : un produit sous son seuil doit y apparaître.
5. Avec le **magasinier**, l'accueil ne doit **pas** afficher les ventes.

### e) Séparation des dépôts (le plus important)
1. Crée un 2ᵉ administrateur (« Test Tata ») et son dépôt.
2. Vérifie qu'il ne voit **aucun** produit, vente ni compte du dépôt de « Test Maman ».
3. Avec le caissier : vérifie qu'il ne peut ni ajouter ni modifier un produit.

### f) Sécurité visible
1. Tape 5 fois un mauvais mot de passe sur un compte de test → le compte est bloqué 15 minutes.
2. Change le mot de passe d'un compte → les sessions ouvertes avec l'ancien mot de passe sont déconnectées.
3. Suspends un dépôt depuis le super admin → toute son équipe est déconnectée.

### g) Écran Stock
1. Onglet **Stock** : tous les produits, ruptures et stock faible en premier.
2. Teste la recherche, les filtres par catégorie et « Stock faible » / « Rupture ».
3. Bouton **↓ Entrée** sur un produit : quantité, motif, aperçu « 26 → 38 », puis « Ajouter ». Le stock doit changer.
4. Bouton **↑ Sortie** avec une quantité plus grande que le stock → refusé.
5. Avec le **caissier** : les boutons Entrée / Sortie ne doivent pas apparaître.

### h) Installer l'application
- **Android (Chrome)** ou **ordinateur (Chrome / Edge)** : sous la connexion (ou dans Réglages), carte « Installer l'application » → **Installer**. L'icône KECLA apparaît et l'app s'ouvre en plein écran.
- **iPhone (Safari)** : bouton Partager → « Sur l'écran d'accueil ».
- Coupe le réseau puis ouvre l'app installée : elle doit s'ouvrir (écran de connexion), mais le stock et les ventes demandent internet.

### i) Affichage
- Bascule **Clair / Sombre / Système** (menu de gauche sur ordinateur, Réglages sur téléphone).
- Teste sur téléphone et sur ordinateur (fenêtre large et étroite).

Quand tu as fini, **supprime les comptes et dépôts de test** (ou suspends-les).

---

## 3. Tests automatiques (sur ton PC, jamais sur la production)

```powershell
cd backend
npm test
```

Le test de sécurité complet (52 vérifications : séparation des dépôts, rôles, ventes simultanées,
anti double-vente…) se lance **uniquement** contre un serveur local avec une base MySQL jetable :

```powershell
npm run test:e2e
```

---

## 4. Limites connues

- Testé dans le navigateur (format téléphone et ordinateur), **pas encore sur un vrai téléphone Android/iPhone**.
- Hors ligne : l'app s'ouvre, mais les données (stock, ventes, connexion) ont besoin d'internet.
- `CORS_ORIGINS` est défini sur Railway : seules les deux adresses Vercel peuvent appeler l'API depuis un navigateur. Une nouvelle adresse (domaine perso, aperçu Vercel) devra y être ajoutée.
- Sur le web, la session est gardée dans le navigateur ; « Se déconnecter » n'agit que sur l'appareil (session valable 7 jours côté serveur).
- Écrans pas encore redessinés : historique, comptes, espace super admin. Tests Playwright pas encore écrits.

Le détail de l'audit de sécurité est dans [AUDIT-SECURITE.md](AUDIT-SECURITE.md).

## Prix du catalogue (super admin)

1. Connecté en super admin, ouvrir l'onglet **Prix**.
2. Changer le prix d'un casier (ex. Castel Beer 65cl), puis **Enregistrer**.
3. Dans un dépôt, les produits venus du catalogue qui n'ont pas de prix propre prennent ce prix tout de suite.
4. Côté administrateur : **Ajouter** > Bières ne propose que des casiers (65 cl, 60 cl, 50 cl). Le prix est rempli avec celui du catalogue.
5. Un administrateur peut changer le prix dans la fiche du produit : il devient « prix propre au dépôt » et ne suit plus le catalogue. Le bouton « Revenir au prix du catalogue » le remet.
6. Les prix de départ (9 000 FCFA le casier de 65 cl, etc.) sont indicatifs : à vérifier et fixer par le super admin.
