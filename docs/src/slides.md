---
marp: true
size: 16:9
paginate: true
lang: fr
title: FasoSkills — Présentation du projet
author: Cedric YAMEOGO, Prisca Nana, Aman YABRE, GRACE BAMOUNI
footer: 'FasoSkills · Projet T18 · Advanced Mobile Development'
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
  .media .shot img { width: 700px; height: auto; display: block;
    border-radius: 12px; border: 1px solid var(--line);
    box-shadow: 0 12px 28px rgba(15, 23, 42, 0.14); }
  .media .side { flex: 1; min-width: 0; }
  .media .side .card li { font-size: 21px; }
  .body { flex: 1; display: flex; flex-direction: column; justify-content: center; padding-bottom: 24px; }

  /* big numbers */
  .kpi { text-align: center; }
  .kpi .n { font-size: 72px; font-weight: 800; color: var(--blue); line-height: 1; }
  .kpi .l { font-size: 20px; color: var(--muted); margin-top: 8px; }

  /* steps */
  .steps { display: flex; gap: 14px; }
  .step {
    flex: 1; background: var(--soft); border: 1px solid var(--line);
    border-radius: 18px; padding: 28px 18px; text-align: center;
  }
  .step .num {
    width: 44px; height: 44px; border-radius: 50%; margin: 0 auto 12px;
    background: var(--blue); color: #fff; font-weight: 800; font-size: 22px;
    display: flex; align-items: center; justify-content: center;
  }
  .step .t { font-weight: 700; color: var(--navy); font-size: 23px; }
  .step .d { font-size: 18px; color: var(--muted); margin-top: 8px; line-height: 1.35; }

  /* architecture diagram */
  .arch { display: flex; flex-direction: column; gap: 14px; align-items: stretch; }
  .arch .layer { display: flex; gap: 18px; justify-content: center; }
  .box {
    border-radius: 14px; padding: 14px 20px; text-align: center;
    border: 2px solid var(--blue); background: #fff; font-size: 19px;
  }
  .box b { display: block; color: var(--navy); font-size: 20px; }
  .box span { color: var(--muted); font-size: 16px; }
  .box.fill { background: var(--blue); color: #fff; border-color: var(--blue); }
  .box.fill b, .box.fill span { color: #fff; }
  .box.dark { background: var(--navy); border-color: var(--navy); }
  .box.dark b, .box.dark span { color: #fff; }
  .arrow { text-align: center; color: var(--blue); font-size: 15px; font-weight: 700; }

  /* cover / section / closing slides */
  section.cover, section.divider, section.closing {
    background: linear-gradient(135deg, #0F1E4A 0%, var(--blue-dark) 45%, var(--blue) 100%);
    color: #fff;
    justify-content: center;
  }
  section.cover::before, section.divider::before, section.closing::before { display: none; }
  section.cover h1, section.divider h1, section.closing h1 { color: #fff; }
  section.cover h2, section.divider h2, section.closing h2 { color: #BFDBFE; }
  section.cover strong, section.closing strong { color: #fff; }
  section.cover footer, section.divider footer, section.closing footer { color: #BFDBFE; }
  section.cover::after, section.divider::after, section.closing::after { color: #BFDBFE; }
  section.cover h1 { font-size: 72px; margin-bottom: 10px; }
  section.cover h2 { font-size: 28px; margin-bottom: 40px; }
  section.divider h1 { font-size: 56px; }
  section.closing h1 { font-size: 60px; margin-bottom: 8px; }
  section.closing h2 { font-size: 26px; margin-bottom: 34px; }
  section.divider .kicker, section.cover .kicker, section.closing .kicker {
    font-size: 18px; font-weight: 700; letter-spacing: 3px;
    text-transform: uppercase; color: #93C5FD; margin-bottom: 14px;
  }
  .team { display: flex; gap: 16px; flex-wrap: wrap; }
  .team div {
    background: rgba(255, 255, 255, 0.12); border: 1px solid rgba(255, 255, 255, 0.25);
    border-radius: 999px; padding: 8px 20px; font-size: 20px; font-weight: 600;
  }
  .meta { font-size: 18px; color: #BFDBFE; margin-top: 34px; }
---

<!-- _class: cover -->
<!-- _paginate: false -->

<div class="kicker">Projet T18 · HomeService</div>

# FasoSkills

## Trouver le bon artisan, en toute confiance

<div class="team">
  <div>Cedric YAMEOGO</div>
  <div>Prisca Nana</div>
  <div>Aman YABRE</div>
  <div>GRACE BAMOUNI</div>
</div>

<div class="meta">Advanced Mobile Development · Year 3 · Burkina Institute of Technology · Novembre 2026</div>

---

# Le problème

## Trouver un artisan fiable repose encore sur le bouche-à-oreille

<div class="body">
<div class="row">
<div class="col card">
<span class="tag orange">Client</span>

### Peu de repères
Difficile de trouver vite un artisan disponible et d'évaluer sa fiabilité.
</div>
<div class="col card">
<span class="tag orange">Artisan</span>

### Peu de visibilité
Clientèle limitée au réseau personnel, compétences difficiles à prouver.
</div>
<div class="col card">
<span class="tag orange">Les deux</span>

### Peu de traces
Prix et délais oraux, aucun recours en cas de désaccord.
</div>
</div>
</div>

---

# La solution FasoSkills

## Une application qui couvre tout le cycle d'une prestation

<div class="body">
<div class="steps">
  <div class="step"><div class="num">1</div><div class="t">Demande</div><div class="d">Le client décrit son besoin</div></div>
  <div class="step"><div class="num">2</div><div class="t">Devis</div><div class="d">Les artisans du métier proposent un prix et un délai</div></div>
  <div class="step"><div class="num">3</div><div class="t">Choix</div><div class="d">Le client accepte un seul devis</div></div>
  <div class="step"><div class="num">4</div><div class="t">Mission</div><div class="d">Messagerie et suivi en temps réel</div></div>
  <div class="step"><div class="num">5</div><div class="t">Avis</div><div class="d">Le client note l'artisan</div></div>
</div>

<p class="muted" style="margin-top:36px; text-align:center">Badge « Vérifié » attribué par un administrateur après contrôle des pièces justificatives.</p>
</div>

---

# Trois utilisateurs, une application

## L'espace affiché dépend du rôle connecté

<div class="body">
<div class="row">
<div class="col card">
<span class="tag">Rôle client</span>

### Client
- Rechercher un artisan
- Publier une demande
- Accepter un devis, noter
</div>
<div class="col card">
<span class="tag">Rôle artisan</span>

### Artisan
- Voir les demandes du métier
- Envoyer des devis
- Suivre ses missions
</div>
<div class="col card">
<span class="tag green">Rôle admin</span>

### Administration
- Vérifier les artisans
- Gérer et modérer
- Suivre l'activité
</div>
</div>
</div>

---

# Architecture

## Une application Flutter, une API, une base de données

<div class="body">
<div class="arch">
  <div class="layer"><div class="box fill" style="width:724px"><b>Application Flutter FasoSkills</b><span>espaces client · artisan · administration — BLoC · go_router · get_it</span></div></div>
  <div class="arrow">▼ REST / JSON avec jeton JWT &nbsp;+&nbsp; WebSocket authentifié ▼</div>
  <div class="layer"><div class="box dark" style="width:724px"><b>API FasoSkills — Node.js 24 · Express 5 · TypeScript</b><span>10 modules · 76 routes · validation Zod · rôles et permissions</span></div></div>
  <div class="layer">
    <div class="box" style="width:350px"><b>MongoDB</b><span>Atlas ou local · Mongoose</span></div>
    <div class="box" style="width:350px"><b>Serveur SMTP</b><span>codes de réinitialisation par email</span></div>
  </div>
</div>
</div>

---

# Une fonctionnalité, trois couches

## Clean Architecture côté Flutter

<div class="body">
<div class="row">
<div class="col card">
<span class="tag">domain</span>

### Le métier
Modèles et contrats en Dart pur, sans dépendance au framework.
</div>
<div class="col card">
<span class="tag">data</span>

### Les données
Appels à l'API, cache local, erreurs converties en `Failure`.
</div>
<div class="col card">
<span class="tag">presentation</span>

### L'interface
Écrans et BLoC : chargement, vide, erreur, contenu.
</div>
</div>
</div>

---

<!-- _class: divider -->

<div class="kicker">Démonstration</div>

# Les parcours

## Captures réalisées sur l'application en fonctionnement

---

# Se connecter

## Compte client ou artisan, mot de passe oublié par code email

<div class="phones">
  <div class="phone"><img src="../screenshots/01_connexion.png"><div class="caption">Connexion</div></div>
  <div class="phone"><img src="../screenshots/03_inscription_artisan.png"><div class="caption">Inscription artisan</div></div>
  <div class="phone"><img src="../screenshots/05_mdp_oublie_code.png"><div class="caption">Code reçu par email</div></div>
</div>

---

# Trouver un artisan

## Recherche par nom, métier ou catégorie

<div class="phones">
  <div class="phone"><img src="../screenshots/07_client_accueil.png"><div class="caption">Accueil client</div></div>
  <div class="phone"><img src="../screenshots/08_client_recherche_artisans.png"><div class="caption">Liste des artisans</div></div>
  <div class="phone"><img src="../screenshots/09_client_profil_artisan.png"><div class="caption">Profil vérifié et avis</div></div>
</div>

---

# Demander et recevoir des devis

## Le devis arrive en temps réel chez le client

<div class="phones">
  <div class="phone"><img src="../screenshots/10_client_nouvelle_demande.png"><div class="caption">Nouvelle demande</div></div>
  <div class="phone"><img src="../screenshots/24_artisan_formulaire_devis.png"><div class="caption">L'artisan propose un devis</div></div>
  <div class="phone"><img src="../screenshots/13_client_devis_recus_temps_reel.png"><div class="caption">Devis reçu, sans recharger</div></div>
</div>

---

# Réaliser la mission

## Acceptation, échanges, fin des travaux et avis

<div class="phones">
  <div class="phone"><img src="../screenshots/15_client_mission_en_cours.png"><div class="caption">Mission en cours</div></div>
  <div class="phone"><img src="../screenshots/17_client_messagerie.png"><div class="caption">Messagerie temps réel</div></div>
  <div class="phone"><img src="../screenshots/19_client_avis_publie.png"><div class="caption">Avis publié</div></div>
</div>

---

# L'espace artisan

## Activité, demandes du métier et missions

<div class="phones">
  <div class="phone"><img src="../screenshots/22_artisan_accueil.png"><div class="caption">Tableau de bord</div></div>
  <div class="phone"><img src="../screenshots/23_artisan_demandes.png"><div class="caption">Demandes du métier</div></div>
  <div class="phone"><img src="../screenshots/28_artisan_missions.png"><div class="caption">Missions</div></div>
</div>

---

# L'espace administration

## Sur le même téléphone, réservé au rôle admin

<div class="phones">
  <div class="phone"><img src="../screenshots/30_admin_tableau_de_bord.png"><div class="caption">Tableau de bord</div></div>
  <div class="phone"><img src="../screenshots/31_admin_menu_plus.png"><div class="caption">Tous les modules</div></div>
  <div class="phone"><img src="../screenshots/32_admin_utilisateurs.png"><div class="caption">Utilisateurs</div></div>
</div>

---

# Vérifier les artisans

## Contrôle des pièces avant d'attribuer le badge

<div class="row center" style="gap:48px">
  <div class="phone"><img src="../screenshots/35_admin_verification_artisan.png"><div class="caption">Dossier de vérification</div></div>
  <div class="phone"><img src="../screenshots/36_admin_badge_attribue.png"><div class="caption">Badge attribué</div></div>
  <div class="col" style="max-width:400px">
    <div class="card">
      <h3>Processus</h3>
      <ul>
        <li>Coordonnées et zone</li>
        <li>CNIB et certificats</li>
        <li>Badge ou refus motivé</li>
        <li>Artisan notifié en temps réel</li>
      </ul>
    </div>
  </div>
</div>

---

<!-- _class: divider -->

<div class="kicker">Bilan</div>

# Sécurité, qualité, perspectives

## Ce qui est en place, ce qui reste à faire

---

# Sécurité des comptes

## Des protections à chaque étape

<div class="body">
<div class="row">
<div class="col card">

### Authentification
- Mots de passe hachés (bcrypt)
- Jeton d'accès de 15 minutes
- Jeton de rafraîchissement renouvelé
- Compte suspendu : connexion refusée
</div>
<div class="col card">

### Contrôle d'accès
- Chacun n'agit que sur ses données
- Rôles admin et permissions
- Validation de toutes les entrées
- Journal d'audit des actions
</div>
</div>
</div>

---

# Contrôle d'accès par rôle

## Chaque administrateur n'agit que dans son périmètre

<div class="row center" style="gap:56px">
  <div class="phone"><img src="../screenshots/43_admin_parametres_enregistres.png"><div class="caption">SUPER_ADMIN : autorisé</div></div>
  <div class="phone"><img src="../screenshots/44_admin_rbac_moderatrice_refusee.png"><div class="caption">MODERATOR : refusé</div></div>
  <div class="col" style="max-width:380px">
    <div class="card">
      <h3>Rôles</h3>
      <ul>
        <li>SUPER_ADMIN</li>
        <li>ADMIN</li>
        <li>MODERATOR</li>
        <li>SUPPORT</li>
      </ul>
      <p class="muted" style="margin-top:10px">Contrôle fait par l'API</p>
    </div>
  </div>
</div>

---

# Point technique : le jeton expiré

## Trois requêtes échouent en même temps, un seul rafraîchissement

<div class="body">
<div class="steps">
  <div class="step"><div class="num">1</div><div class="t">401</div><div class="d">Plusieurs requêtes reçoivent « jeton expiré »</div></div>
  <div class="step"><div class="num">2</div><div class="t">Un seul appel</div><div class="d">La première lance le rafraîchissement</div></div>
  <div class="step"><div class="num">3</div><div class="t">Attente</div><div class="d">Les autres attendent le même résultat</div></div>
  <div class="step"><div class="num">4</div><div class="t">Rotation</div><div class="d">L'ancien jeton est révoqué</div></div>
  <div class="step"><div class="num">5</div><div class="t">Rejeu</div><div class="d">Chaque requête est rejouée une fois</div></div>
</div>

<p class="muted" style="margin-top:36px; text-align:center"><code>app/lib/core/network/api_client.dart</code> · <code>_handleTokenRefresh()</code></p>
</div>

---

# Tests et qualité

## 148 tests automatisés, tous réussis

<div class="body">
<div class="row">
  <div class="col kpi card"><div class="n">74</div><div class="l">Tests d'intégration API</div></div>
  <div class="col kpi card"><div class="n">25</div><div class="l">Tests BLoC et Cubit</div></div>
  <div class="col kpi card"><div class="n">46</div><div class="l">Tests d'écrans</div></div>
  <div class="col kpi card"><div class="n">36</div><div class="l">Contrôles de bout en bout</div></div>
</div>

<p class="muted" style="margin-top:36px; text-align:center">Plus 3 tests unitaires · analyse statique sans anomalie · GitHub Actions à chaque push</p>
</div>

---

# État des fonctionnalités

## Ce qui fonctionne et ce qui reste à compléter

<div class="body">
<div class="row">
<div class="col card">
<span class="tag green">Opérationnel</span>

- Comptes, code OTP, recherche
- Demandes, devis, missions, avis
- Messagerie et notifications temps réel
- Vérification, suspension, audit, rôles
</div>
<div class="col card">
<span class="tag orange">À compléter</span>

- Signalement depuis l'application
- Dépôt de réclamation
- Photos dans les demandes
- Tests automatisés du WebSocket
</div>
</div>
</div>

---

# Perspectives

## Les prochaines étapes

<div class="body">
<div class="row">
<div class="col card">
<span class="tag">Court terme</span>

- Signalements et réclamations
- Tests WebSocket
- Verrouillage après échecs
</div>
<div class="col card">
<span class="tag">Moyen terme</span>

- Photos des demandes
- Recherche par distance
- Notifications push
</div>
<div class="col card">
<span class="tag">Long terme</span>

- Paiement mobile
- Planification
- Publication sur les stores
</div>
</div>
</div>

---

<!-- _class: closing -->
<!-- _paginate: false -->

<div class="kicker">L'équipe FasoSkills</div>

# Merci de votre attention

## Place aux questions

<div class="team">
  <div>Cedric YAMEOGO</div>
  <div>Prisca Nana</div>
  <div>Aman YABRE</div>
  <div>GRACE BAMOUNI</div>
</div>
