# KECLA — Analyse du projet et audit de sécurité (phases 1 et 5)

Branche : `redesign/kecla-premium` (rien de commité, rien de poussé, rien déployé).
Tous les tests ont tourné sur une base MySQL locale jetable (`kecla_redesign_test`), jamais sur la production.

## 1. Le projet en bref

| Partie | Technique |
|---|---|
| Serveur | Node 22, Express 4, MySQL 8 (`mysql2`, requêtes paramétrées), JWT, bcrypt (coût 10) |
| App | Expo 54 / React Native, publiée aussi en web (React Native Web) sur Vercel |
| Données | Admin (comptes), Location (dépôts), Item, Batch, Stock, StockMovement, Category, Customer, SalesOrder, SalesOrderItem, Invoice, AuditLog (nouveau) |
| Rôles | SUPER_ADMIN (accès et dépôts), ADMIN (son dépôt), MAGASINIER (produits et stock), CAISSIER (caisse) |

Choix confirmés : on garde les dépôts séparés (pas de sélecteur ni de transferts), et le redesign reste en React Native, sans Tailwind, shadcn ni Framer Motion, qui ne fonctionnent pas dans Expo natif.

### Dette technique et faiblesses d'interface

- `App.js` fait environ 1 000 lignes : il gère à la fois l'état de la caisse, du stock, des comptes et la navigation. Il faut le découper avant de refaire les écrans.
- Le thème (`src/theme`) existe, mais beaucoup de couleurs et de tailles sont écrites en dur dans les écrans.
- La caisse est le même écran sur bureau et sur téléphone ; il n'y a pas de mise en page à deux colonnes sur grand écran.
- Il n'y a pas d'écran de chargement par squelette, et les états vides varient d'un écran à l'autre.
- Les icônes viennent de `@expo/vector-icons` (Ionicons) ; elles peuvent être remplacées par Lucide (`lucide-react-native`).
- Il n'y a pas de tests côté app ni de tests de bout en bout.

## 2. Ce qui était déjà correct

- Toutes les requêtes SQL sont paramétrées : aucune injection SQL possible.
- Les mots de passe sont hachés avec bcrypt, et le hachage n'est jamais renvoyé.
- Les droits sont vérifiés par le serveur sur chaque route (`requireDepot`, `requireAdmin`), pas seulement par l'app.
- Chaque requête est limitée au dépôt de la personne connectée : les 68 vérifications précédentes et les 52 d'aujourd'hui le confirment.
- Les prix et les totaux des ventes sont recalculés par le serveur à partir de la base. Les prix envoyés par l'app sont ignorés.
- Une vente et la mise à jour du stock passent dans une seule transaction, avec verrouillage des lignes (`FOR UPDATE`).
- La facture PDF échappe le texte saisi (`escapeHtml`).
- Le secret JWT doit faire au moins 32 caractères en production.
- Les erreurs renvoient un message court, sans trace technique.
- L'app mobile garde la session dans un stockage chiffré (SecureStore).

## 3. Failles corrigées dans cette branche

| # | Gravité | Problème | Correction |
|---|---|---|---|
| 1 | **Critique** | Sur une base vide (la production en ce moment), **la première personne qui ouvre l'app devient super admin**. | En production, la création du premier compte exige `SETUP_CODE`, un code d'au moins 12 caractères défini sur Railway. L'écran « Première installation » demande ce code. |
| 2 | Élevée | Une vente pouvait être enregistrée deux fois (double clic, réseau qui coupe puis revient). | Chaque encaissement envoie une clé unique (`Idempotency-Key`), et la base refuse les doublons (index unique). Test : 6 envois simultanés de la même vente donnent 1 seule facture. |
| 3 | Élevée | Après un changement de mot de passe, les anciennes sessions restaient valables 7 jours. | Une colonne `tokensValidAfter` est ajoutée : changer un mot de passe coupe les sessions déjà ouvertes. |
| 4 | Moyenne | La limite par adresse IP ne protégeait pas un compte visé depuis plusieurs adresses. | Un identifiant est bloqué 15 minutes après 5 échecs. La réponse prend le même temps, que l'identifiant existe ou non. |
| 5 | Moyenne | Il n'y avait aucune trace des actions sensibles. | Nouvelle table `AuditLog` : connexions, échecs, comptes, dépôts, produits, entrées et sorties de stock, ventes. Route `GET /api/audit` : un administrateur voit le journal de son dépôt ; le super admin voit seulement ses propres actions et la vie des dépôts, jamais leurs ventes. |
| 6 | Moyenne | Pas d'en-têtes de sécurité HTTP. | `nosniff`, `X-Frame-Options: DENY`, CSP `default-src 'none'`, `Referrer-Policy`, `Cache-Control: no-store`, HSTS en production, et `x-powered-by` masqué. |
| 7 | Moyenne | En production, l'API répondait aussi en HTTP simple. | Les requêtes HTTP sont refusées en production (403), sauf `/api/health`. |
| 8 | Faible | Prix et quantités sans plafond : une faute de frappe pouvait fausser la valeur du stock. | Plafonds : prix au plus 100 millions FCFA, quantité au plus 1 million. |

## 4. Risques qui restent (non corrigés ici)

1. **CORS ouvert en production.** `CORS_ORIGINS` n'est pas défini sur Railway, donc toutes les origines sont acceptées. Il faut le régler sur `https://kecla-mobile-app1.vercel.app,https://kecla-mobile-app.vercel.app`. C'est un réglage Railway, pas du code.
2. **Session web dans `localStorage`.** Sur le web, un script injecté pourrait lire le jeton. Le risque reste faible tant qu'aucun texte n'est affiché comme du HTML. Pour le supprimer, il faudrait passer à un cookie `HttpOnly`, ce qui demande de revoir l'authentification du web.
3. **Sessions de 7 jours, sans déconnexion côté serveur.** Le bouton « Se déconnecter » efface seulement la session sur l'appareil. On peut réduire la durée (`JWT_EXPIRES_IN=1d`) ou faire révoquer la session par la déconnexion.
4. **Le verrouillage peut servir à bloquer quelqu'un.** Une personne qui connaît l'identifiant d'un caissier peut le bloquer pendant 15 minutes. C'est un compromis courant ; il est à surveiller.
5. **Les compteurs de limite sont en mémoire.** Ils repartent à zéro quand le serveur redémarre, et ne conviennent pas à plusieurs serveurs en parallèle. C'est suffisant pour un seul serveur Railway.
6. **Dépendances de l'app.** `npm audit` signale 1 faille élevée (`node-forge`) et 4 moyennes (`minimatch`, `ua-parser-js`). Elles concernent l'outillage Expo, pas le code publié. `npm audit fix` sans `--force` en corrige une partie ; à faire pendant la phase de redesign, avec un test de compilation.
7. **Le journal d'audit grandit sans limite.** Il faudra prévoir une purge, par exemple au-delà d'un an.

## 5. Vérifications faites

- `npm test` côté serveur : 10 réussis, 0 échoué.
- `npm run test:e2e` (nouveau fichier `backend/tests/e2e/security.e2e.mjs`) : **52 réussis, 0 échoué**. Le test couvre les en-têtes, l'installation, les rôles, les validations, l'isolation des dépôts, le calcul des totaux et des remises, les doublons, 10 ventes simultanées sur un stock de 5, le journal, la révocation, le verrouillage et la suspension.
- Mode production en local : une requête HTTP simple est refusée, la création sans code ou avec un mauvais code est refusée, avec le bon code elle passe, et HSTS est présent.
- La compilation web (`expo export -p web`) réussit.

## 6. Avant de mettre ces correctifs en ligne

1. Sur Railway, service `kecla`, ajouter **`SETUP_CODE`** (12 caractères ou plus) et **`CORS_ORIGINS`**.
2. Fusionner dans `master`. Railway lance alors les migrations tout seul : colonne `tokensValidAfter`, colonne `requestKey` et table `AuditLog`.
3. Créer le compte super admin avec le code.

## 7. Suite proposée (une phase à la fois, avec arrêt pour validation)

1. **Design system** : jetons (couleurs demandées, rayons de 12 à 16, police Inter), composants de base (bouton, champ, carte, badge, squelette, état vide, notification), icônes Lucide. Une capture avant / après sur 2 écrans.
2. **Découpage de `App.js`**, sans changer le comportement.
3. **Écrans**, un par un : connexion, accueil, stock, caisse (deux colonnes sur bureau), factures, comptes, dépôts du super admin.
4. **Tests de bout en bout Playwright** sur la version web : parcours de caisse, droits, mise en page téléphone et bureau.
