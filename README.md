# KOVO Backend API

API REST Node.js + Express pour l'application de covoiturage étudiant KOVO.

## Stack Technique

- Node.js + Express
- Supabase (PostgreSQL)
- JWT pour l'authentification
- Brevo pour les emails
- OpenStreetMap/OpenRouteService pour la cartographie

## Installation

```bash
npm install
```

## Configuration

1. Copier `.env.example` vers `.env`
2. Configurer les variables d'environnement :

### Supabase
- Créer un projet sur [supabase.com](https://supabase.com)
- Exécuter le script SQL `database/schema.sql` dans l'éditeur SQL Supabase
- Copier `SUPABASE_URL` et `SUPABASE_ANON_KEY` depuis les paramètres du projet
- Copier `SUPABASE_SERVICE_ROLE_KEY` depuis les paramètres du projet (API > Service role)

### JWT
- Générer une clé secrète : `openssl rand -base64 32`

### Brevo
- Créer un compte sur [brevo.com](https://www.brevo.com)
- Créer une clé API depuis Paramètres > Clés API SMTP & API
- Configurer un expéditeur vérifié

### OpenRouteService
- Créer un compte sur [openrouteservice.org](https://openrouteservice.org)
- Obtenir une clé API gratuite

## Démarrage

### Développement
```bash
npm run dev
```

### Production
```bash
npm start
```

L'API sera accessible sur `http://localhost:3001`

## Routes API

### Authentification (`/api/auth`)
- `POST /register` - Inscription
- `POST /login` - Connexion
- `POST /verify-email` - Vérification email
- `POST /resend-code` - Renvoyer code de vérification
- `POST /request-password-reset` - Demander réinitialisation mot de passe
- `POST /reset-password` - Réinitialiser mot de passe
- `GET /me` - Profil utilisateur (authentifié)

### Utilisateurs (`/api/users`)
- `PUT /profile` - Mettre à jour profil (authentifié)
- `POST /change-password` - Changer mot de passe (authentifié)
- `GET /:id` - Récupérer profil utilisateur
- `DELETE /account` - Supprimer compte (authentifié)

### Trajets (`/api/trips`)
- `GET /` - Lister trajets (avec filtres)
- `GET /my-trips` - Mes trajets (authentifié)
- `GET /:id` - Détails d'un trajet
- `POST /` - Créer un trajet (authentifié)
- `PUT /:id` - Modifier un trajet (authentifié)
- `DELETE /:id` - Supprimer un trajet (authentifié)

### Réservations (`/api/bookings`)
- `POST /` - Créer une réservation (authentifié)
- `GET /my-bookings` - Mes réservations (authentifié)
- `GET /trip/:tripId` - Réservations d'un trajet (authentifié)
- `GET /:id` - Détails d'une réservation (authentifié)
- `PATCH /:id/status` - Modifier statut réservation (authentifié)

### Messages (`/api/messages`)
- `POST /` - Envoyer un message (authentifié)
- `GET /conversations` - Liste des conversations (authentifié)
- `GET /conversation/:userId` - Messages avec un utilisateur (authentifié)
- `PATCH /:messageId/read` - Marquer comme lu (authentifié)
- `DELETE /:messageId` - Supprimer un message (authentifié)

## Structure du Projet

```
kovo-backend/
├── src/
│   ├── config/         # Configuration (Supabase, Brevo)
│   ├── controllers/    # Logique métier des routes
│   ├── middlewares/    # Auth, validation, erreurs
│   ├── routes/         # Définition des routes
│   ├── services/       # Services (email, map, notifications)
│   ├── utils/          # Utilitaires (validators, helpers)
│   └── app.js          # Point d'entrée
├── database/
│   └── schema.sql      # Schéma Supabase
├── .env.example        # Variables d'environnement exemple
├── package.json
└── README.md
```

## Sécurité

- Validation des données avec express-validator
- Protection CORS
- Helmet pour sécurité headers
- JWT avec expiration
- Mots de passe hashés avec bcrypt
- Sanitisation des données utilisateur

## Conformité CNIL

- Collecte minimale de données
- Chiffrement des mots de passe
- Possibilité de suppression de compte
- Consentement pour les emails
