# FasoSkills — Connecting Clients and Local Artisans (T18)

**FasoSkills is a mobile application that enables individuals in Burkina Faso to find a qualified artisan, post a service request, and compare written quotes. Admin-verified artisans gain visibility, and the entire job — quotes, messaging, job completion, reviews — is tracked in real time.**

Project T18 *HomeService: Local Artisans Marketplace* — Advanced Mobile Development, Year 3, Burkina Institute of Technology (Dr Lebian Wilfried NIKIEMA).

## Problem and Solution

| Problem | FasoSkills Solution |
| :--- | :--- |
| Finding a reliable artisan relies on word of mouth | Search by name, trade, or category; detailed profiles with reviews |
| Prices and timelines stated verbally | Written quotes (FCFA, timeline, message); the client accepts only one |
| Skills are hard to verify | "Verified" badge granted after document review by an administrator |
| No tracking or recourse | Messaging, real-time notifications, reviews tied to a completed job, moderation |

## Team

| Member | Role (team allocation plan) |
| :--- | :--- |
| Cedric YAMEOGO | Flutter interfaces for the client and artisan spaces |
| Prisca Nana | API for the client and artisan spaces, real-time features |
| Aman YABRE | Administration: Flutter interface and admin API |
| GRACE BAMOUNI | Documentation and academic deliverables |

## Links

| Item | Link |
| :--- | :--- |
| Deployed API | **To be provided** (planned Render service: MongoDB Atlas connection must be allowed, see "Known Limitations") |
| v1.0.0 APK | **To be provided** (GitHub release `v1.0.0`) |
| Demo video (3 min) | **To be provided** |
| Design document | [docs/design.pdf](docs/design.pdf) |
| Final report | [docs/report.pdf](docs/report.pdf) |
| Presentation | [docs/slides.pdf](docs/slides.pdf) |
| Screenshots | [docs/screenshots/](docs/screenshots/) |

## Technologies

| Part | Technologies |
| :--- | :--- |
| API | Node.js 24, Express 5, TypeScript, MongoDB / Mongoose, Zod, JWT, bcrypt, Helmet, express-rate-limit, `ws`, Nodemailer |
| Application | Flutter 3.47, flutter_bloc, go_router, get_it, http, web_socket_channel, flutter_secure_storage |
| Quality | Vitest, Supertest, mongodb-memory-server, bloc_test, mocktail, GitHub Actions |
| Local execution | Docker Compose (MongoDB, API, Mailpit, web application) |

## Repository Structure

```
api/                 REST + WebSocket API
  src/               modules/ (auth, artisans, categories, requests, quotes, reviews,
                     chat, notifications, reports, admin), core/, config/, scripts/seed.ts
  test/              integration tests (Vitest + Supertest)
  .env.example
app/                 Flutter application (client, artisan, and admin spaces)
  lib/               core/ (network, storage, theme, navigation, DI) + features/<feature>/{domain,data,presentation}
  test/              BLoC, unit, and widget/screen tests
docs/                design.pdf, report.pdf, slides.pdf, screenshots/, src/ (PDF sources)
.github/workflows/   ci.yml: tests and static analysis for the API and the application
docker-compose.yml
```

The space displayed by the application depends on the logged-in role (`client`, `artisan`, or `admin`). Administration (`app/lib/features/admin/`) is only accessible to the `admin` role; the API verifies the role and permissions on every request.

## Running the Project in Under 10 Minutes

### Option 1 — Docker (fastest)

Prerequisites: Docker Desktop.

```bash
cp .env.docker.example .env          # then replace the two JWT secrets
docker compose up -d --build
docker compose --profile seed run --rm seed
```

| Service | Address |
| :--- | :--- |
| Web application | http://localhost:8080 |
| API | http://localhost:8000/api (health: `/api/health`) |
| Test emails (Mailpit) | http://localhost:8025 |

### Option 2 — Without Docker

Prerequisites: Node.js 24, Flutter 3.47, local MongoDB (or an Atlas URI).

```bash
# API
cd api
npm install
cp .env.example .env                 # JWT secrets of at least 32 characters
npm run seed                         # demo data
npm run dev                          # http://localhost:8000

# Application (another terminal)
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<host-IP>:8000/api \
            --dart-define=WS_URL=ws://<host-IP>:8000/ws
```

On a phone, use your computer's local network IP address, not `localhost`.

### Tests

```bash
cd api && npm run typecheck && npm test          # 74 tests
cd app && flutter analyze && flutter test        # 74 tests
```

### Regenerating Documents

```bash
cd docs/src && npm install && node build.mjs     # design.pdf, report.pdf, slides.pdf
```

## Test Accounts

Created by `npm run seed` (shared password: `Password123!`).

| Role | Email | Notes |
| :--- | :--- | :--- |
| Super Administrator | `admin@fasoskills.bf` | Full permissions, settings, administrators |
| Moderator | `moderateur@fasoskills.bf` | `MODERATOR` role: artisans, reports, claims |
| Client | `client1@fasoskills.bf` | Active requests, quotes to compare, conversation |
| Client | `client2@fasoskills.bf` | Completed job and review |
| Verified Artisan | `artisan1@fasoskills.bf` | Plumber, Ouagadougou |
| Verified Artisan | `artisan2@fasoskills.bf` | Electrician, Bobo-Dioulasso |
| Pending Artisan | `artisan3@fasoskills.bf` | Carpenter, Koudougou, pending verification |

## API Endpoints

Prefix `/api`. Errors follow `{ error: { code, message, details } }`; 401 = missing or invalid token; 403 = insufficient role, permission, or ownership; 422 = validation.

| Method | Path | Role | Success | Main Errors |
| :--- | :--- | :--- | :---: | :--- |
| POST | `/auth/register` | Public | 201 | 403 (registrations closed), 409, 422 |
| POST | `/auth/login` | Public | 200 | 401, 403 (account suspended), 503 (maintenance) |
| POST | `/auth/refresh` · `/auth/logout` | Public | 200 | 401, 403 |
| GET · PATCH | `/auth/me` | Authenticated | 200 | 401, 422 |
| POST | `/auth/change-password` | Authenticated | 200 | 401, 422 |
| POST | `/auth/forgot-password` · `/auth/verify-reset-code` · `/auth/reset-password` | Public | 200 | 400, 422, 503 |
| GET | `/categories` · `/categories/:id` | Public | 200 | 404 |
| POST · PATCH · DELETE | `/categories(/:id)` | Admin | 201 · 200 · 204 | 404, 409, 422 |
| GET | `/artisans` · `/artisans/:id` | Public | 200 | 404, 422 |
| GET · PUT | `/artisans/me` · `/artisans/me/stats` | Artisan | 200 | 403, 422 |
| PUT | `/artisans/:id` | Owner or admin | 200 | 403, 404 |
| POST | `/artisans/:id/verify` | Admin | 200 | 404, 409 |
| GET | `/requests` · `/requests/:id` | Authenticated (by role) | 200 | 403, 404 |
| GET | `/requests/stats` | Client | 200 | 403 |
| POST | `/requests` | Client | 201 | 403, 422 |
| PUT · DELETE | `/requests/:id` | Owner, selected artisan, admin | 200 | 403, 404, 409 |
| POST | `/quotes` | Artisan | 201 | 403, 409, 422 |
| GET | `/quotes/mine` · `/quotes/request/:requestId` | Artisan · owning client | 200 | 403, 404 |
| POST | `/quotes/:id/accept` · `/quotes/:id/reject` | Owning client | 200 | 403, 404, 409 |
| DELETE | `/quotes/:id` | Authoring artisan | 204 | 403, 404, 409 |
| POST | `/reviews` | Client (completed job) | 201 | 403, 409, 422 |
| GET | `/reviews/artisan/:artisanId` | Public | 200 | 404 |
| GET · POST | `/chat/conversations(/:id)(/messages)(/read)` · `/chat/unread-count` | Participants | 200 · 201 | 403, 404 |
| GET · POST · PATCH | `/notifications` · `/unread-count` · `/read-all` · `/:id/read` | Authenticated | 200 | 401, 404 |
| POST | `/reports` | Authenticated | 201 | 404, 422 |
| GET | `/admin/stats` · `/admin/settings` · `/admin/moderation-logs` | Admin | 200 | 401, 403 |
| GET · PATCH · POST | `/admin/users(/:id)(/suspend)` | Admin (`users:*`) | 200 | 403, 404, 422 |
| GET · POST | `/admin/artisans(/:id)(/verify · /reject)` | Admin (`artisans:*`) | 200 | 403, 404, 409, 422 |
| GET · PATCH | `/admin/requests(/:id)(/status)` · `/admin/categories` | Admin (`requests:*`) | 200 | 403, 404, 422 |
| GET · PATCH · POST | `/admin/claims(/:id)(/notes)` | Admin (`claims:*`) | 200 | 403, 404, 422 |
| GET · PATCH · DELETE | `/admin/reports(/:id)` · `/admin/content/:type/:id` | Admin (`reports:*`) | 200 · 204 | 403, 404 |
| GET · POST · PATCH · DELETE | `/admin/administrators(/:id)` | SUPER_ADMIN (read: ADMIN) | 200 · 201 | 403, 404, 409, 422 |
| GET | `/admin/audit-logs` | Admin (`logs:read`) | 200 | 403 |
| PUT | `/admin/settings` | SUPER_ADMIN | 200 | 403, 422 |
| WS | `/ws?token=<access_token>` | Authenticated | 101 | 1008 (unauthenticated) |

Details of the authorization rules for each route are in [docs/design.pdf](docs/design.pdf) (section C).

## Known Limitations

- **Deployment**: the API is not yet accessible online; on the last attempt on Render, MongoDB Atlas refused the connection (IP address not whitelisted in *Network Access*).
- **Reporting and claims**: the reporting API exists, but the app does not yet offer a way to report content; there is no route to create a claim (admins can only process existing ones).
- **Request photos**: planned in the data model, not yet in the form.
- **Real-time**: the WebSocket server has no automated tests; data is not automatically reloaded after reconnection.
- **Security**: `CORS_ORIGIN=*` by default (must be restricted in production); no account lockout after multiple failed login attempts.
- **Logging**: artisan verification is recorded in the moderation log, not in the audit log.
- **Features**: search by city only (not by distance), no online payment.
- **Dependency**: `zod` 3 has a security advisory; fixing it requires upgrading to version 4.
