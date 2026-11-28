<div class="cover">
<div class="kicker">Milestone 1 · Design Document</div>
<div class="title">FasoSkills</div>
<div class="subtitle">Platform connecting customers with local artisans in Burkina Faso</div>
<div class="team"><span>Cedric YAMEOGO</span><span>Prisca Nana</span><span>Aman YABRE</span><span>GRACE BAMOUNI</span></div>
<div class="meta">Topic T18 — HomeService : Local Artisans Marketplace<br>Advanced Mobile Development · Year 3 · Burkina Institute of Technology<br>Instructor: Dr Lebian Wilfried NIKIEMA · November 2026</div>
</div>

<div class="pagebreak"></div>

# A. Product

## Context and Problem Statement

In Burkina Faso, finding a plumber, electrician, or carpenter still relies heavily on informal word-of-mouth. Customers have little means to assess an artisan's reliability, pricing and deadlines are agreed upon orally, and no formal record tracks the agreement. Conversely, skilled artisans struggle to gain visibility beyond their immediate personal circle and face difficulties in proving their qualifications.

**Problem Statement:** How can a household quickly find a reliable local artisan, obtain written and comparable quotes, and track the job, while providing artisans with verifiable visibility and credibility?

## Proposed Solution

FasoSkills is a Flutter mobile application backed by a Node.js REST API. The customer posts a job request; artisans specializing in the relevant trade submit priced quotes (amount in XOF, timeline); the customer accepts a single quote, chats with the artisan via real-time messaging, confirms job completion, and rates the artisan. An administration console, integrated into the same app and restricted to the `admin` role, verifies artisans' credentials ("Verified" badge) and moderates platform activities.

## Objectives

| Objective | Success Indicator |
| :--- | :--- |
| Connect local customers and artisans | Search by trade, name, and city; comprehensive profiles |
| Ensure transparent and comparable pricing | Written quotes, exactly one accepted per request |
| Build institutional trust | Verified badge after document inspection; reviews tied to completed jobs |
| Deliver fast real-time responsiveness | Quotes, acceptances, and messages delivered via WebSockets |
| Enforce strict security and quality | Role-based and object-level access control, automated tests, CI pipeline |

## System Actors

| Actor | Technical Role | Primary Permissions |
| :--- | :--- | :--- |
| Visitor | — | Register, log in, request password reset |
| Customer | `client` | Search, publish, and cancel requests; compare and accept quotes; chat; review |
| Artisan | `artisan` | Manage profile, view trade-specific requests, submit or withdraw quotes, track jobs |
| Administrator | `admin` + adminRole | Verify artisans, manage users, categories, requests, and claims; moderate; view audit logs |

Administrators are governed by granular administrative roles: `SUPER_ADMIN` (full privileges, system settings, admin accounts management), `ADMIN`, `MODERATOR`, or `SUPPORT` (scoped permissions per module).

## User Stories

<table class="compact">
<thead><tr><th>ID</th><th>As a…</th><th>I want to…</th><th>So that…</th><th>Priority</th></tr></thead>
<tbody>
<tr><td>US01</td><td>visitor</td><td>create a customer or artisan account</td><td>access the platform</td><td>Must</td></tr>
<tr><td>US02</td><td>user</td><td>log in and remain authenticated via token rotation</td><td>avoid re-entering credentials repeatedly</td><td>Must</td></tr>
<tr><td>US03</td><td>user</td><td>log out securely</td><td>revoke my active session</td><td>Must</td></tr>
<tr><td>US04</td><td>customer</td><td>search artisans by name, specialty, or category</td><td>find the right professional</td><td>Must</td></tr>
<tr><td>US05</td><td>customer</td><td>view an artisan's profile (rating, reviews, verified badge)</td><td>assess their reliability</td><td>Must</td></tr>
<tr><td>US06</td><td>customer</td><td>publish a job request (trade, title, description, city)</td><td>receive competitive quotes</td><td>Must</td></tr>
<tr><td>US07</td><td>customer</td><td>cancel my job request</td><td>withdraw an unneeded request</td><td>Must</td></tr>
<tr><td>US08</td><td>artisan</td><td>browse open job requests matching my trade</td><td>discover work opportunities</td><td>Must</td></tr>
<tr><td>US09</td><td>artisan</td><td>submit a quote (amount, completion timeline, message)</td><td>bid for available jobs</td><td>Must</td></tr>
<tr><td>US10</td><td>customer</td><td>view quotes submitted for my requests exclusively</td><td>compare bids without exposing them publicly</td><td>Must</td></tr>
<tr><td>US11</td><td>customer</td><td>accept one quote</td><td>engage the artisan (competing bids are automatically declined)</td><td>Must</td></tr>
<tr><td>US12</td><td>customer</td><td>rate the artisan after a completed job</td><td>inform other platform customers</td><td>Must</td></tr>
<tr><td>US13</td><td>administrator</td><td>verify or reject an artisan after inspecting credentials</td><td>guarantee platform trust</td><td>Must</td></tr>
<tr><td>US14</td><td>customer / artisan</td><td>exchange real-time messages</td><td>coordinate on-site interventions</td><td>Should</td></tr>
<tr><td>US15</td><td>user</td><td>reset forgotten password via email OTP code</td><td>recover account access autonomously</td><td>Should</td></tr>
<tr><td>US16</td><td>user</td><td>update profile details and upload an avatar</td><td>personalize my account</td><td>Should</td></tr>
<tr><td>US17</td><td>artisan</td><td>withdraw a submitted quote before customer acceptance</td><td>correct or cancel an offer</td><td>Should</td></tr>
<tr><td>US18</td><td>artisan</td><td>mark an active mission as completed</td><td>signal work completion to customer</td><td>Should</td></tr>
<tr><td>US19</td><td>administrator</td><td>suspend a fraudulent or abusive user account</td><td>protect users and platform integrity</td><td>Should</td></tr>
<tr><td>US20</td><td>customer</td><td>attach photos to a job request</td><td>illustrate technical repair requirements</td><td>Could</td></tr>
</tbody>
</table>

# B. Data Model

The MongoDB database is modeled with Mongoose under TypeScript. It enforces validation, enum checks, and performance indexing.

## Collections, Fields, and Relationships

<table class="compact">
<thead><tr><th>Collection</th><th>Main Fields</th><th>References / Links</th></tr></thead>
<tbody>
<tr><td><code>users</code></td><td>email, passwordHash, fullName, phone, role (<code>client</code>, <code>artisan</code>, <code>admin</code>), adminRole (<code>SUPER_ADMIN</code>, <code>ADMIN</code>, <code>MODERATOR</code>, <code>SUPPORT</code>), permissions[], isVerified, isSuspended, suspendedReason, suspendedAt, suspendedBy, refreshTokens[], avatarUrl, createdAt</td><td><code>suspendedBy</code> → <code>users._id</code></td></tr>
<tr><td><code>categories</code></td><td>name, slug, icon, description, isActive, createdAt</td><td>—</td></tr>
<tr><td><code>artisanprofiles</code></td><td>userId, specialty, bio, experienceYears, hourlyRate, city, address, rating, reviewCount, isVerified, verifiedAt, idDocumentUrl, portfolio[], createdAt</td><td><code>userId</code> → <code>users._id</code> (1:1)</td></tr>
<tr><td><code>servicerequests</code></td><td>clientId, artisanId, title, description, category, city, address, photos[], status (<code>pending</code>, <code>in_progress</code>, <code>completed</code>, <code>cancelled</code>), acceptedQuoteId, completedAt, createdAt</td><td><code>clientId</code>, <code>artisanId</code> → <code>users._id</code><br><code>acceptedQuoteId</code> → <code>quotes._id</code></td></tr>
<tr><td><code>quotes</code></td><td>requestId, artisanId, amount, estimatedDays, message, status (<code>pending</code>, <code>accepted</code>, <code>rejected</code>, <code>withdrawn</code>), createdAt</td><td><code>requestId</code> → <code>servicerequests._id</code><br><code>artisanId</code> → <code>users._id</code></td></tr>
<tr><td><code>reviews</code></td><td>requestId, clientId, artisanId, rating (1–5), comment, createdAt</td><td><code>requestId</code> → <code>servicerequests._id</code><br><code>clientId</code>, <code>artisanId</code> → <code>users._id</code></td></tr>
<tr><td><code>conversations</code></td><td>participants[], lastMessageText, lastMessageAt, unreadCounts</td><td><code>participants</code> → <code>users._id</code></td></tr>
<tr><td><code>messages</code></td><td>conversationId, senderId, text, isRead, createdAt</td><td><code>conversationId</code> → <code>conversations._id</code><br><code>senderId</code> → <code>users._id</code></td></tr>
<tr><td><code>notifications</code></td><td>userId, title, body, type, data, isRead, createdAt</td><td><code>userId</code> → <code>users._id</code></td></tr>
<tr><td><code>reports</code></td><td>reporterId, targetType (<code>request</code>, <code>review</code>, <code>message</code>), targetId, reason, details, status (<code>pending</code>, <code>reviewed</code>, <code>dismissed</code>), resolvedBy, resolutionNotes, createdAt</td><td><code>reporterId</code>, <code>resolvedBy</code> → <code>users._id</code></td></tr>
<tr><td><code>claims</code></td><td>claimNumber, plaintiffId, defendantId, requestId, category, description, priority, status, assignedTo, internalNotes[], decision, createdAt</td><td><code>plaintiffId</code>, <code>defendantId</code>, <code>assignedTo</code> → <code>users._id</code><br><code>requestId</code> → <code>servicerequests._id</code></td></tr>
<tr><td><code>auditlogs</code></td><td>adminId, adminEmail, actorRole, action, module, description, targetId, ip, status, metadata, createdAt</td><td><code>adminId</code> → <code>users._id</code></td></tr>
<tr><td><code>platformsettings</code></td><td>platformName, commissionRate, supportEmail, maintenanceMode, allowedCities[], updatedAt, updatedBy</td><td><code>updatedBy</code> → <code>users._id</code></td></tr>
</tbody>
</table>

## Embed vs. Reference Decisions

| Parent Data | Child Data | Strategy | Technical Justification |
| :--- | :--- | :--- | :--- |
| `User` | Refresh tokens | **Embed** | Lifecycle strictly bound to user; 1-to-few array; immediate revocation upon logout |
| `User` | `ArtisanProfile` | **Reference** | Only artisans have profiles; cleanly separates auth from commercial identity |
| `ServiceRequest` | `Quotes` | **Reference** | Quotes are queried independently; prevents document growth; handles atomic acceptance |
| `ServiceRequest` | Photos | **Embed** | URLs stored as simple strings (max 5); always displayed alongside the request |
| `Review` | `ServiceRequest` | **Reference** | Exactly 1 review per completed job; avoids bloat in requests collection |
| `Conversation` | `Messages` | **Reference** | Chat threads grow unbounded; avoids hitting MongoDB 16MB document size limit |
| `Claim` | Internal notes | **Embed** | Administrative notes are accessed strictly within claim context; limited volume |

## MongoDB Indexes

| Collection | Indexed Fields | Type | Purpose |
| :--- | :--- | :--- | :--- |
| `users` | `email` | Unique | Fast authentication lookup; guarantees email uniqueness |
| `users` | `role`, `createdAt` | Compound | Filter and paginate users by role |
| `categories` | `slug` | Unique | URL routing and clean category lookups |
| `artisanprofiles` | `userId` | Unique | 1:1 relationship integrity with `users` collection |
| `artisanprofiles` | `category`, `isVerified`, `rating` | Compound | Fast, filtered search queries in artisan directory |
| `servicerequests` | `clientId`, `status`, `createdAt` | Compound | Lists client's own requests efficiently |
| `servicerequests` | `category`, `status`, `city` | Compound | Feeds artisan job board queries |
| `quotes` | `requestId`, `artisanId` | Compound Unique | Enforces 1 quote per artisan per job request |
| `reviews` | `requestId` | Unique | Guarantees exactly 1 review per completed mission |
| `reviews` | `artisanId`, `createdAt` | Compound | Computes artisan public ratings efficiently |
| `auditlogs` | `createdAt`, `module`, `action` | Compound | Fast administrative audit log filtering |

# C. API

All routes are prefixed by `/api`. The table below lists the essential endpoints of the platform:

<table class="compact">
<thead><tr><th>Method</th><th>Path</th><th>Allowed Roles</th><th>Success</th><th>Main Errors</th><th>Authorization Rules</th></tr></thead>
<tbody>
<tr><td><code>POST</code></td><td>/auth/register</td><td>public</td><td>201</td><td>400, 409</td><td>Password ≥ 6 chars, email/phone uniqueness</td></tr>
<tr><td><code>POST</code></td><td>/auth/login</td><td>public</td><td>200</td><td>401</td><td>Returns short-lived access JWT (15m) + rotating refresh token (7d)</td></tr>
<tr><td><code>POST</code></td><td>/auth/refresh</td><td>public</td><td>200</td><td>401</td><td>Validates hashed token, issues new pair, revokes old token</td></tr>
<tr><td><code>POST</code></td><td>/auth/logout</td><td>authenticated</td><td>200</td><td>401</td><td>Revokes current refresh token</td></tr>
<tr><td><code>POST</code></td><td>/auth/forgot-password</td><td>public</td><td>200</td><td>400</td><td>Sends 6-digit OTP code to verified account email</td></tr>
<tr><td><code>POST</code></td><td>/auth/reset-password</td><td>public</td><td>200</td><td>400</td><td>Validates OTP code, updates password, closes all sessions</td></tr>
<tr><td><code>GET</code></td><td>/categories</td><td>public</td><td>200</td><td>—</td><td>Active trades and service categories list</td></tr>
<tr><td><code>GET</code></td><td>/artisans</td><td>public</td><td>200</td><td>—</td><td>Filterable search (category, trade, city), paginated</td></tr>
<tr><td><code>GET</code></td><td>/artisans/:id</td><td>public</td><td>200</td><td>404</td><td>Full profile, portfolio, reviews, verified badge</td></tr>
<tr><td><code>POST</code></td><td>/requests</td><td><code>client</code></td><td>201</td><td>400, 422</td><td>Creates job request, notifies matching artisans via WS</td></tr>
<tr><td><code>GET</code></td><td>/requests/my</td><td><code>client</code></td><td>200</td><td>401</td><td>Scoped strictly to authenticated client (<code>clientId = user.id</code>)</td></tr>
<tr><td><code>PATCH</code></td><td>/requests/:id/cancel</td><td><code>client</code></td><td>200</td><td>403, 404</td><td>Only request owner can cancel; disallowed once work begins</td></tr>
<tr><td><code>GET</code></td><td>/requests/available</td><td><code>artisan</code></td><td>200</td><td>401</td><td>Open requests matching artisan's registered trade and city</td></tr>
<tr><td><code>POST</code></td><td>/requests/:id/quotes</td><td><code>artisan</code></td><td>201</td><td>400, 409</td><td>Artisan submits bid; duplicate submissions rejected</td></tr>
<tr><td><code>GET</code></td><td>/requests/:id/quotes</td><td><code>client</code>, <code>artisan</code></td><td>200</td><td>403, 404</td><td>Client sees all bids; artisan sees only their own bid</td></tr>
<tr><td><code>POST</code></td><td>/quotes/:id/accept</td><td><code>client</code></td><td>200</td><td>403, 404</td><td>Atomic acceptance: marks job in-progress, rejects others</td></tr>
<tr><td><code>PATCH</code></td><td>/requests/:id/complete</td><td><code>artisan</code></td><td>200</td><td>403, 404</td><td>Assigned artisan flags intervention as completed</td></tr>
<tr><td><code>POST</code></td><td>/reviews</td><td><code>client</code></td><td>201</td><td>400, 403</td><td>Customer rates artisan (1-5); strictly post-completion</td></tr>
<tr><td><code>GET</code></td><td>/admin/stats</td><td><code>admin</code></td><td>200</td><td>403</td><td>Executive KPI dashboard and stats (requires adminRole)</td></tr>
<tr><td><code>GET</code></td><td>/admin/users</td><td><code>admin</code> (<code>users.read</code>)</td><td>200</td><td>403</td><td>Paginated users list, search and role/status filters</td></tr>
<tr><td><code>PATCH</code></td><td>/admin/users/:id/status</td><td><code>admin</code> (<code>users.suspend</code>)</td><td>200</td><td>403, 404</td><td>Suspends/reactivates user; requires mandatory audit reason</td></tr>
<tr><td><code>POST</code></td><td>/admin/artisans/:id/verify</td><td><code>admin</code> (<code>artisans.verify</code>)</td><td>200</td><td>403, 404</td><td>Inspects credentials and awards official Verified badge</td></tr>
<tr><td><code>GET</code></td><td>/admin/audit-logs</td><td><code>admin</code> (<code>audit.read</code>)</td><td>200</td><td>403</td><td>Immutable administrative audit trail query</td></tr>
</tbody>
</table>

# D. Application

## Functional Wireframes

```
┌─────────────────────────┐  ┌─────────────────────────┐  ┌─────────────────────────┐
│ FasoSkills     [Avatar] │  │ ← Artisan Profile       │  │ ← Request Details       │
│ [ Search artisan, trade]│  │ [Photo] Oumar SAWADOGO  │  │ Leaking pipe under sink │
│ ─────────────────────── │  │ ★ 4.8 (12) [Verified]   │  │ Status: [In Progress]   │
│ Categories:             │  │ Specialty: Plumber      │  │ Artisan: Oumar SAWADOGO │
│ [Plumb] [Elect] [Carp]  │  │ City: Koudougou         │  │ Agreed Quote: 25,000 XOF│
│ ─────────────────────── │  │ ─────────────────────── │  │ ─────────────────────── │
│ Available Artisans:     │  │ Bio & Experience...     │  │ [ Chat with Artisan ]   │
│ • Oumar S. (Plumber)    │  │ Verified Credentials    │  │ [ Confirm Completion ]  │
│ • Moussa K. (Electric)  │  │ [ Request a Quote ]     │  │ [ Leave a Review ]      │
└─────────────────────────┘  └─────────────────────────┘  └─────────────────────────┘
```

## Navigation Structure

```
                         Splash / Auth Check
                                  │
          ┌───────────────────────┴───────────────────────┐
          ▼                                               ▼
     (Signed Out)                                    (Signed In)
    /login · /register                        Route Guard based on Role
          │                                               │
          │                   ┌───────────────────────────┼───────────────────────────┐
          ▼                   ▼                           ▼                           ▼
    /forgot-password       Client Space             Artisan Space                Admin Space
                         /client/home             /artisan/home               /admin/dashboard
                         /client/search           /artisan/requests           /admin/users
                         /client/requests         /artisan/missions           /admin/artisans
                         /client/chat             /artisan/chat               /admin/audit-logs
                         /client/profile          /artisan/profile            /admin/settings
```

## Feature Set and Associated BLoCs

| Feature Module | Dedicated BLoC / Cubit | Managed Events and State Transitions |
| :--- | :--- | :--- |
| Authentication | `AuthBloc` | AuthStatus, LoginSubmitted, RegisterSubmitted, LogoutRequested |
| Password Reset | `PasswordResetCubit` | requestCode, verifyCode, resetPassword |
| Artisan Directory | `ArtisanListBloc` | LoadArtisans, SearchQueryChanged (debounced 300ms), RefreshArtisans |
| Customer Requests | `RequestBloc`, `RequestDetailCubit` | LoadMyRequests, CreateRequestSubmitted, CancelRequestOptimistic |
| Artisan Job Board | `ArtisanWorkCubit` | Load requests, quotes and active missions; live WebSocket sync |
| Real-Time Messaging | `ConversationsCubit`, `ChatBloc` | Load thread, send message, instant WebSocket receive |
| Notifications | `NotificationsCubit` | Load notifications, mark as read, real-time push events |
| Administration | `AdminDashboardBloc`, `AdminArtisansBloc`, `CategoriesBloc`, `ModerationBloc` | KPI statistics, artisan verification, categories, reports, audit |

# E. Architecture

## System Overview

<div class="diagram">
  <div class="layer"><div class="box fill" style="width:520px"><b>FasoSkills Flutter Application (Android · iOS · Web)</b><span>Client, Artisan, and Admin spaces · BLoC · go_router · get_it</span></div></div>
  <div class="arrow">▼ HTTPS REST (JSON, JWT Bearer) &nbsp;·&nbsp; Authenticated WebSocket /ws ▼</div>
  <div class="layer"><div class="box dark" style="width:520px"><b>FasoSkills API — Node.js 24 · Express 5 · TypeScript</b><span>routes → Zod validation → controllers → services → models · Helmet · CORS · rate limiting · RBAC</span></div></div>
  <div class="layer">
    <div class="box" style="width:170px"><b>MongoDB</b><span>Atlas (Production) · Local (Docker)</span></div>
    <div class="box" style="width:170px"><b>SMTP Gateway</b><span>Email OTP security codes</span></div>
    <div class="box" style="width:170px"><b>GitHub Actions</b><span>Automated tests & linting on push</span></div>
  </div>
</div>

## Clean Architecture Layers: "My Requests" Feature

<div class="diagram">
  <div class="layer">
    <div class="box"><b>presentation</b><span>MyRequestsScreen<br>RequestDetailScreen</span></div><div class="harrow">⇄</div>
    <div class="box"><b>BLoC</b><span>RequestBloc<br>events → states</span></div><div class="harrow">→</div>
    <div class="box soft"><b>domain</b><span>RequestRepository (contract)<br>ServiceRequest, Quote</span></div><div class="harrow">←</div>
    <div class="box"><b>data</b><span>RequestRepositoryImpl<br>→ Result&lt;T&gt; / Failure</span></div><div class="harrow">→</div>
    <div class="box dark"><b>core</b><span>ApiClient (HTTP, JWT)<br>WebSocketClient</span></div>
  </div>
</div>

The `domain` layer is written in pure Dart (zero Flutter or HTTP imports); `data` handles network caching and maps failures to `Result`; UI widgets only consume the BLoC injected via `get_it`.

# F. Project Planning

## Team Responsibilities

Based on the official task allocation approved by the team:

| Team Member | Primary Responsibility |
| :--- | :--- |
| Cedric YAMEOGO | Mobile App Lead: Client and Artisan spaces, Core network, Token refresh safety |
| Prisca Nana | API Lead: REST backend, Mongoose data models, Real-time WebSockets, Vitest suite |
| Aman YABRE | Quality Lead: Administration console, RBAC security, Audit logs, Disputes, BLoC tests |
| GRACE BAMOUNI | Product / UX Lead: Documentation, academic deliverables (design, report, slides), UI accessibility |

## Project Milestones

| Milestone | Expected Deliverables |
| :--- | :--- |
| M1 — Design | This document: product scope, data model, API endpoints, app layout, architecture, planning |
| M2 — Walking Skeleton | End-to-end authentication (login/register/refresh), artisan listing, CI pipeline, API deployed |
| M3 — Feature Complete | Full T18 business rules, quote lifecycle, automated tests for API and BLoCs |
| M4 — Final Release | Real-time chat, admin console, engineering report, APK release v1.0.0, live Cloud API, demo video |

## Technical and Organizational Risks

| Risk Description | Category | Severity / Likelihood | Mitigation Strategy |
| :--- | :--- | :--- | :--- |
| Unstable mobile connectivity | Technical | High / High | Cache-then-network strategy, connection timeouts, UI retry buttons |
| WebSocket disconnection | Technical | Medium / Medium | Exponential backoff reconnection (2s to 32s); fallback data sync via REST |
| Concurrent quote acceptance | Technical | High / Low | Server-side atomic updates: first confirmed acceptance locks the request |
| Secret leakage | Security | Critical / Low | Strict `.env` gitignoring, sanitized `.env.example`, Zod startup validation |
| Cloud hosting spindown (Render/Atlas) | Technical | High / Medium | Proactive health-check keepalive, local Docker fallback setup for demo |
| Workload imbalance | Organizational | High / Medium | Cross-peer code reviews; every member defends overall system architecture |
| Git merge conflicts | Organizational | Medium / Medium | Feature branching, pull requests, automated GitHub Actions checks |
