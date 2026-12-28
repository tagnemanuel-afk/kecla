# KECLA SARL — Gestion de stock, caisse et facturation

Dépôt de boissons, Jouvence (Yaoundé).

| Dossier | Contenu | Hébergement |
|---|---|---|
| `backend/` | API Node.js + Express + MySQL | Railway |
| `mobile-app/` | Application Expo / React Native (Android + web) | Vercel (web) |

## Backend

### Variables d'environnement

Voir [`backend/.env.example`](backend/.env.example). En production, **obligatoires** :

| Variable | Rôle |
|---|---|
| `JWT_SECRET` | Secret de signature des sessions, 32 caractères minimum. Générer : `node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"` |
| `DB_HOST`, `DB_USER`, `DB_PASSWORD` | Connexion MySQL (`DB_PORT`, `DB_NAME` facultatifs) |
| `CORS_ORIGINS` | Domaines web autorisés, séparés par des virgules (ex. `https://kecla.vercel.app`). Vide = tous acceptés |

Sans `JWT_SECRET` ou sans identifiants MySQL, le serveur refuse de démarrer (sauf avec `NODE_ENV=development`).

### Lancer en local

```bash
cd backend
npm install
cp .env.example .env      # puis compléter
npm run init-db           # crée une base VIDE (efface tout !)
npm run dev
```

### Commandes

| Commande | Effet |
|---|---|
| `npm start` | Démarre le serveur (applique d'abord les migrations) |
| `npm run migrate` | Applique les migrations sans démarrer le serveur |
| `npm run init-db` | **Efface** puis recrée toutes les tables. En production, exige aussi `CONFIRM_RESET=<nom de la base>` |
| `npm test` | Tests des règles de validation (sans base de données) |

### Migrations

Au démarrage, `migrate.js` met à jour une base existante sans perte de données :
- ajoute la colonne `StockMovement.movementType` et la remplit à partir des anciens motifs ;
- autorise plusieurs clients du même nom (suppression de l'index unique sur `Customer.customerName`) ;
- supprime le faux numéro `600000000` des fiches clients.

### Comptes

- Le **premier** compte peut être créé depuis l'écran de connexion (« Première installation »).
- Ensuite l'inscription publique est fermée : un administrateur connecté crée les comptes via `POST /api/auth/register` (avec son jeton).

### Règles métier

- Le prix de vente est toujours lu en base : le prix envoyé par l'application est ignoré.
- Une vente ou une sortie supérieure au stock est refusée. Les ventes simultanées sont protégées par verrouillage des lignes (`SELECT … FOR UPDATE`).
- Le stock d'un produit est la somme de toutes ses lignes de stock. Les sorties sont réparties par ordre d'ancienneté (FIFO).

## Application mobile

```bash
cd mobile-app
npm install
npm start            # Expo (Android / web)
npm run build:web    # export web dans dist/ (utilisé par Vercel)
```

| Variable | Rôle |
|---|---|
| `EXPO_PUBLIC_API_URL` | URL de l'API (par défaut `https://kecla-production.up.railway.app`) |
| `EXPO_PUBLIC_SHOW_SERVER_URL` | `true` pour afficher le champ « Serveur API » sur l'écran de connexion (toujours affiché en développement) |

La session est conservée entre deux ouvertures (SecureStore sur mobile, localStorage sur le web) et l'utilisateur est renvoyé à la connexion si elle expire.
