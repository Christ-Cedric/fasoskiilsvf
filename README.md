# FasoSkills — Mise en relation entre clients et artisans locaux (T18)

**FasoSkills est une application mobile qui permet aux particuliers du Burkina Faso de trouver un artisan qualifié, de publier une demande d'intervention et de comparer des devis écrits. Les artisans vérifiés par l'administration y gagnent en visibilité, et toute la mission — devis, messagerie, fin des travaux, avis — est suivie en temps réel.**

Projet T18 *HomeService : Local Artisans Marketplace* — Advanced Mobile Development, Year 3, Burkina Institute of Technology (Dr Lebian Wilfried NIKIEMA).

## Problème et solution

| Problème | Réponse de FasoSkills |
| :--- | :--- |
| Trouver un artisan fiable repose sur le bouche-à-oreille | Recherche par nom, métier ou catégorie, profils détaillés avec avis |
| Prix et délais annoncés oralement | Devis écrits (FCFA, délai, message) ; le client en accepte un seul |
| Compétences difficiles à prouver | Badge « Vérifié » attribué après contrôle des pièces par un administrateur |
| Aucun suivi ni recours | Messagerie, notifications temps réel, avis liés à une mission terminée, modération |

## Équipe

| Membre | Rôle (plan de répartition de l'équipe) |
| :--- | :--- |
| Cedric YAMEOGO | Interfaces Flutter des espaces client et artisan |
| Prisca Nana | API des espaces client et artisan, temps réel |
| Aman YABRE | Administration : interface Flutter et API d'administration |
| GRACE BAMOUNI | Documentation et livrables académiques |

## Liens

| Élément | Lien |
| :--- | :--- |
| API déployée | **À fournir** (service Render prévu : la connexion à MongoDB Atlas doit être autorisée, voir « Limitations ») |
| APK de la version v1.0.0 | **À fournir** (release GitHub `v1.0.0`) |
| Vidéo de démonstration (3 min) | **À fournir** |
| Document de conception | [docs/design.pdf](docs/design.pdf) |
| Rapport final | [docs/report.pdf](docs/report.pdf) |
| Présentation | [docs/slides.pdf](docs/slides.pdf) |
| Captures d'écran | [docs/screenshots/](docs/screenshots/) |

## Technologies

| Partie | Technologies |
| :--- | :--- |
| API | Node.js 24, Express 5, TypeScript, MongoDB / Mongoose, Zod, JWT, bcrypt, Helmet, express-rate-limit, `ws`, Nodemailer |
| Application | Flutter 3.47, flutter_bloc, go_router, get_it, http, web_socket_channel, flutter_secure_storage |
| Qualité | Vitest, Supertest, mongodb-memory-server, bloc_test, mocktail, GitHub Actions |
| Exécution locale | Docker Compose (MongoDB, API, Mailpit, application web) |

## Architecture du dépôt

```
api/                 API REST + WebSocket
  src/               modules/ (auth, artisans, categories, requests, quotes, reviews,
                     chat, notifications, reports, admin), core/, config/, scripts/seed.ts
  test/              tests d'intégration (Vitest + Supertest)
  .env.example
app/                 application Flutter (espaces client, artisan et administration)
  lib/               core/ (réseau, stockage, thème, navigation, DI) + features/<fonctionnalité>/{domain,data,presentation}
  test/              tests BLoC, unitaires et d'écrans
docs/                design.pdf, report.pdf, slides.pdf, screenshots/, src/ (sources des PDF)
.github/workflows/   ci.yml : tests et analyse de l'API et de l'application
docker-compose.yml
```

L'espace affiché par l'application dépend du rôle connecté (`client`, `artisan` ou `admin`). L'administration (`app/lib/features/admin/`) n'est accessible qu'au rôle `admin` ; l'API vérifie le rôle et les permissions de chaque requête.

## Lancer le projet en moins de 10 minutes

### Option 1 — Docker (le plus rapide)

Prérequis : Docker Desktop.

```bash
cp .env.docker.example .env          # puis remplacer les deux secrets JWT
docker compose up -d --build
docker compose --profile seed run --rm seed
```

| Service | Adresse |
| :--- | :--- |
| Application web | http://localhost:8080 |
| API | http://localhost:8000/api (santé : `/api/health`) |
| Emails de test (Mailpit) | http://localhost:8025 |

### Option 2 — sans Docker

Prérequis : Node.js 24, Flutter 3.47, MongoDB local (ou une URI Atlas).

```bash
# API
cd api
npm install
cp .env.example .env                 # secrets JWT de 32 caractères minimum
npm run seed                         # données de démonstration
npm run dev                          # http://localhost:8000

# Application (autre terminal)
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<IP-du-poste>:8000/api \
            --dart-define=WS_URL=ws://<IP-du-poste>:8000/ws
```

Sur un téléphone, utilisez l'adresse IP du poste sur le réseau local, pas `localhost`.

### Tests

```bash
cd api && npm run typecheck && npm test          # 74 tests
cd app && flutter analyze && flutter test        # 74 tests
```

### Régénérer les documents

```bash
cd docs/src && npm install && node build.mjs     # design.pdf, report.pdf, slides.pdf
```

## Comptes de test

Créés par `npm run seed` (mot de passe commun : `Password123!`).

| Rôle | Email | Remarque |
| :--- | :--- | :--- |
| Super-administrateur | `admin@fasoskills.bf` | Tous les droits, paramètres, administrateurs |
| Modératrice | `moderateur@fasoskills.bf` | Rôle `MODERATOR` : artisans, signalements, réclamations |
| Client | `client1@fasoskills.bf` | Demandes en cours, devis à comparer, conversation |
| Client | `client2@fasoskills.bf` | Mission terminée et avis |
| Artisan vérifié | `artisan1@fasoskills.bf` | Plombier, Ouagadougou |
| Artisan vérifié | `artisan2@fasoskills.bf` | Électricien, Bobo-Dioulasso |
| Artisan en attente | `artisan3@fasoskills.bf` | Menuisier, Koudougou, à vérifier |

## Endpoints de l'API

Préfixe `/api`. Erreurs au format `{ error: { code, message, details } }` ; 401 = jeton absent ou invalide ; 403 = rôle, permission ou propriété insuffisants ; 422 = validation.

| Méthode | Chemin | Rôle | Succès | Erreurs principales |
| :--- | :--- | :--- | :---: | :--- |
| POST | `/auth/register` | Public | 201 | 403 (inscriptions fermées), 409, 422 |
| POST | `/auth/login` | Public | 200 | 401, 403 (compte suspendu), 503 (maintenance) |
| POST | `/auth/refresh` · `/auth/logout` | Public | 200 | 401, 403 |
| GET · PATCH | `/auth/me` | Connecté | 200 | 401, 422 |
| POST | `/auth/change-password` | Connecté | 200 | 401, 422 |
| POST | `/auth/forgot-password` · `/auth/verify-reset-code` · `/auth/reset-password` | Public | 200 | 400, 422, 503 |
| GET | `/categories` · `/categories/:id` | Public | 200 | 404 |
| POST · PATCH · DELETE | `/categories(/:id)` | Admin | 201 · 200 · 204 | 404, 409, 422 |
| GET | `/artisans` · `/artisans/:id` | Public | 200 | 404, 422 |
| GET · PUT | `/artisans/me` · `/artisans/me/stats` | Artisan | 200 | 403, 422 |
| PUT | `/artisans/:id` | Propriétaire ou admin | 200 | 403, 404 |
| POST | `/artisans/:id/verify` | Admin | 200 | 404, 409 |
| GET | `/requests` · `/requests/:id` | Connecté (selon le rôle) | 200 | 403, 404 |
| GET | `/requests/stats` | Client | 200 | 403 |
| POST | `/requests` | Client | 201 | 403, 422 |
| PUT · DELETE | `/requests/:id` | Propriétaire, artisan retenu, admin | 200 | 403, 404, 409 |
| POST | `/quotes` | Artisan | 201 | 403, 409, 422 |
| GET | `/quotes/mine` · `/quotes/request/:requestId` | Artisan · client propriétaire | 200 | 403, 404 |
| POST | `/quotes/:id/accept` · `/quotes/:id/reject` | Client propriétaire | 200 | 403, 404, 409 |
| DELETE | `/quotes/:id` | Artisan auteur | 204 | 403, 404, 409 |
| POST | `/reviews` | Client (mission terminée) | 201 | 403, 409, 422 |
| GET | `/reviews/artisan/:artisanId` | Public | 200 | 404 |
| GET · POST | `/chat/conversations(/:id)(/messages)(/read)` · `/chat/unread-count` | Participants | 200 · 201 | 403, 404 |
| GET · POST · PATCH | `/notifications` · `/unread-count` · `/read-all` · `/:id/read` | Connecté | 200 | 401, 404 |
| POST | `/reports` | Connecté | 201 | 404, 422 |
| GET | `/admin/stats` · `/admin/settings` · `/admin/moderation-logs` | Admin | 200 | 401, 403 |
| GET · PATCH · POST | `/admin/users(/:id)(/suspend)` | Admin (`users:*`) | 200 | 403, 404, 422 |
| GET · POST | `/admin/artisans(/:id)(/verify · /reject)` | Admin (`artisans:*`) | 200 | 403, 404, 409, 422 |
| GET · PATCH | `/admin/requests(/:id)(/status)` · `/admin/categories` | Admin (`requests:*`) | 200 | 403, 404, 422 |
| GET · PATCH · POST | `/admin/claims(/:id)(/notes)` | Admin (`claims:*`) | 200 | 403, 404, 422 |
| GET · PATCH · DELETE | `/admin/reports(/:id)` · `/admin/content/:type/:id` | Admin (`reports:*`) | 200 · 204 | 403, 404 |
| GET · POST · PATCH · DELETE | `/admin/administrators(/:id)` | SUPER_ADMIN (lecture : ADMIN) | 200 · 201 | 403, 404, 409, 422 |
| GET | `/admin/audit-logs` | Admin (`logs:read`) | 200 | 403 |
| PUT | `/admin/settings` | SUPER_ADMIN | 200 | 403, 422 |
| WS | `/ws?token=<jeton d'accès>` | Connecté | 101 | 1008 (non authentifié) |

Le détail des règles d'autorisation de chaque route est dans [docs/design.pdf](docs/design.pdf) (section C).

## Limitations connues

- **Déploiement** : l'API n'est pas encore accessible en ligne ; au dernier essai sur Render, MongoDB Atlas refusait la connexion (adresse IP non autorisée dans *Network Access*).
- **Signalement et réclamations** : l'API de signalement existe, mais l'application ne propose pas encore de signaler un contenu ; aucune route ne permet de créer une réclamation (l'administration peut seulement traiter celles qui existent).
- **Photos des demandes** : prévues dans le modèle de données, pas encore dans le formulaire.
- **Temps réel** : le serveur WebSocket n'a pas de tests automatisés ; les données ne sont pas rechargées automatiquement après une reconnexion.
- **Sécurité** : `CORS_ORIGIN=*` par défaut (à restreindre en production) ; pas de verrouillage de compte après plusieurs échecs de connexion.
- **Journalisation** : la vérification d'un artisan est consignée dans le journal de modération, pas dans le journal d'audit.
- **Fonctionnel** : recherche par ville seulement (pas de distance), pas de paiement en ligne.
- **Dépendance** : `zod` 3 fait l'objet d'un avis de sécurité ; la correction impose une montée vers la version 4.
