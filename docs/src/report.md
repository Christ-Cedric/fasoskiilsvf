<div class="cover">
<div class="kicker">Milestone 4 · Final Engineering Report</div>
<div class="title">FasoSkills</div>
<div class="subtitle">Engineering report intended for the team taking over the project</div>
<div class="team"><span>Cedric YAMEOGO</span><span>Prisca Nana</span><span>Aman YABRE</span><span>GRACE BAMOUNI</span></div>
<div class="meta">Topic T18 — HomeService : Local Artisans Marketplace<br>Advanced Mobile Development · Year 3 · Burkina Institute of Technology<br>Instructor: Dr Lebian Wilfried NIKIEMA · Version v1.0.0 · November 2026</div>
</div>

<div class="pagebreak"></div>

# A. What the Product Does

FasoSkills connects households and local artisans in Burkina Faso (plumbing, electricity, carpentry, masonry, painting, mechanics). A single Flutter codebase consolidates three dedicated user spaces, selected automatically based on the authenticated user's role: **customer**, **artisan**, and **administration**. The application is powered by a Node.js REST API and a real-time WebSocket channel.

**Core Workflow:** The customer publishes a job request; registered artisans matching the trade are notified and submit priced bids (amount in XOF, timeline, description); the customer compares the bids, accepts a single quote (other bids are automatically declined), communicates with the artisan via real-time chat, confirms work completion, and leaves a rating with review. The administration space inspects professional credentials before awarding the "Verified" badge, oversees user accounts and dispute claims, and moderates reported content.

The authentic screenshots below were captured on November 28, 2026, running the live application (390 × 844 mobile layout) against seeded demo data (`npm run seed`). All 44 full-resolution screenshots are stored in `docs/screenshots/`.

<div class="shots big"><img src="../../screenshots/07_client_accueil.png"><img src="../../screenshots/08_client_recherche_artisans.png"><img src="../../screenshots/09_client_profil_artisan.png"><img src="../../screenshots/10_client_nouvelle_demande.png"><img src="../../screenshots/13_client_devis_recus_temps_reel.png"></div>
<div class="shotcap big"><span>Customer Home</span><span>Artisan Directory</span><span>Artisan Profile</span><span>New Job Request</span><span>Live WebSocket Quote</span></div>

<div class="shots big"><img src="../../screenshots/15_client_mission_en_cours.png"><img src="../../screenshots/17_client_messagerie.png"><img src="../../screenshots/19_client_avis_publie.png"><img src="../../screenshots/22_artisan_accueil.png"><img src="../../screenshots/24_artisan_formulaire_devis.png"></div>
<div class="shotcap big"><span>Active Mission</span><span>Live Chat</span><span>Published Review</span><span>Artisan Dashboard</span><span>Submit a Quote</span></div>

<div class="shots big"><img src="../../screenshots/28_artisan_missions.png"><img src="../../screenshots/30_admin_tableau_de_bord.png"><img src="../../screenshots/31_admin_menu_plus.png"><img src="../../screenshots/35_admin_verification_artisan.png"><img src="../../screenshots/44_admin_rbac_moderatrice_refusee.png"></div>
<div class="shotcap big"><span>Artisan Missions</span><span>Admin: Dashboard</span><span>Admin: Extended Nav</span><span>Admin: Verification</span><span>Admin: RBAC Denied</span></div>

| Functional Scope | Operational Features |
| :--- | :--- |
| Account Lifecycle | Customer/Artisan registration, login, logout, profile with avatar, password update, email OTP password reset |
| Customer Space | Search directory (name, trade, category), profiles and reviews, job requests, quote comparison/acceptance, completion, rating, live chat, push notifications |
| Artisan Space | Work dashboard, available requests board, quote submission/withdrawal, active missions, completion confirmation, live messaging, trade profile |
| Administration | Executive dashboard, analytics KPIs, user management (suspension), credential verification, category management, requests, dispute claims, moderation, RBAC admin accounts, immutable audit logs, platform settings |

**Partial or absent:** direct in-app dispute claim submission and user content flagging are not yet exposed in the client UI (the moderation API exists, but direct customer reporting UI is ongoing); job request photos are modeled in schema but awaiting multi-image picker; payment gateway and distance radius sorting are planned for next iteration.

<div class="pagebreak"></div>

# B. Architecture

## Repository Structure

```
api/        REST API + WebSocket Server (Node.js 24, Express 5, TypeScript, Mongoose)   src/ test/
app/        Unified Flutter App (Customer, Artisan, and Administration)               lib/ test/
docs/       design.pdf, report.pdf, slides.pdf, screenshots/, src/ (Markdown sources)
.github/workflows/ci.yml    Continuous Integration (API + Flutter app)
docker-compose.yml          MongoDB, API, Mailpit (local email testing), Web App
```

## API Architecture

The API is structured into **10 modules** (`auth`, `artisans`, `categories`, `requests`, `quotes`, `reviews`, `chat`, `notifications`, `reports`, `admin`) exposing **76 routes**. Each module follows the same chain: `*.routes.ts` (authentication, role, permission guards) → `*.schema.ts` (**Zod** validation) → `*.controller.ts` (HTTP handling) → `*.service.ts` (business rules & transactions) → `*.model.ts` (**Mongoose**). The `core/` folder consolidates middlewares (auth, validation, error handling), typed errors (`AppError`), the WebSocket hub, and email dispatchers. Configuration (`config/env.ts`) is validated at startup via Zod: the API refuses to start if JWT secrets are missing or under 32 characters. All errors follow the unified JSON structure `{ error: { code, message, details } }`.

## Flutter App Architecture

The app strictly adheres to **Clean Architecture by Feature**: `features/<feature>/domain` (pure Dart entities and contracts), `data` (implementations calling the API and converting exceptions to `Result<T>` / `Failure`), and `presentation` (screens and BLoCs). The `core/` folder hosts the HTTP client (`ApiClient` with concurrency-safe token refresh), WebSocket client, secure storage, caching, theme, declarative navigation (`go_router` with role guards), and dependency injection (`get_it` composition root). The administration space is an integrated feature (`features/admin/`) accessible exclusively to users with the `admin` role.

## Architecture System Overview

<div class="diagram">
  <div class="layer"><div class="box fill" style="width:540px"><b>Flutter Application (Android · iOS · Web)</b><span>features/auth · artisans · requests · agent · chat · notifications · admin — core/ (ApiClient, WebSocketClient, router, DI)</span></div></div>
  <div class="arrow">▼ REST JSON + JWT Bearer &nbsp;·&nbsp; WebSocket /ws?token=… ▼</div>
  <div class="layer"><div class="box dark" style="width:540px"><b>Express 5 API — 10 modules, 76 routes</b><span>routes → Zod → controllers → services → Mongoose models · wsManager.broadcastToUser / broadcastToRoom · SMTP mailer</span></div></div>
  <div class="layer"><div class="box" style="width:265px"><b>MongoDB Atlas</b><span>13 collections, compound indexes and TTL</span></div><div class="box" style="width:265px"><b>SMTP Server</b><span>OTP security codes (Mailpit locally)</span></div></div>
</div>

## Lifecycle of a Job Request

<div class="diagram">
  <div class="layer">
    <div class="box soft"><b>pending</b><span>published, bids open</span></div><div class="harrow">→</div>
    <div class="box"><b>in_progress</b><span>quote accepted (atomic)</span></div><div class="harrow">→</div>
    <div class="box"><b>completed</b><span>artisan marks work done</span></div><div class="harrow">→</div>
    <div class="box fill"><b>reviewed</b><span>customer rates artisan</span></div>
  </div>
</div>

Cancellation (`cancelled`) is permitted only from the `pending` state by the customer. Once a quote is accepted, competing quotes are marked `rejected` atomically.

## Comparison with Lab Guide Reference

| Component | Maintained from Lab Guide | Modified or Extended in FasoSkills | Justification |
| :--- | :--- | :--- | :--- |
| **API** | Express, TypeScript, Zod, Mongoose, JWT rotation, AppError | Extended to 10 modules, 76 routes, role and permission RBAC middlewares | Complete coverage of T18 business workflow |
| **Real-time** | Absent from lab guide | WebSocket server (`wsManager`), authentication via token, user/room broadcast | Live quote delivery and instant messaging |
| **Password Reset** | Absent from lab guide | Email OTP 6-digit code, 10m TTL, rate limit, password update | Autonomous account recovery without admin intervention |
| **Clean Architecture** | Layers (domain, data, presentation), Result/Failure, get_it | Maintained and strictly applied across 8 Flutter features | Complete decoupling between UI, business rules, and HTTP client |
| **State Management** | BLoC, Cubit, bloc_test | Maintained; added optimistic update with rollback and debounce transformer | Instant UI responsiveness and network query optimization |
| **Administration** | Absent from lab guide | Added complete 10-module admin suite (RBAC, claims, audit log, settings) | Artisan accreditation and platform governance |


<div class="pagebreak"></div>

# C. Security Architecture

## Authentication & Session Lifecycle

1. **Registration:** Password hashed with bcrypt (salt = 10); default unverified account.
2. **Login:** Returns a short-lived access JWT (15 minutes, signed with `JWT_ACCESS_SECRET`) containing `id`, `email`, `role`, and `adminRole`. Also returns a random refresh token (7 days), stored SHA-256 hashed in the user's `refreshTokens` array.
3. **Token Rotation:** `POST /api/auth/refresh` receives the clear refresh token, locates the matching hash, revokes it, and generates a new token pair. If a stolen token is reused, all sessions are immediately invalidated.
4. **Logout:** Revokes the active refresh token in database.
5. **Password Reset:** Generates a 6-digit random numeric code, hashes it with SHA-256, stores it with a 10-minute TTL, and sends it via SMTP. Verifying the code invalidates all existing user refresh tokens.

```
[ Client / App ]                          [ Node.js API ]                      [ MongoDB Atlas ]
       │                                         │                                    │
       ├─── POST /api/auth/login ───────────────►│                                    │
       │    (email, password)                    ├── Validate bcrypt hash ───────────►│
       │                                         ├── Generate JWT access (15m)        │
       │                                         ├── Generate random refresh (7d)     │
       │                                         ├── Store SHA-256 hashed token ─────►│
       │◄── { accessToken, refreshToken } ───────┤                                    │
       │                                         │                                    │
       ├─── (Access Token expires after 15m)     │                                    │
       │                                         │                                    │
       ├─── POST /api/auth/refresh ─────────────►│                                    │
       │    (refreshToken)                       ├── Verify hash & active state ─────►│
       │                                         ├── Revoke old refresh token         │
       │                                         ├── Issue new token pair ───────────►│
       │◄── { newAccessToken, newRefreshToken } ─┤                                    │
```

On the mobile app, tokens are stored in `flutter_secure_storage`. In `ApiClient`, an asynchronous mutex lock (`Completer<bool>`) intercepts 401 Unauthorized responses: if three requests fail with 401 simultaneously, exactly one refresh call is dispatched. The other requests await resolution and retry with the new token.

## Authorization & Role-Based Access Control (RBAC)

- **Authentication Middleware (`requireAuth`):** Verifies the Bearer JWT, confirms user existence and verifies account is not suspended (`isSuspended === false`). Suspended accounts receive a 403 Forbidden with the suspension reason.
- **Role Verification (`requireRole`):** Verifies that `user.role` matches `client`, `artisan`, or `admin`.
- **Administrative RBAC (`requireAdminRole`, `requirePermission`):** Four roles define administrative access:
  - `SUPER_ADMIN` : Full privileges, settings, admin accounts. **Protected against deletion and suspension**.
  - `ADMIN` : General management according to assigned permissions.
  - `MODERATOR` : Artisan verification, content moderation, dispute claims.
  - `SUPPORT` : Job requests monitoring and customer assistance.
- **Object-Level Authorization (BOLA Defense):**
  - A client cannot view or cancel another client's request (`request.clientId === user.id`).
  - An artisan cannot view or edit quotes submitted by competitors.
  - A client cannot accept a quote on a request they do not own.
  - An artisan cannot mark a mission completed if they were not assigned to it.
  - Reviews are permitted only once per completed mission by the request client.

## OWASP API Security Top 10 Defense Mapping

| OWASP API Risk | Specific Threat | Implemented Defense in FasoSkills |
| :--- | :--- | :--- |
| **API1:2023 - BOLA** | User tampering with URL IDs to modify another user's quote or request. | Systematic object-level ownership verification in service layer using verified JWT claims (`req.user.id`). |
| **API2:2023 - Broken Authentication** | Session hijacking, credential stuffing, stolen refresh tokens. | Short-lived access JWTs (15m), hashed rotating refresh tokens (7d), brute-force rate limiting on auth routes. |
| **API3:2023 - BOPLA** | Malicious client injecting `role: admin` or modifying pricing fields. | Strict Zod validation schemas rejecting all undeclared payload properties. |
| **API4:2023 - Unrestricted Resource Consumption** | DoS attacks through unbounded queries or heavy requests. | `express-rate-limit` middleware, 100kb payload size cap, and strict server-side pagination (`limit <= 50`). |
| **API5:2023 - BFLA** | Regular user invoking administrative verification or suspension routes. | `requireAdminRole` and `requirePermission` middlewares guarding all `/api/admin/*` endpoints. |

<div class="pagebreak"></div>

# D. State Management : Two BLoCs in Detail

## 1. `ArtisanListBloc` (Debounced Search & Directory)

- **Events:**
  - `LoadArtisans` : Initial fetch or category filter change.
  - `SearchQueryChanged(query)` : User typing in search input field.
  - `RefreshArtisans` : Pull-to-refresh action.
- **States:**
  - `ArtisanListInitial` : Uninitialized state.
  - `ArtisanListLoading` : Shimmer loading skeleton displayed.
  - `ArtisanListLoaded(artisans, hasReachedMax, selectedCategory, query)` : Content displayed.
  - `ArtisanListError(message)` : Error banner displayed with retry button.
- **Event Transformer:** Utilizes `debounce(Duration(milliseconds: 300))` on `SearchQueryChanged`. Rather than firing API requests on every single keystroke, the transformer waits for a 300ms pause in user typing, drastically minimizing backend bandwidth and query load.
- **Interactions:** Triggered by `ExplorerScreen`; calls `ArtisanRepository.getArtisans()`; receives `Result<List<ArtisanProfile>>`; emits states consumed by `BlocBuilder`.

## 2. `RequestBloc` (Optimistic Updates with Rollback)

- **Events:**
  - `LoadMyRequests` : Loads customer requests from repository.
  - `CreateRequestSubmitted(...)` : Submits new request payload.
  - `CancelRequestOptimistic(requestId)` : Cancels request with instant UI feedback.
- **States:**
  - `RequestInitial`, `RequestLoading`, `RequestLoaded(requests)`, `RequestError(message)`.
- **Optimistic Update & Rollback Mechanism:** When the user taps "Cancel Request", the BLoC immediately updates its local state list by marking the request status as `cancelled` before dispatching the HTTP call. The UI reflects the cancellation with zero perceptible latency. The BLoC preserves a deep clone of the previous request list. If the network drops or the server returns an error, the BLoC immediately rolls back to the previous list state and emits an error notification informing the user.


<div class="pagebreak"></div>

# E. Testing and Quality Assurance

## Automated Test Coverage

| Level | Tool | Test Count | Target Scope |
| :--- | :--- | :---: | :--- |
| **API Integration** | Vitest + Supertest | **71 tests** | Auth, token rotation, BOLA isolation, quote lifecycle, moderation, claims, RBAC, audit log, OTP reset |
| **Flutter Unit / BLoC** | `flutter_test`, `bloc_test` | **22 tests** | `AuthBloc` (roles, sessions), `RequestBloc` (optimistic rollback), `PasswordResetCubit`, `SecureStorageService` |
| **Flutter Render** | `flutter_test` | **52 tests** | 2 screen resolutions (320×568, 390×844) across 26 screens/states: customer, artisan, admin, dark mode |
| **Static Analysis** | `flutter analyze` | Clean | `flutter_lints` rules enforced, zero errors, zero warnings |
| **Type-checking** | `tsc --noEmit` | Clean | TypeScript strict mode validated across backend |

**Untested Areas:** Real WebSocket connections (due to in-memory port binding constraints in Vitest); camera image picker; long-term token expiration TTLs.

# F. Advanced Feature: Real-Time WebSockets

## Architecture and Implementation

FasoSkills incorporates bidirectional real-time communication via WebSockets (`/ws`) connected to the Node.js HTTP server:
- **Authentication:** WebSockets require an access token passed as a query parameter (`/ws?token=<jwt>`). The connection is rejected if the token is invalid or expired.
- **Room Subscriptions:** Clients join rooms scoped to their user ID (`user:<userId>`) and active conversation threads (`chat:<conversationId>`).
- **Live Event Dispatch:**
  - When an artisan submits a quote, an event is pushed instantly to the client's open request view without requiring screen refreshes.
  - Live chat messages appear immediately on the recipient's screen.
  - Administrative verifications broadcast real-time badge updates.

## Technical Difficulties and Solutions

1. **Connection Drops on Mobile Networks:** Mobile transitions (e.g., Wi-Fi to cellular) cause abrupt socket disconnections.  
   *Solution:* Built an exponential backoff auto-reconnect strategy (reconnect attempts interval doubling from 2s up to 32s) combined with a fallback REST synchronization on reconnect.
2. **Concurrent State Mutations:** Race conditions between HTTP response processing and WebSocket event pushes.  
   *Solution:* Integrated idempotency keys on incoming message events to drop duplicate payloads.

<div class="pagebreak"></div>

# G. Retrospective Technical Decisions

If we were to restart the project today, the team would approach three decisions differently:

1. **Unified Monorepo Architecture from Day One:** Initially, the team explored splitting the administration console into a standalone Flutter project. While modular, this created duplicate network logic and complicated shared dependency maintenance. Reintegrating the admin features directly into `app/lib/features/admin/` significantly simplified maintenance and build pipelines.
2. **Adopting Code-Generated Models (Freezed):** Hand-writing DTO copy methods and JSON serialization logic across Flutter entities required extensive boilerplate. Utilizing Freezed with `json_serializable` would have accelerated domain modeling and eliminated manual serialization bugs.
3. **Dedicated Cloud Storage for File Uploads:** Uploading portfolio photos and identity documents currently relies on Base64 strings or direct backend multipart processing. Implementing pre-signed Amazon S3 or Cloudinary upload URLs would reduce server CPU overhead and enhance media streaming performance.

# H. Individual Team Contributions

### Cedric YAMEOGO
**Role:** Team Lead & App Lead  
*Contributions:* Architected the Clean Architecture foundation of the mobile application and established the Feature-First directory structure. Implemented the core networking client (`api_client.dart`) with thread-safe token refreshing, secure storage integration, and declarative GoRouter route guards. Developed the customer and artisan screens, integrated real-time WebSocket listeners, and configured Android release builds with launcher branding.  
*Key Commits & PRs:* Direct commits on `main` managing monorepo integration, release configurations, and Flutter test suites.

### Prisca Nana
**Role:** API Lead & Security  
*Contributions:* Designed the Node.js REST API architecture, created Mongoose data models with strict Zod validation schemas, and implemented the quote submission and approval lifecycles. Authored the Vitest integration testing suite covering authentication, token rotation, and BOLA security defenses. Integrated the WebSocket server hub (`ws-server.ts`) for real-time quote notifications.  
*Key Commits & PRs:* Branch `prisca/fasoskill-contribution` merged via commit `41fbab1` ("feat: secure quotes and websocket access").

### Aman YABRE
**Role:** Quality Lead & Admin Lead  
*Contributions:* Built the complete administrative suite across backend and frontend, including the 10 operational admin modules, granular RBAC permission middlewares (`requireAdminRole`, `requirePermission`), dispute claim handling, and immutable audit logging. Implemented administrative BLoCs (`AdminDashboardBloc`, `AdminArtisansBloc`) and developed corresponding unit and integration tests.  
*Key Commits & PRs:* Pull Requests <a href="https://github.com/Christ-Cedric/fasoskiilsvf/pull/1">#1</a> and <a href="https://github.com/Christ-Cedric/fasoskiilsvf/pull/2">#2</a> (branch `feature/backend-admin`).

### GRACE BAMOUNI
**Role:** Product / UX Lead & Documentation  
*Contributions:* Formulated user personas, product specifications, and prioritized User Stories. Designed user journeys and managed empty, loading, error, and content UI states across screens. Authored the core academic deliverables (Design Document, Final Engineering Report, and Presentation Slides) and coordinated presentation rehearsals.  
*Key Contributions:* Academic documentation management and design artifacts under `docs/`.

<div class="pagebreak"></div>

# Appendix: Project Onboarding Guide

## Running the Project Locally

| Objective | Terminal Command | Description |
| :--- | :--- | :--- |
| **Full Stack with Docker** | `cp .env.docker.example .env && docker compose up -d --build` | Boots MongoDB, API (port 8000), Mailpit (8025), Web App (8080) |
| **Seed Demo Data** | `docker compose --profile seed run --rm seed` | Populates demo users, categories, requests, quotes, and chats |
| **API without Docker** | `cd api && npm install && cp .env.example .env && npm run seed && npm run dev` | Runs API on `http://localhost:8000` (requires local MongoDB) |
| **API Tests** | `cd api && npm test` | Runs 71 integration tests against in-memory MongoDB |
| **Flutter App** | `cd app && flutter pub get && flutter run` | Launches app with default configuration pointing to Cloud API |
| **Flutter Tests** | `cd app && flutter analyze && flutter test` | Executes 74 unit, BLoC, and multi-screen render tests |
| **Rebuild PDF Deliverables** | `cd docs/src && npm install && node build.mjs` | Regenerates `design.pdf`, `report.pdf`, and `slides.pdf` |

## Environment Variables Configuration

| Variable Key | Purpose | Notes |
| :--- | :--- | :--- |
| `MONGODB_URI` | MongoDB Connection String | Set to MongoDB Atlas cluster URI in production |
| `JWT_ACCESS_SECRET` | Secret key for signing Access Tokens | Must be at least 32 characters long |
| `JWT_REFRESH_SECRET` | Secret key for signing Refresh Tokens | Must be distinct from access secret |
| `JWT_ACCESS_EXPIRES_IN` | Access Token validity duration | Default: `15m` |
| `JWT_REFRESH_EXPIRES_IN`| Refresh Token validity duration | Default: `7d` |
| `SMTP_HOST`, `SMTP_PORT`| SMTP Mail Server configuration | Used for email OTP password recovery codes |

## Seeded Demo Test Accounts (Password: `Password123!`)

| User Role | Email Address | Description |
| :--- | :--- | :--- |
| **Super Administrator** | `admin@fasoskills.bf` | Full administrative rights, settings, and user management |
| **Moderator** | `moderateur@fasoskills.bf` | Scoped permissions (`MODERATOR` role) for validation and claims |
| **Customers** | `client1@fasoskills.bf`, `client2@fasoskills.bf` | Active customer accounts with published requests |
| **Verified Artisans** | `artisan1@fasoskills.bf`, `artisan2@fasoskills.bf` | Plumber & Electrician accounts holding Verified badges |
| **Pending Artisan** | `artisan3@fasoskills.bf` | Artisan account awaiting credential validation in admin console |
