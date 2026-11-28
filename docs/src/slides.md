---
marp: true
size: 16:9
paginate: true
lang: en
title: FasoSkills — Project Presentation
author: Cedric YAMEOGO, Prisca Nana, Aman YABRE, GRACE BAMOUNI
footer: 'FasoSkills · Topic T18 · Advanced Mobile Development'
style: |
  /* ---------- FasoSkills theme (16:9, 1280x720) ---------- */
  :root {
    --blue: #2563EB;
    --blue-dark: #1E3A8A;
    --navy: #0F172A;
    --ink: #1E293B;
    --muted: #64748B;
    --soft: #EFF4FF;
    --line: #DBE4F5;
    --green: #16A34A;
    --orange: #EA580C;
  }
  section {
    width: 1280px;
    height: 720px;
    box-sizing: border-box;
    padding: 56px 72px 64px;
    font-family: 'Inter', 'Helvetica Neue', Arial, sans-serif;
    font-size: 24px;
    line-height: 1.45;
    color: var(--ink);
    background: #FFFFFF;
    display: flex;
    flex-direction: column;
    justify-content: flex-start;
  }
  section::before {
    content: '';
    position: absolute;
    left: 0; top: 0;
    width: 100%; height: 8px;
    background: linear-gradient(90deg, var(--blue-dark), var(--blue));
  }
  h1 {
    font-size: 40px;
    line-height: 1.15;
    color: var(--navy);
    margin: 0 0 6px;
    font-weight: 800;
    letter-spacing: -0.5px;
  }
  h2 {
    font-size: 21px;
    color: var(--blue);
    font-weight: 600;
    margin: 0 0 26px;
  }
  h3 { font-size: 23px; color: var(--navy); margin: 0 0 8px; }
  p { margin: 0 0 12px; }
  ul { margin: 0; padding-left: 26px; }
  li { margin: 6px 0; }
  li::marker { color: var(--blue); }
  strong { color: var(--navy); }
  table { border-collapse: collapse; font-size: 22px; width: 100%; display: table !important; table-layout: auto; }
  th { background: var(--blue); color: #fff; text-align: left; padding: 12px 18px; }
  td { padding: 11px 18px; border-bottom: 1px solid var(--line); }
  tr:nth-child(even) td { background: #F8FAFF; }
  footer {
    left: 72px; bottom: 22px;
    font-size: 13px; color: var(--muted);
  }
  section::after {
    right: 64px; bottom: 20px;
    font-size: 14px; font-weight: 700;
    color: var(--blue);
  }

  /* ---------- layout helpers ---------- */
  .row { display: flex; gap: 28px; align-items: flex-start; }
  .row.center { justify-content: center; align-items: center; }
  .col { flex: 1; min-width: 0; }
  .grow { flex: 1; min-height: 0; }
  .card {
    background: var(--soft);
    border: 1px solid var(--line);
    border-radius: 18px;
    padding: 28px 30px;
  }
  .card h3 { margin-bottom: 10px; font-size: 26px; }
  .card p, .card li { font-size: 22px; color: var(--ink); }
  .tag {
    display: inline-block; font-size: 16px; font-weight: 700;
    padding: 3px 12px; border-radius: 999px;
    background: #DBEAFE; color: var(--blue-dark); margin-bottom: 10px;
  }
  .tag.green { background: #DCFCE7; color: #166534; }
  .tag.orange { background: #FFEDD5; color: #9A3412; }
  .muted { color: var(--muted); }
  .small { font-size: 19px; }
  .caption { font-size: 16px; color: var(--muted); text-align: center; margin-top: 10px; }

  /* phone captures (780x1688 source, ratio 0.462) */
  .phones { display: flex; gap: 34px; justify-content: center; align-items: flex-start; }
  .phone { text-align: center; }
  .phone img {
    height: 410px; width: auto; display: block; margin: 0 auto;
    border-radius: 26px; border: 7px solid var(--navy);
    box-shadow: 0 12px 28px rgba(15, 23, 42, 0.18);
    background: #fff;
  }
  .phone .caption { margin-top: 12px; font-weight: 600; color: var(--ink); }

  /* desktop captures (2880x1800 source, ratio 1.6) */
  .screen img {
    display: block; margin: 0 auto;
    border-radius: 12px; border: 1px solid var(--line);
    box-shadow: 0 12px 28px rgba(15, 23, 42, 0.14);
  }
  .screen.full img { height: 450px; width: auto; }
  .screen.half img { width: 540px; height: auto; }
  .media { display: flex; gap: 32px; align-items: center; }

  /* cover special */
  section.cover {
    background: linear-gradient(135deg, #0F172A 0%, #1E3A8A 65%, #2563EB 100%);
    color: #fff;
    justify-content: center;
    padding: 72px 96px;
  }
  section.cover::before { display: none; }
  section.cover h1 { color: #fff; font-size: 58px; margin-bottom: 12px; }
  section.cover h2 { color: #93C5FD; font-size: 26px; font-weight: 500; margin-bottom: 36px; }
  section.cover .team { font-size: 21px; color: #E2E8F0; }
  section.cover .meta { font-size: 16px; color: #94A3B8; margin-top: 24px; }
  section.cover footer, section.cover::after { display: none; }
---

<!-- _class: cover -->

# FasoSkills
## A trusted marketplace connecting households and local artisans in Burkina Faso

<div class="team">
  <strong>Team :</strong> Cedric YAMEOGO · Prisca Nana · Aman YABRE · GRACE BAMOUNI
</div>

<div class="meta">
  Topic T18 — HomeService · Advanced Mobile Development · Year 3 · Burkina Institute of Technology<br>
  Instructor: Dr Lebian Wilfried NIKIEMA · November 2026
</div>

---

# The Problem
## Hiring an artisan still relies on informal, fragile word-of-mouth

<div class="row">
  <div class="col card">
    <span class="tag orange">On the Customer Side</span>
    <h3>Zero Transparency</h3>
    <ul>
      <li>Difficulty finding an available and competent professional</li>
      <li>Prices announced orally, subject to arbitrary changes</li>
      <li>No guarantee on qualifications or job execution</li>
    </ul>
  </div>
  <div class="col card">
    <span class="tag orange">On the Artisan Side</span>
    <h3>Limited Visibility</h3>
    <ul>
      <li>Work discovery restricted to immediate personal circles</li>
      <li>No structured channel to showcase real experience</li>
      <li>No formal mechanism to prove qualifications or verified reputation</li>
    </ul>
  </div>
</div>

<p style="margin-top:28px; font-size:22px;" class="muted">
  <strong>Key Observation :</strong> When trust and pricing lack formal records, disputes emerge and both parties lose value.
</p>

---

# The FasoSkills Solution
## A single, end-to-end platform structuring local service delivery

<div class="row">
  <div class="col card">
    <span class="tag green">01. Discovery</span>
    <h3>Direct Connection</h3>
    <p>Search by trade, city, and verified status. Comprehensive profiles with genuine reviews.</p>
  </div>
  <div class="col card">
    <span class="tag green">02. Commitments</span>
    <h3>Written Quotes</h3>
    <p>Artisans submit clear quotes (amount, timeline, scope). The customer accepts exactly one.</p>
  </div>
  <div class="col card">
    <span class="tag green">03. Trust</span>
    <h3>Verified Badge & Reviews</h3>
    <p>Credentials inspected by administrators. Ratings allowed only after completed jobs.</p>
  </div>
</div>

<p style="margin-top:24px; font-size:21px;" class="muted">
  All backed by <strong>instant real-time updates</strong> via WebSockets and an integrated administration space.
</p>

---

# Three Roles, One Unified Application
## A single Flutter app automatically adapting to the authenticated user

<div class="row">
  <div class="col card">
    <h3>Customer</h3>
    <ul>
      <li>Browse directory and artisan profiles</li>
      <li>Publish job requests with details</li>
      <li>Compare quotes and accept one</li>
      <li>Real-time chat & post-job reviews</li>
    </ul>
  </div>
  <div class="col card">
    <h3>Artisan</h3>
    <ul>
      <li>Browse open requests in their trade</li>
      <li>Submit priced bids with timelines</li>
      <li>Track active missions</li>
      <li>Declare job completion</li>
    </ul>
  </div>
  <div class="col card">
    <h3>Administration</h3>
    <ul>
      <li>Executive KPI dashboard</li>
      <li>Inspect credentials & grant badges</li>
      <li>Account management & suspensions</li>
      <li>Immutable audit log of all actions</li>
    </ul>
  </div>
</div>

---

# System Architecture
## Clean separation across three distinct layers

<div class="row media">
  <div class="col" style="flex:1.2">
    <div class="card" style="margin-bottom:16px;">
      <span class="tag">Mobile Client & Admin</span>
      <h3>Flutter 3 · Clean Architecture</h3>
      <p class="small">Domain (pure Dart) · Data (HTTP, cache, failures) · Presentation (BLoC, go_router, get_it).</p>
    </div>
    <div class="card" style="margin-bottom:16px;">
      <span class="tag">Backend API</span>
      <h3>Node.js 24 · Express 5 · TypeScript</h3>
      <p class="small">Zod validation, JWT with token rotation, object-level RBAC, WebSockets, Helmet, rate limiting.</p>
    </div>
    <div class="card">
      <span class="tag">Database & Cloud</span>
      <h3>MongoDB Atlas · Multi-Region Cloud</h3>
      <p class="small">Strict Mongoose schemas, compound indexes, embedded refresh tokens, referenced relationships.</p>
    </div>
  </div>
  <div class="col screen half">
    <img src="../../screenshots/30_admin_tableau_de_bord.png" alt="Admin Dashboard">
    <div class="caption">Real-time admin dashboard powered by live MongoDB aggregations</div>
  </div>
</div>

---

# Clean Architecture: Inside a Feature
## The "My Requests" workflow through the application layers

<div class="row">
  <div class="col card">
    <span class="tag">Presentation</span>
    <h3>Widgets & BLoC</h3>
    <ul>
      <li><code>MyRequestsScreen</code></li>
      <li><code>RequestBloc</code></li>
      <li>Consumes states via <code>BlocBuilder</code></li>
      <li>Zero business logic in UI widgets</li>
    </ul>
  </div>
  <div class="col card">
    <span class="tag">Domain</span>
    <h3>Pure Dart Entities</h3>
    <ul>
      <li><code>ServiceRequest</code>, <code>Quote</code></li>
      <li><code>RequestRepository</code> contract</li>
      <li>No Flutter or Dio imports</li>
      <li>Total architectural decoupling</li>
    </ul>
  </div>
  <div class="col card">
    <span class="tag">Data & Core</span>
    <h3>Infrastructure</h3>
    <ul>
      <li><code>RequestRepositoryImpl</code></li>
      <li>Maps HTTP errors to <code>Failure</code></li>
      <li><code>ApiClient</code> with token rotation lock</li>
      <li>Local cache-then-network support</li>
    </ul>
  </div>
</div>

---

<!-- _class: cover -->

# User Journeys
## Client, Artisan, and Administrator walkthrough in screenshots

<p style="font-size:24px; color:#E2E8F0;">
  Authentic screenshots captured on the running application (November 28, 2026).
</p>

---

# Authentication & Password Recovery
## Secure token lifecycle with email OTP recovery

<div class="phones">
  <div class="phone">
    <img src="../../screenshots/01_connexion.png" alt="Login">
    <div class="caption">Sign in screen</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/02_inscription_client.png" alt="Client register">
    <div class="caption">Customer registration</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/05_mdp_oublie_code.png" alt="OTP code">
    <div class="caption">6-digit email OTP reset</div>
  </div>
</div>

---

# Discovering an Artisan
## Instant search, debounced filtering, and verifiable profiles

<div class="phones">
  <div class="phone">
    <img src="../../screenshots/07_client_accueil.png" alt="Customer home">
    <div class="caption">Customer home</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/08_client_recherche_artisans.png" alt="Directory search">
    <div class="caption">300ms debounced search</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/09_client_profil_artisan.png" alt="Artisan profile">
    <div class="caption">Ratings & Verified badge</div>
  </div>
</div>

---

# Requesting and Receiving Quotes
## Job request publication and live WebSocket quote delivery

<div class="phones">
  <div class="phone">
    <img src="../../screenshots/10_client_nouvelle_demande.png" alt="New request">
    <div class="caption">Publishing a job request</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/12_client_mes_demandes.png" alt="My requests">
    <div class="caption">Requests tracking board</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/13_client_devis_recus_temps_reel.png" alt="Live quote">
    <div class="caption">Real-time quote received</div>
  </div>
</div>

---

# Completing the Mission
## Quote acceptance, live chat, and post-job review

<div class="phones">
  <div class="phone">
    <img src="../../screenshots/14_client_confirmation_acceptation.png" alt="Accept quote">
    <div class="caption">Accepting a quote</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/17_client_messagerie.png" alt="Chat">
    <div class="caption">Real-time messaging</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/19_client_avis_publie.png" alt="Review">
    <div class="caption">Verified review posted</div>
  </div>
</div>

---

# The Artisan Space
## Work dashboard, available requests board, and quote bidding

<div class="phones">
  <div class="phone">
    <img src="../../screenshots/22_artisan_accueil.png" alt="Artisan home">
    <div class="caption">Artisan home dashboard</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/23_artisan_demandes.png" alt="Available jobs">
    <div class="caption">Trade-filtered requests</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/24_artisan_formulaire_devis.png" alt="Submit quote">
    <div class="caption">Submitting a priced bid</div>
  </div>
</div>

---

# The Administration Console
## Comprehensive platform management, moderation, and RBAC

<div class="phones">
  <div class="phone">
    <img src="../../screenshots/32_admin_utilisateurs.png" alt="Users management">
    <div class="caption">Account suspensions</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/38_admin_demandes.png" alt="All requests">
    <div class="caption">Request lifecycle tracking</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/42_admin_journal_audit.png" alt="Audit logs">
    <div class="caption">Immutable audit log</div>
  </div>
</div>

---

# Credential Verification & RBAC
## Document inspection and strict authorization enforcement

<div class="phones">
  <div class="phone">
    <img src="../../screenshots/34_admin_artisans.png" alt="Artisan verification">
    <div class="caption">Pending verifications</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/36_admin_badge_attribue.png" alt="Badge awarded">
    <div class="caption">Verified badge awarded</div>
  </div>
  <div class="phone">
    <img src="../../screenshots/44_admin_rbac_moderatrice_refusee.png" alt="RBAC rejection">
    <div class="caption">RBAC permission denied</div>
  </div>
</div>

---

<!-- _class: cover -->

# Security, Quality, and Retrospective
## Deep-dive into architectural defenses, automated tests, and roadmap

---

# Account Security & Session Management
## Defense against OWASP API Security Top 10 vulnerabilities

<div class="row">
  <div class="col card">
    <span class="tag">Authentication</span>
    <h3>Rotating Tokens</h3>
    <ul>
      <li>Passwords hashed with <strong>bcrypt</strong> (salt = 10)</li>
      <li>Short-lived access JWT (<strong>15 min</strong>)</li>
      <li>Rotating refresh token (<strong>7 days</strong>) stored as hash in database</li>
      <li>Concurrency-safe refresh lock in <code>ApiClient</code></li>
    </ul>
  </div>
  <div class="col card">
    <span class="tag">Network Defense</span>
    <h3>Perimeter Protection</h3>
    <ul>
      <li><code>helmet</code> security headers configured</li>
      <li><code>express-rate-limit</code> preventing brute force</li>
      <li>100kb payload body size limitation</li>
      <li>All inputs strictly validated via <strong>Zod</strong></li>
    </ul>
  </div>
</div>

---

# Role-Based Access Control (RBAC)
## Server-enforced permissions on every business resource

<div class="row">
  <div class="col card">
    <span class="tag">Object-Level (BOLA)</span>
    <h3>Ownership Verification</h3>
    <ul>
      <li>Customers only see quotes on their own requests</li>
      <li>Artisans only view or edit their own bids</li>
      <li>Reviews permitted strictly after job completion</li>
      <li>Ownership verified via JWT claim: <code>req.user.id</code></li>
    </ul>
  </div>
  <div class="col card">
    <span class="tag">Administrative</span>
    <h3>Granular Admin Roles</h3>
    <ul>
      <li><code>SUPER_ADMIN</code> : full access, protected from deletion</li>
      <li><code>ADMIN</code> : general operational management</li>
      <li><code>MODERATOR</code> : verifications and dispute claims</li>
      <li><code>SUPPORT</code> : assistance and requests monitoring</li>
    </ul>
  </div>
</div>

---

# Technical Highlight: 401 Concurrency Handling
## What happens when three requests fail with 401 simultaneously?

```
Request 1 ──► 401 Unauthorized ──► Acquires Mutex (Completer) ──► POST /api/auth/refresh
Request 2 ──► 401 Unauthorized ──► Detects refresh in progress ──► Awaits Completer.future
Request 3 ──► 401 Unauthorized ──► Detects refresh in progress ──► Awaits Completer.future
                                                                         │
New Access Token Saved ◄─────────────────────────────────────────────────┘
      │
      ├───► Request 1 retries with Bearer token ──► 200 OK
      ├───► Request 2 retries with Bearer token ──► 200 OK
      └───► Request 3 retries with Bearer token ──► 200 OK
```

<p style="font-size:21px;" class="muted">
  <strong>Guaranteed Outcome :</strong> Exactly one refresh call is made; all pending requests recover seamlessly without logging the user out.
</p>

---

# Quality Assurance & Test Pyramid
## 100% automated test pass rate across the full stack

<div class="row">
  <div class="col card">
    <span class="tag green">Backend API</span>
    <h3>71 Vitest Tests</h3>
    <ul>
      <li>71 / 71 integration tests passed (100%)</li>
      <li>In-memory MongoDB test runner (~28s)</li>
      <li>Full coverage: auth, token rotation, BOLA isolation, RBAC, dispute workflows</li>
    </ul>
  </div>
  <div class="col card">
    <span class="tag green">Flutter App</span>
    <h3>74 Flutter Tests</h3>
    <ul>
      <li>74 / 74 unit, BLoC, and render tests passed</li>
      <li><code>bloc_test</code> for state transitions and rollback</li>
      <li><code>flutter analyze</code> : <strong>0 issues found</strong></li>
      <li>Multi-screen rendering (320x568, 390x844)</li>
    </ul>
  </div>
</div>

<p style="margin-top:20px; font-size:21px;" class="muted">
  Continuous integration pipeline configured in <code>.github/workflows/ci.yml</code> enforcing quality on every PR.
</p>

---

# Operational Feature Status
## 100% of core Topic T18 requirements implemented and tested

<div class="row">
  <div class="col card">
    <span class="tag green">Complete & Live</span>
    <ul>
      <li>Auth & rotating JWT session lifecycle</li>
      <li>Email OTP password reset workflow</li>
      <li>Artisan directory with debounced search</li>
      <li>Job request, quote bidding & acceptance</li>
      <li>Bidirectional real-time WebSockets</li>
      <li>Review system tied to completed jobs</li>
      <li>10-module administration console & RBAC</li>
      <li>Immutable audit log with IP & timestamp</li>
    </ul>
  </div>
  <div class="col card">
    <span class="tag">Future Extensions</span>
    <ul>
      <li>Mobile Money sandbox payments (Orange/Moov)</li>
      <li>Geospatial distance sorting via <code>2dsphere</code></li>
      <li>Direct client-side claim submission UI</li>
      <li>Object storage signed URLs for job photos</li>
    </ul>
  </div>
</div>

---

<!-- _class: cover -->

# Thank You for Your Attention!
## FasoSkills · Topic T18 — HomeService

<div class="team" style="font-size:26px; margin: 30px 0;">
  Cedric YAMEOGO · Prisca Nana · Aman YABRE · GRACE BAMOUNI
</div>

<div class="meta" style="font-size:20px; line-height:1.7;">
  <strong>Live Production API :</strong> <code>https://fasoskiilsvf.onrender.com/api</code><br>
  <strong>GitHub Monorepo :</strong> <code>https://github.com/Christ-Cedric/fasoskiilsvf.git</code><br>
  <strong>Release Version :</strong> <code>v1.0.0</code> (APK built and tested on physical Android & iOS devices)
</div>
