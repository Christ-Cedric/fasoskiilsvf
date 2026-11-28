<div class="cover">
<div class="kicker">Milestone 4 · Rapport final</div>
<div class="title">FasoSkills</div>
<div class="subtitle">Rapport d'ingénierie destiné à l'équipe qui reprendra le projet</div>
<div class="team"><span>Cedric YAMEOGO</span><span>Prisca Nana</span><span>Aman YABRE</span><span>GRACE BAMOUNI</span></div>
<div class="meta">Sujet T18 — HomeService : Local Artisans Marketplace<br>Advanced Mobile Development · Year 3 · Burkina Institute of Technology<br>Enseignant : Dr Lebian Wilfried NIKIEMA · Version v1.0.0 · Novembre 2026</div>
</div>

<div class="pagebreak"></div>

# A. Ce que fait le produit

FasoSkills met en relation des particuliers et des artisans du Burkina Faso (plomberie, électricité, menuiserie, maçonnerie, peinture, mécanique). Une seule application Flutter réunit trois espaces, choisis automatiquement selon le rôle de l'utilisateur connecté : **client**, **artisan** et **administration**. Elle s'appuie sur une API REST Node.js et un canal WebSocket pour le temps réel.

**Parcours principal.** Le client publie une demande ; les artisans du métier sont notifiés et envoient un devis (montant en FCFA, délai, message) ; le client compare les devis, en accepte un seul (les autres sont refusés automatiquement), échange avec l'artisan, confirme la fin des travaux puis le note. L'administration vérifie les pièces des artisans avant de leur attribuer le badge « Vérifié », gère les comptes, les catégories et les demandes, et modère les contenus signalés.

Les captures ci-dessous ont été réalisées le 28 novembre 2026 sur l'application en fonctionnement (version web, format 390 × 844), avec les données de démonstration (`npm run seed`). Les 44 captures sont dans `docs/screenshots/`.

<div class="shots big"><img src="../../screenshots/07_client_accueil.png"><img src="../../screenshots/08_client_recherche_artisans.png"><img src="../../screenshots/09_client_profil_artisan.png"><img src="../../screenshots/10_client_nouvelle_demande.png"><img src="../../screenshots/13_client_devis_recus_temps_reel.png"></div>
<div class="shotcap big"><span>Accueil client</span><span>Recherche d'artisans</span><span>Profil d'un artisan</span><span>Nouvelle demande</span><span>Devis reçu en temps réel</span></div>

<div class="shots big"><img src="../../screenshots/15_client_mission_en_cours.png"><img src="../../screenshots/17_client_messagerie.png"><img src="../../screenshots/19_client_avis_publie.png"><img src="../../screenshots/22_artisan_accueil.png"><img src="../../screenshots/24_artisan_formulaire_devis.png"></div>
<div class="shotcap big"><span>Mission en cours</span><span>Messagerie</span><span>Avis publié</span><span>Accueil artisan</span><span>Envoi d'un devis</span></div>

<div class="shots big"><img src="../../screenshots/28_artisan_missions.png"><img src="../../screenshots/30_admin_tableau_de_bord.png"><img src="../../screenshots/31_admin_menu_plus.png"><img src="../../screenshots/35_admin_verification_artisan.png"><img src="../../screenshots/44_admin_rbac_moderatrice_refusee.png"></div>
<div class="shotcap big"><span>Missions de l'artisan</span><span>Admin : tableau de bord</span><span>Admin : autres modules</span><span>Admin : vérification</span><span>Admin : refus RBAC</span></div>

| Domaine | Fonctionnalités opérationnelles |
| :--- | :--- |
| Compte | Inscription client ou artisan, connexion, déconnexion, profil et photo, changement de mot de passe, mot de passe oublié par code OTP envoyé par email |
| Client | Recherche d'artisans (nom, métier, catégorie), profils et avis, demandes, comparaison et acceptation d'un devis, fin des travaux, avis, messagerie, notifications |
| Artisan | Tableau de bord, demandes du métier, envoi et retrait de devis, missions, déclaration de fin de travaux, messagerie, profil |
| Administration | Tableau de bord, statistiques, utilisateurs (suspension), vérification des artisans, catégories, demandes, réclamations, signalements, administrateurs et rôles, journal d'audit, paramètres |

**Partiel ou absent :** la création de réclamations et le signalement de contenu ne sont pas encore proposés dans l'application (l'API de signalement existe, aucune route ne crée de réclamation) ; les photos de demande sont prévues dans le modèle mais pas dans le formulaire ; pas de paiement ni de recherche par distance.

# B. Architecture

## Organisation du dépôt

```
api/        API REST + WebSocket (Node.js 24, Express 5, TypeScript, Mongoose)   src/ test/
app/        Application Flutter (client, artisan, administration)            lib/ test/
docs/       design.pdf, report.pdf, slides.pdf, screenshots/, src/ (sources Markdown des PDF)
.github/workflows/ci.yml    intégration continue (API + application)
docker-compose.yml          MongoDB, API, Mailpit (emails de test), application web
```

## API

L'API est découpée en **10 modules** (`auth`, `artisans`, `categories`, `requests`, `quotes`, `reviews`, `chat`, `notifications`, `reports`, `admin`) exposant **76 routes**. Chaque module suit la même chaîne : `*.routes.ts` (authentification, rôle, permission) → `*.schema.ts` (validation **Zod**) → `*.controller.ts` (HTTP) → `*.service.ts` (règles métier) → `*.model.ts` (**Mongoose**). Le dossier `core/` regroupe les middlewares (authentification, validation, gestion d'erreurs), les erreurs typées (`AppError` et dérivées), le serveur WebSocket et l'envoi d'emails. La configuration (`config/env.ts`) est validée par Zod au démarrage : l'API refuse de démarrer si un secret JWT manque ou fait moins de 32 caractères. Toutes les erreurs suivent le format `{ error: { code, message, details } }`.

## Application Flutter

L'application suit une **Clean Architecture par fonctionnalité** : `features/<nom>/domain` (modèles et contrats en Dart pur), `data` (implémentations qui appellent l'API et convertissent les erreurs en `Result<T>` / `Failure`), `presentation` (écrans et BLoC). Le dossier `core/` contient le client HTTP (`ApiClient`, rafraîchissement des jetons), le client WebSocket, le stockage sécurisé, le cache, le thème, la navigation (`go_router`, garde par rôle) et l'injection de dépendances (`get_it`, point de composition unique). L'espace d'administration est une fonctionnalité de l'application (`features/admin/`) accessible uniquement au rôle `admin`.

## Vue d'ensemble

<div class="diagram">
  <div class="layer"><div class="box fill" style="width:540px"><b>Application Flutter (Android · iOS · Web)</b><span>features/auth · artisans · requests · agent · chat · notifications · admin — core/ (ApiClient, WebSocketClient, router, DI)</span></div></div>
  <div class="arrow">▼ REST JSON + JWT Bearer &nbsp;·&nbsp; WebSocket /ws?token=… ▼</div>
  <div class="layer"><div class="box dark" style="width:540px"><b>API Express 5 — 10 modules, 76 routes</b><span>routes → Zod → contrôleurs → services → modèles Mongoose · wsManager.broadcastToUser / broadcastToRoom · mailer SMTP</span></div></div>
  <div class="layer"><div class="box" style="width:265px"><b>MongoDB</b><span>13 collections, index et TTL</span></div><div class="box" style="width:265px"><b>SMTP</b><span>codes OTP (Mailpit en local)</span></div></div>
</div>

## Cycle de vie d'une demande

<div class="diagram">
  <div class="layer">
    <div class="box soft"><b>pending</b><span>publiée, devis ouverts</span></div><div class="harrow">→</div>
    <div class="box"><b>in_progress</b><span>devis accepté (atomique)</span></div><div class="harrow">→</div>
    <div class="box fill"><b>completed</b><span>travaux confirmés → avis</span></div>
  </div>
  <div class="arrow">pending / accepted / in_progress → cancelled (annulation par le client ; états finaux : completed, cancelled)</div>
</div>

Les transitions sont centralisées dans `request.service.ts` (table `TRANSITIONS`). L'acceptation d'un devis (`quote.service.ts`) fait passer la demande de `pending` à `in_progress` par une mise à jour conditionnelle : si deux acceptations arrivent en même temps, une seule réussit, l'autre reçoit 409.

## Exemple de flux : acceptation d'un devis

1. L'écran « Ma demande » envoie l'action au `RequestDetailCubit`, qui appelle `RequestRepository.acceptQuote()`.
2. `ApiClient` envoie `POST /api/quotes/:id/accept` avec le jeton d'accès.
3. La route vérifie le rôle `client` ; le service vérifie que le client est l'auteur de la demande, verrouille la demande (`pending` → `in_progress`), accepte le devis et refuse les autres.
4. Le service publie `quote:accepted` vers l'artisan retenu sur son canal `user:<id>` et envoie aux autres artisans une notification « Devis non retenu » (enregistrée en base et poussée en temps réel).
5. L'application de l'artisan reçoit l'événement par `WebSocketClient` ; `ArtisanWorkCubit` met à jour ses missions sans rechargement.

## Ce qui a été conservé du laboratoire et ce qui a changé

Le dépôt Git ne contient pas le code du laboratoire : le premier commit (25 novembre 2026) contient déjà l'API Node.js et l'application Flutter. D'après le document de conception de l'équipe, la base initiale reposait sur **Django / SQLite** côté serveur et **provider** côté Flutter.

| Élément | Décision | Raison |
| :--- | :--- | :--- |
| Serveur Django / SQLite | Remplacé par Node.js, Express 5, TypeScript, MongoDB | Stack exigée par le cours ; typage strict ; modèle documentaire adapté aux profils et demandes |
| Gestion d'état `provider` | Remplacée par `flutter_bloc` | Événements et états explicites, transformateurs, tests avec `bloc_test` |
| Principes conservés | Couches routes / services / modèles ; format d'erreur unique ; écrans en 4 états (chargement, vide, erreur, contenu) | Exigences du Project Book |
| Administration | Ajoutée (Aman YABRE, PR #1 et #2), puis étendue (rôles d'administration, réclamations, audit, paramètres) | Vérification des artisans et modération exigées par le sujet T18 |
| Temps réel | Ajouté (WebSocket) | Fonctionnalité avancée retenue |

<div class="todo">À confirmer par l'équipe : composants précis repris du laboratoire (aucune trace dans l'historique Git).</div>

# C. Sécurité

## Authentification

1. **Inscription / connexion** : mot de passe haché avec **bcrypt** ; l'API renvoie un **jeton d'accès JWT (15 min)** et un **jeton de rafraîchissement (7 jours)** dont seule l'empreinte SHA-256 est stockée.
2. **Appels authentifiés** : en-tête `Authorization: Bearer`. L'application conserve les jetons dans le stockage sécurisé du système (Keychain, Keystore, stockage chiffré sur le web).
3. **Expiration** : sur une réponse 401, `ApiClient` lance **un seul** rafraîchissement, même si plusieurs requêtes échouent en même temps (les autres attendent le même `Completer`), puis rejoue la requête une fois.
4. **Rotation** : chaque rafraîchissement révoque l'ancien jeton. La déconnexion, le changement ou la réinitialisation du mot de passe et la **suspension** du compte révoquent les sessions.
5. **Refus de connexion** : compte suspendu (403) ; mode maintenance actif pour un non-administrateur (503).
6. **Mot de passe oublié** : code à 6 chiffres envoyé par email, stocké sous forme d'empreinte HMAC, valable 10 minutes, 5 essais, un envoi par minute ; la réponse ne révèle pas si l'email existe.

<div class="diagram">
  <div class="layer">
    <div class="box soft"><b>1. POST /auth/login</b><span>email + mot de passe</span></div><div class="harrow">→</div>
    <div class="box"><b>2. bcrypt.compare</b><span>suspension, maintenance</span></div><div class="harrow">→</div>
    <div class="box"><b>3. accessToken (15 min)</b><span>+ refreshToken (7 j, empreinte en base)</span></div><div class="harrow">→</div>
    <div class="box soft"><b>4. stockage sécurisé</b><span>Keychain / Keystore / web chiffré</span></div>
  </div>
  <div class="layer">
    <div class="box soft"><b>5. requête → 401</b><span>jeton d'accès expiré</span></div><div class="harrow">→</div>
    <div class="box"><b>6. POST /auth/refresh</b><span>un seul appel (Completer partagé)</span></div><div class="harrow">→</div>
    <div class="box"><b>7. rotation</b><span>ancien jeton révoqué</span></div><div class="harrow">→</div>
    <div class="box soft"><b>8. requête rejouée</b><span>une seule fois</span></div>
  </div>
</div>

## Autorisations

- **Par rôle** : `requireRole(['client'])`, `requireRole(['artisan'])`, `requireRole(['admin'])` sur les routes concernées.
- **Par objet**, dans les services : un client ne lit, modifie ou annule que ses demandes ; seul l'auteur d'une demande voit tous ses devis, un artisan ne voit que le sien ; seul l'artisan retenu peut déclarer la mission terminée ; seuls les participants accèdent à une conversation et à son salon WebSocket ; un avis exige une mission terminée et l'auteur de la demande.
- **Administration** : rôles `SUPER_ADMIN`, `ADMIN`, `MODERATOR`, `SUPPORT` et permissions par module (`users:write`, `artisans:read`…). Les paramètres et la gestion des administrateurs sont réservés au `SUPER_ADMIN`. Chaque action sensible est inscrite au journal d'audit.
- **Côté application** : le routeur ramène tout utilisateur vers son espace (un client qui ouvre `/admin/...` revient à `/home`). Ce contrôle améliore l'ergonomie ; la sécurité repose sur l'API.

## Risques OWASP API Security (2023) et défenses

<table class="compact">
<thead><tr><th>Risque</th><th>Défense mise en place</th><th>Limite connue</th></tr></thead>
<tbody>
<tr><td>API1 Broken Object Level Authorization</td><td>Contrôle de propriété dans chaque service (demandes, devis, conversations, avis, profil artisan) ; tests 403 dédiés</td><td>—</td></tr>
<tr><td>API2 Broken Authentication</td><td>bcrypt, JWT court, rotation et révocation, OTP haché à usage unique, limitation de débit sur <code>/api/auth</code>, comptes suspendus refusés</td><td>Pas de verrouillage par compte après N échecs (le paramètre existe mais n'est pas appliqué)</td></tr>
<tr><td>API3 Broken Object Property Level Authorization</td><td>Schémas Zod : les champs inconnus sont supprimés (pas d'affectation de masse de <code>role</code>, <code>rating</code>…) ; réponses construites explicitement, sans <code>passwordHash</code></td><td>—</td></tr>
<tr><td>API4 Unrestricted Resource Consumption</td><td>Pagination plafonnée à 50, corps limité à 5 Mo, 100 requêtes / 15 min / IP sur l'authentification</td><td>Pas de limitation globale sur les autres routes</td></tr>
<tr><td>API5 Broken Function Level Authorization</td><td><code>requireRole</code>, <code>requirePermission</code>, <code>requireAdminRole</code> ; matrice 401 / 403 testée</td><td>—</td></tr>
<tr><td>API6 Unrestricted Access to Sensitive Business Flows</td><td>Acceptation atomique d'un seul devis, un devis par artisan (index unique), un avis par mission</td><td>Pas de limite sur le nombre de demandes publiées</td></tr>
<tr><td>API7 Server Side Request Forgery</td><td>L'API ne télécharge aucune URL fournie par l'utilisateur</td><td>Non applicable</td></tr>
<tr><td>API8 Security Misconfiguration</td><td>Helmet, configuration validée au démarrage, aucun secret dans le dépôt, journaux sans code OTP en production</td><td><code>CORS_ORIGIN=*</code> par défaut : à restreindre en production</td></tr>
<tr><td>API9 Improper Inventory Management</td><td>Inventaire des routes dans le README et le document de conception ; une seule version d'API</td><td>Pas de documentation OpenAPI générée</td></tr>
<tr><td>API10 Unsafe Consumption of APIs</td><td>Seul service tiers : SMTP (envoi uniquement, erreurs capturées)</td><td>—</td></tr>
</tbody>
</table>

# D. Gestion d'état : deux BLoC en détail

## ArtisanListBloc — recherche d'artisans

| | |
| :--- | :--- |
| **Événements** | `LoadArtisans(categoryId?)`, `SearchQueryChanged(query)`, `RefreshArtisans` |
| **États** | `ArtisanListInitial`, `ArtisanListLoading`, `ArtisanListLoaded(artisans, isFromCache)`, `ArtisanListEmpty(message)`, `ArtisanListError(message)` |
| **Transformateur** | `SearchQueryChanged` utilise `debounce(300 ms)` suivi de `switchMap` : tant que l'utilisateur tape, aucun appel n'est fait ; si une nouvelle frappe arrive pendant une recherche, la recherche précédente est abandonnée et seule la dernière produit un état. |

**Fonctionnement.** `LoadArtisans` émet `Loading`, affiche d'abord la liste mise en cache par le repository (`isFromCache: true`, démarrage instantané même hors ligne), puis la remplace par la réponse réseau ; une erreur réseau n'efface pas les données en cache. Une recherche sans résultat produit `ArtisanListEmpty` avec un message contextualisé. **Interactions** : l'écran `ArtisansScreen` envoie les événements et reconstruit son contenu avec `BlocBuilder` ; le BLoC dépend du contrat `ArtisanRepository` (couche domain), implémenté par `ArtisanRepositoryImpl` qui appelle `GET /api/artisans` via `ApiClient` et lit / écrit le cache (`CacheService`).

**Pourquoi un Bloc et non un Cubit** : le transformateur d'événements (debounce + abandon de la requête obsolète) n'existe qu'avec les événements d'un Bloc.

## RequestBloc — demandes du client

| | |
| :--- | :--- |
| **Événements** | `LoadMyRequests`, `CreateRequestSubmitted(...)`, `CancelRequestOptimistic(requestId)`, `RequestStatusUpdatedFromWs(requestId, newStatus)` |
| **États** | `RequestInitial`, `RequestLoading`, `RequestLoaded(requests, notificationMessage?)`, `RequestEmpty`, `RequestError(message)` |
| **Transformateur** | Transformateur par défaut (traitement concurrent) : les mises à jour temps réel ne doivent pas attendre la fin d'une annulation en cours. |

**Mise à jour optimiste avec retour arrière.** Sur `CancelRequestOptimistic`, le BLoC copie la liste courante, émet immédiatement la liste où la demande est « annulée », puis appelle l'API. En cas de succès, la demande renvoyée par le serveur remplace la version optimiste ; en cas d'échec (réseau coupé, 403, 409), le BLoC **réémet la liste d'origine** avec un message d'erreur. L'utilisateur voit l'effet sans attendre le réseau et ne reste jamais sur un état faux. **Temps réel** : `RequestStatusUpdatedFromWs` est émis à la réception d'un événement WebSocket et met à jour le statut sans rechargement. **Interactions** : écran `MyRequestsScreen` → `RequestBloc` → contrat `RequestRepository` → `RequestRepositoryImpl` → `ApiClient` (`GET /requests`, `POST /requests`, `DELETE /requests/:id`).

# E. Tests

## Ce qui est testé

| Niveau | Outils | Tests | Contenu |
| :--- | :--- | :---: | :--- |
| Intégration API | Vitest, Supertest, MongoDB en mémoire | **74** | Cycle des jetons (rotation, révocation), contrôle d'accès par objet, règles des devis et des avis, messagerie, notifications, matrice 401 / 403 de l'administration, vérification des artisans, catégories, modération, suspension, réclamations, rôles d'administration, paramètres, audit, OTP, comptes suspendus, maintenance, inscriptions fermées |
| BLoC / Cubit | bloc_test, mocktail | 25 | Auth, recherche (debounce), demandes (mise à jour optimiste et retour arrière), mot de passe oublié, tableau de bord, artisans, catégories et modération de l'administration |
| Widgets | flutter_test | 46 | Rendu des écrans client et artisan sur deux tailles d'écran, avec données réalistes |
| Unitaires | flutter_test, mocktail | 3 | Stockage sécurisé : écritures séquentielles, données illisibles, session bloquée au démarrage |
| Analyse statique | <code>tsc --noEmit</code>, <code>flutter analyze</code>, <code>dart format</code> | — | Aucune anomalie |

Total : **148 tests automatisés, tous réussis** (74 API + 74 Flutter), exécutés à chaque *push* par GitHub Actions (tâches API et App).

**Tests de sécurité.** Les tests API vérifient explicitement les refus : 401 sans jeton, 403 pour un client ou un artisan sur une route d'administration, 403 pour un client sur la demande d'un autre, 409 pour un second devis ou un second avis, 403 pour une permission absente (modératrice sur les paramètres).

**Validation de bout en bout.** Un scénario de 36 vérifications a été exécuté contre l'API locale (inscription, recherche, demande, devis, acceptation, messagerie, fin des travaux, avis, administration, refus d'accès) : 36 / 36 réussies. Le même parcours a été réalisé dans l'interface avec deux sessions simultanées (client et artisan), ce qui a permis de constater la réception des devis et des messages en temps réel.

## Ce qui n'est pas testé, et pourquoi

| Élément | Raison |
| :--- | :--- |
| Serveur WebSocket (événements, salons) | Aucun test automatisé : il faudrait un client WebSocket de test et une base partagée ; vérifié manuellement à l'exécution |
| Écrans d'administration (widgets) | Seuls leurs BLoC sont testés ; écrans validés à l'exécution sur 390 px et en largeur bureau |
| `ChatBloc`, `ConversationsCubit`, `NotificationsCubit`, `ArtisanWorkCubit` | Dépendance au flux WebSocket non encore simulée dans les tests |
| Tests d'intégration sur appareil (`integration_test`) | Non mis en place ; nécessiteraient un émulateur en intégration continue |
| Envoi réel d'emails | Remplacé par une capture en mémoire (tests) et Mailpit (développement) |

<div class="pagebreak"></div>

# F. Fonctionnalité avancée : le temps réel par WebSocket

**Présentation.** Les événements importants arrivent sans rechargement : nouvelle demande pour les artisans du métier, devis reçu, devis accepté ou refusé, nouveau message, changement de statut d'une demande, artisan vérifié ou refusé, nouvelle notification.

**Architecture.** Le serveur WebSocket (`api/src/core/websocket/ws-server.ts`, bibliothèque `ws`) partage le serveur HTTP de l'API sur le chemin `/ws`. Chaque client s'authentifie par le jeton d'accès (`/ws?token=…` ou message `authenticate` ; sans authentification, la connexion est fermée avec le code 1008). Il rejoint automatiquement son canal privé `user:<id>` et peut demander à rejoindre `conversation:<id>` ou `request:<id>`, après vérification qu'il en est participant. Les services métier publient via `broadcastToUser` / `broadcastToRoom` après chaque opération ; la notification correspondante est aussi enregistrée en base, ce qui permet de la retrouver plus tard.

**Implémentation côté Flutter.** `WebSocketClient` (dans `core/network`) expose un flux d'événements diffusé (`StreamController.broadcast`). Les Cubit et BLoC (`ConversationsCubit`, `ChatBloc`, `NotificationsCubit`, `ArtisanWorkCubit`, `RequestBloc`) s'y abonnent et mettent à jour leur état. La connexion est ouverte à l'authentification et fermée à la déconnexion. En cas de coupure, le client se reconnecte avec un délai croissant (2, 4, 8, 16 puis 32 secondes) et rejoint de nouveau ses salons.

**Difficultés et solutions.**

| Difficulté | Solution |
| :--- | :--- |
| Un utilisateur pouvait rejoindre le salon d'une conversation ou d'une demande qui ne le concernait pas | Vérification d'appartenance avant `join_room` (commit « secure quotes and websocket access ») |
| Événements perdus pendant une coupure réseau | Notifications enregistrées en base : elles réapparaissent au prochain chargement de l'écran (REST). Un rechargement automatique à la reconnexion reste à ajouter |
| Jeton expiré sur une connexion longue | À chaque reconnexion, le client relit le jeton courant (rafraîchi par `ApiClient`) |
| Session restaurée bloquée au démarrage sur le web (clé de chiffrement générée deux fois) | Écritures séquentielles des jetons, lecture tolérante, retour à l'écran de connexion en cas d'erreur |

# G. Trois décisions que nous prendrions autrement

**1. Déployer dès le squelette fonctionnel (M2).** Le déploiement sur Render et MongoDB Atlas a été abordé tardivement : la connexion était refusée (adresse IP non autorisée) et les variables d'environnement manquaient. Déployer automatiquement chaque version de `main` dès M2 aurait révélé ces problèmes plus tôt et donné une URL stable pour les tests et la démonstration.

**2. Concevoir dès le départ un modèle unique d'audit et de permissions.** Les rôles d'administration, les permissions et le journal d'audit ont été ajoutés en fin de projet, à côté d'un journal de modération existant : la vérification d'un artisan est consignée dans le journal de modération et non dans le journal d'audit, et certains paramètres (verrouillage après N échecs) ne sont pas appliqués. Un modèle unique défini en M1 aurait évité cette duplication.

**3. Traiter le temps réel comme une API à part entière.** Le protocole WebSocket est maison (messages JSON `action` / `event`) et n'est couvert par aucun test automatisé. Nous définirions un contrat d'événements typé partagé entre l'API et l'application, et des tests d'intégration WebSocket dans la CI, au même titre que les routes REST.

<div class="pagebreak"></div>

# H. Contributions individuelles

Chaque membre doit rédiger son propre paragraphe (exigence du Project Book). Les éléments ci-dessous sont **factuels, issus de l'historique Git** du dépôt `Christ-Cedric/fasoskiilsvf` (branches `main` et `prisca/fasoskill-contribution`), pour aider chacun à rédiger.

**Cedric YAMEOGO** — 15 commits (25–28 novembre 2026) : premier commit (API, application Flutter, CI, README) ; écrans Flutter du client (connexion, liste et profil des artisans, discussions, notifications, nouvelle demande) ; espace artisan (statistiques, photo de profil) ; correctifs iOS et réseau ; plan de répartition des tâches ; alignement de l'administration, rôles et image de marque (`fb0f895`). Pull requests : aucune trouvée (commits directs sur `main`).
<div class="todo">Paragraphe à rédiger par Cedric YAMEOGO, avec les liens vers ses principales pull requests.</div>

**Prisca Nana** — commit `b77ed43` « feat: secure quotes and websocket access » (sécurisation des devis et de l'accès aux salons WebSocket, tests associés), branche `prisca/fasoskill-contribution` fusionnée par `41fbab1` ; commit initial du README (compte `priscanana56-bot`).
<div class="todo">Paragraphe à rédiger par Prisca Nana, avec les liens vers ses principales pull requests.</div>

**Aman YABRE** (compte `amma1232`) — 6 commits ; pull requests fusionnées <a href="https://github.com/Christ-Cedric/fasoskiilsvf/pull/1">#1</a> et <a href="https://github.com/Christ-Cedric/fasoskiilsvf/pull/2">#2</a> (branche `feature/backend-admin`) : modules API d'administration, de signalement et de catégories avec leurs tests ; interface Flutter d'administration avec ses BLoC et tests ; corrections d'analyse et de formatage ; mise à jour du README.
<div class="todo">Paragraphe à rédiger par Aman YABRE.</div>

**GRACE BAMOUNI** — aucun commit n'est associé à ce nom dans l'historique Git ; le plan de répartition lui attribue la documentation et les livrables académiques.
<div class="todo">Paragraphe à rédiger par GRACE BAMOUNI, avec les liens vers ses contributions (pull requests, documents).</div>

<div class="pagebreak"></div>

# Annexe : reprendre le projet

## Lancer le projet en local

| Étape | Commande | Résultat |
| :--- | :--- | :--- |
| Tout lancer avec Docker | `cp .env.docker.example .env` puis `docker compose up -d --build` | MongoDB, API (port 8000), Mailpit (8025), application web (8080) |
| Données de démonstration | `docker compose --profile seed run --rm seed` | Comptes de test, catégories, demandes, devis, conversation |
| API sans Docker | `cd api && npm install && cp .env.example .env && npm run seed && npm run dev` | API sur `http://localhost:8000`, MongoDB local requis |
| Tests API | `cd api && npm test` | 74 tests (MongoDB en mémoire, aucune base à installer) |
| Application | `cd app && flutter pub get && flutter run --dart-define=API_BASE_URL=http://<ip>:8000/api --dart-define=WS_URL=ws://<ip>:8000/ws` | Sur un téléphone, utiliser l'adresse IP du poste, pas `localhost` |
| Tests application | `cd app && flutter analyze && flutter test` | 74 tests |
| Documents | `cd docs/src && npm install && node build.mjs` | Régénère `design.pdf`, `report.pdf`, `slides.pdf` |

## Variables d'environnement de l'API

| Variable | Rôle | Remarque |
| :--- | :--- | :--- |
| `MONGODB_URI` | Base de données | Atlas en production : autoriser l'adresse IP du serveur (Network Access) |
| `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` | Signature des jetons | 32 caractères minimum, différents, jamais commités |
| `JWT_ACCESS_EXPIRES_IN`, `JWT_REFRESH_EXPIRES_IN` | Durées des jetons | 15m et 7d par défaut |
| `CORS_ORIGIN` | Origines autorisées | `*` par défaut : à restreindre en production |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS`, `MAIL_FROM` | Envoi des codes OTP | Sans `SMTP_HOST`, le code n'est affiché qu'en développement |
| `PASSWORD_RESET_CODE_TTL_MINUTES` | Validité du code OTP | 10 minutes par défaut |

## Comptes de démonstration (mot de passe `Password123!`)

| Rôle | Email |
| :--- | :--- |
| Super-administrateur | `admin@fasoskills.bf` |
| Modératrice (rôle `MODERATOR`, permissions limitées) | `moderateur@fasoskills.bf` |
| Clients | `client1@fasoskills.bf`, `client2@fasoskills.bf` |
| Artisans vérifiés | `artisan1@fasoskills.bf` (plombier), `artisan2@fasoskills.bf` (électricien) |
| Artisan en attente de vérification | `artisan3@fasoskills.bf` |

## Travaux prioritaires pour la suite

| Priorité | Travail | Fichiers concernés |
| :---: | :--- | :--- |
| 1 | Signalement de contenu et dépôt de réclamation depuis l'application (l'API de signalement existe ; ajouter une route de création de réclamation) | `app/lib/features/requests`, `api/src/modules/reports`, `api/src/modules/admin` |
| 2 | Tests automatisés du serveur WebSocket et des Cubit de messagerie | `api/test`, `app/test` |
| 3 | Rechargement automatique des données à la reconnexion WebSocket | `app/lib/core/network/ws_client.dart` |
| 4 | Verrouillage d'un compte après plusieurs échecs de connexion (paramètre déjà présent) | `api/src/modules/auth/auth.service.ts` |
| 5 | Photos des demandes avec stockage objet (URL signées) | `request_quote_screen.dart`, module `requests` |
| 6 | Unifier journal de modération et journal d'audit | `api/src/modules/reports`, `api/src/modules/admin` |
