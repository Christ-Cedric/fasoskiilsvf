<div class="cover">
<div class="kicker">Milestone 1 · Document de conception</div>
<div class="title">FasoSkills</div>
<div class="subtitle">Plateforme de mise en relation entre clients et artisans locaux au Burkina Faso</div>
<div class="team"><span>Cedric YAMEOGO</span><span>Prisca Nana</span><span>Aman YABRE</span><span>GRACE BAMOUNI</span></div>
<div class="meta">Sujet T18 — HomeService : Local Artisans Marketplace<br>Advanced Mobile Development · Year 3 · Burkina Institute of Technology<br>Enseignant : Dr Lebian Wilfried NIKIEMA · Novembre 2026</div>
</div>

<div class="pagebreak"></div>

# A. Produit

## Contexte et problématique

Au Burkina Faso, trouver un plombier, un électricien ou un menuisier repose encore largement sur le bouche-à-oreille. Le client a peu d'éléments pour juger de la fiabilité d'un artisan, les prix et délais sont annoncés oralement et rien ne trace l'engagement pris. De leur côté, les artisans compétents restent peu visibles au-delà de leur réseau personnel et peinent à prouver leurs qualifications.

**Problématique :** comment permettre à un particulier de trouver rapidement un artisan fiable, d'obtenir des devis écrits et comparables et de suivre l'intervention, tout en donnant aux artisans une visibilité et une crédibilité vérifiables ?

## Solution proposée

FasoSkills est une application mobile Flutter adossée à une API REST Node.js. Le client publie une demande d'intervention ; les artisans du métier concerné envoient des devis chiffrés (montant en FCFA, délai) ; le client accepte un seul devis, échange avec l'artisan par messagerie temps réel, confirme la fin des travaux puis note l'artisan. Un espace d'administration, intégré à la même application et réservé au rôle `admin`, vérifie les pièces justificatives des artisans (badge « Vérifié ») et modère la plateforme.

## Objectifs

| Objectif | Indicateur de réussite |
| :--- | :--- |
| Mettre en relation clients et artisans de proximité | Recherche par métier, nom et ville ; profils détaillés |
| Rendre les prix transparents et comparables | Devis écrits, un seul accepté par demande |
| Instaurer la confiance | Badge vérifié après contrôle des pièces ; avis liés à une mission terminée |
| Réagir vite | Devis, acceptations et messages poussés en temps réel |
| Garantir la sécurité et la qualité | Contrôle d'accès par rôle et par objet, tests automatisés, intégration continue |

## Acteurs

| Acteur | Rôle technique | Principaux droits |
| :--- | :--- | :--- |
| Visiteur | — | S'inscrire, se connecter, réinitialiser son mot de passe |
| Client | `client` | Rechercher, publier et annuler ses demandes, comparer et accepter un devis, discuter, noter |
| Artisan | `artisan` | Gérer son profil, consulter les demandes de son métier, envoyer ou retirer un devis, suivre ses missions |
| Administrateur | `admin` + rôle d'administration | Vérifier les artisans, gérer utilisateurs, catégories, demandes et réclamations, modérer, consulter l'audit |

Les administrateurs ont un rôle d'administration : `SUPER_ADMIN` (tous les droits, paramètres, gestion des administrateurs), `ADMIN`, `MODERATOR` ou `SUPPORT` (permissions limitées par module).

## User stories

<table class="compact">
<thead><tr><th>ID</th><th>En tant que…</th><th>je veux…</th><th>afin de…</th><th>Priorité</th></tr></thead>
<tbody>
<tr><td>US01</td><td>visiteur</td><td>créer un compte client ou artisan</td><td>accéder à la plateforme</td><td>Must</td></tr>
<tr><td>US02</td><td>utilisateur</td><td>me connecter et rester connecté grâce à un jeton renouvelé</td><td>ne pas ressaisir mes identifiants</td><td>Must</td></tr>
<tr><td>US03</td><td>utilisateur</td><td>me déconnecter</td><td>révoquer ma session</td><td>Must</td></tr>
<tr><td>US04</td><td>client</td><td>rechercher des artisans par nom, métier ou catégorie</td><td>trouver le bon professionnel</td><td>Must</td></tr>
<tr><td>US05</td><td>client</td><td>consulter le profil d'un artisan (note, avis, badge)</td><td>évaluer sa fiabilité</td><td>Must</td></tr>
<tr><td>US06</td><td>client</td><td>publier une demande (métier, titre, description, ville)</td><td>recevoir des devis</td><td>Must</td></tr>
<tr><td>US07</td><td>client</td><td>annuler ma demande</td><td>retirer un besoin devenu inutile</td><td>Must</td></tr>
<tr><td>US08</td><td>artisan</td><td>voir les demandes ouvertes de mon métier</td><td>trouver des chantiers</td><td>Must</td></tr>
<tr><td>US09</td><td>artisan</td><td>envoyer un devis (montant, délai, message)</td><td>proposer mes services</td><td>Must</td></tr>
<tr><td>US10</td><td>client</td><td>voir les devis de mes demandes, et elles seules</td><td>comparer sans exposer mes offres</td><td>Must</td></tr>
<tr><td>US11</td><td>client</td><td>accepter un seul devis</td><td>engager l'artisan (les autres sont refusés)</td><td>Must</td></tr>
<tr><td>US12</td><td>client</td><td>noter l'artisan après une mission terminée</td><td>informer les autres clients</td><td>Must</td></tr>
<tr><td>US13</td><td>administrateur</td><td>vérifier ou refuser un artisan après contrôle de ses pièces</td><td>garantir la confiance</td><td>Must</td></tr>
<tr><td>US14</td><td>client / artisan</td><td>échanger des messages en temps réel</td><td>organiser l'intervention</td><td>Should</td></tr>
<tr><td>US15</td><td>client / artisan</td><td>être notifié instantanément d'un devis ou d'une acceptation</td><td>réagir sans délai</td><td>Should</td></tr>
<tr><td>US16</td><td>utilisateur</td><td>réinitialiser mon mot de passe par un code reçu par email</td><td>récupérer mon compte</td><td>Should</td></tr>
<tr><td>US17</td><td>administrateur</td><td>suspendre un compte et modérer un contenu signalé</td><td>protéger la communauté</td><td>Should</td></tr>
<tr><td>US18</td><td>client</td><td>consulter les artisans déjà chargés en cas de réseau instable</td><td>utiliser l'application hors connexion</td><td>Should</td></tr>
<tr><td>US19</td><td>client</td><td>joindre des photos à ma demande</td><td>illustrer la panne</td><td>Could</td></tr>
<tr><td>US20</td><td>client / artisan</td><td>signaler un contenu ou ouvrir une réclamation depuis l'application</td><td>alerter la modération</td><td>Could</td></tr>
</tbody>
</table>

# B. Modèle de données

La base MongoDB est modélisée avec Mongoose. Les identifiants sont des `ObjectId` ; tous les documents ont `createdAt` / `updatedAt`.

<table class="compact">
<thead><tr><th>Collection</th><th>Champs principaux</th><th>Relations</th></tr></thead>
<tbody>
<tr><td><code>users</code></td><td>email (unique), phone, fullName, passwordHash, role, adminRole, permissions[], isSuspended, profilePicture</td><td>—</td></tr>
<tr><td><code>artisanprofiles</code></td><td>specialty, city, experienceYears, bio, availability, rating, reviewsCount, completedJobs, verificationStatus, documents[]</td><td>userId → users (1-1), category → categories</td></tr>
<tr><td><code>categories</code></td><td>name, slug (uniques), icon, description, isActive</td><td>—</td></tr>
<tr><td><code>servicerequests</code></td><td>title, description, city, address, photos[], status</td><td>clientId → users, categoryId → categories, acceptedQuoteId → quotes</td></tr>
<tr><td><code>quotes</code></td><td>amount (FCFA), estimatedDays, message, status</td><td>requestId → servicerequests, artisanId → artisanprofiles</td></tr>
<tr><td><code>reviews</code></td><td>rating (1–5), comment</td><td>requestId (unique), clientId, artisanId</td></tr>
<tr><td><code>conversations</code> / <code>messages</code></td><td>participants[], lastMessage ; text, isRead</td><td>message.conversationId → conversations, senderId → users</td></tr>
<tr><td><code>notifications</code></td><td>type, title, body, data, isRead</td><td>userId → users</td></tr>
<tr><td><code>reports</code> / <code>moderationlogs</code></td><td>targetType, reason, status, targetSnapshot ; action, reason</td><td>reporterId / adminId → users</td></tr>
<tr><td><code>claims</code></td><td>claimNumber, subject, category, status, priority, internalNotes[], decision, sanction</td><td>requesterId, targetUserId → users ; serviceRequestId</td></tr>
<tr><td><code>auditlogs</code></td><td>actorName, actorRole, action, module, description, ip, status</td><td>adminId → users</td></tr>
<tr><td><code>platformsettings</code></td><td>maintenanceMode, registrationOpen, commissionRate, serviceZones, security{}, notifications{}</td><td>document unique</td></tr>
<tr><td><code>refreshtokens</code> / <code>passwordresets</code></td><td>tokenHash, isRevoked ; codeHash, attempts (empreintes uniquement)</td><td>userId → users</td></tr>
</tbody>
</table>

## Embed ou référence

| Relation | Choix | Raison |
| :--- | :--- | :--- |
| Utilisateur → profil artisan | Référence | Seuls les artisans ont un profil ; le document d'authentification reste léger. |
| Demande → devis | Référence | Nombre de devis non borné ; autorisation fine par devis ; index unique (requestId, artisanId). |
| Artisan → avis | Référence | Croissance non bornée (anti-pattern du tableau illimité) ; avis paginés par `artisanId`. |
| Conversation → messages | Référence | Des centaines de messages par conversation ; pagination et compteurs de non-lus. |
| Profil artisan → pièces justificatives | **Embed** | Quelques documents, toujours lus avec le profil, jamais interrogés seuls. |
| Réclamation → notes internes | **Embed** | Petit historique propre à la réclamation, lu en bloc. |
| Paramètres → règles de sécurité | **Embed** | Sous-document de configuration, toujours lu en entier. |
| Notification → données de navigation | **Embed** | Petit objet libre (`requestId`, `conversationId`…) servant au lien profond. |

## Index

| Collection | Index | Usage |
| :--- | :--- | :--- |
| users | `email` unique ; `role` ; `isSuspended` | Connexion, filtres d'administration |
| artisanprofiles | `userId` unique ; `{category, city}` ; `{verificationStatus, createdAt}` ; texte sur `specialty` + `bio` | Recherche, file de vérification |
| servicerequests | `{city, status}` ; `createdAt` ; `clientId` ; `categoryId` | Fil des artisans, « mes demandes » |
| quotes | `{requestId, artisanId}` unique | Un seul devis par artisan et par demande |
| reviews | `requestId` unique ; `{artisanId, createdAt}` | Un avis par mission, liste paginée |
| messages | `{conversationId, createdAt}` ; `{conversationId, isRead, senderId}` | Historique, non-lus |
| notifications | `{userId, createdAt}` ; `{userId, isRead}` | Centre de notifications |
| refreshtokens / passwordresets | `tokenHash` unique ; TTL sur `expiresAt` | Expiration automatique des jetons et codes |
| auditlogs / claims | `{module, action, createdAt}` ; `{status, priority, createdAt}` | Journal filtré, file de réclamations |

<div class="pagebreak"></div>

# C. API

Toutes les routes sont préfixées par `/api`. Les entrées sont validées par Zod (422 en cas d'échec) ; les erreurs suivent le format unique `{ error: { code, message, details } }`. **401** : jeton absent ou invalide ; **403** : rôle, permission ou propriété insuffisants.

<table class="compact">
<thead><tr><th>Méthode</th><th>Chemin</th><th>Rôle</th><th>Succès</th><th>Erreurs</th><th>Règle d'autorisation</th></tr></thead>
<tbody>
<tr><td>POST</td><td>/auth/register</td><td>Public</td><td>201</td><td>403, 409, 422</td><td>Rôle client ou artisan uniquement ; refusé si inscriptions fermées</td></tr>
<tr><td>POST</td><td>/auth/login</td><td>Public</td><td>200</td><td>401, 403, 422, 503</td><td>403 si compte suspendu ; 503 en maintenance (hors admin)</td></tr>
<tr><td>POST</td><td>/auth/refresh</td><td>Public</td><td>200</td><td>401, 403</td><td>Jeton de rafraîchissement valide, non révoqué ; rotation</td></tr>
<tr><td>POST</td><td>/auth/logout</td><td>Public</td><td>200</td><td>422</td><td>Révoque le jeton fourni</td></tr>
<tr><td>GET / PATCH</td><td>/auth/me</td><td>Connecté</td><td>200</td><td>401, 422</td><td>Son propre profil</td></tr>
<tr><td>POST</td><td>/auth/change-password</td><td>Connecté</td><td>200</td><td>401, 422</td><td>Mot de passe actuel requis ; sessions révoquées</td></tr>
<tr><td>POST</td><td>/auth/forgot-password · /verify-reset-code · /reset-password</td><td>Public</td><td>200</td><td>400, 422, 503</td><td>Code OTP : 10 min, 5 essais, usage unique ; réponse identique si email inconnu</td></tr>
<tr><td>GET</td><td>/categories · /categories/:id</td><td>Public</td><td>200</td><td>404</td><td>Catégories inactives visibles des admins seulement</td></tr>
<tr><td>POST / PATCH / DELETE</td><td>/categories(/:id)</td><td>Admin</td><td>201 / 200 / 204</td><td>404, 409, 422</td><td>Suppression refusée si la catégorie est utilisée</td></tr>
<tr><td>GET</td><td>/artisans · /artisans/:id</td><td>Public</td><td>200</td><td>404, 422</td><td>Recherche, filtres, pagination (limite 50)</td></tr>
<tr><td>GET / PUT</td><td>/artisans/me · /artisans/me/stats</td><td>Artisan</td><td>200</td><td>401, 403, 422</td><td>Son propre profil uniquement</td></tr>
<tr><td>PUT</td><td>/artisans/:id</td><td>Artisan, admin</td><td>200</td><td>403, 404</td><td>Propriétaire du profil ou admin</td></tr>
<tr><td>POST</td><td>/artisans/:id/verify</td><td>Admin</td><td>200</td><td>403, 404, 409</td><td>Notifie l'artisan</td></tr>
<tr><td>GET</td><td>/requests · /requests/:id</td><td>Connecté</td><td>200</td><td>403, 404</td><td>Client : ses demandes ; artisan : demandes ouvertes et ses missions</td></tr>
<tr><td>GET</td><td>/requests/stats</td><td>Client</td><td>200</td><td>403</td><td>Ses propres compteurs</td></tr>
<tr><td>POST</td><td>/requests</td><td>Client</td><td>201</td><td>403, 422</td><td>Diffusée aux artisans du métier</td></tr>
<tr><td>PUT / DELETE</td><td>/requests/:id</td><td>Propriétaire, artisan retenu, admin</td><td>200</td><td>403, 404, 409, 422</td><td>Transitions de statut contrôlées ; l'artisan retenu peut déclarer « terminé »</td></tr>
<tr><td>POST</td><td>/quotes</td><td>Artisan</td><td>201</td><td>403, 409, 422</td><td>Demande en attente ; un devis par artisan</td></tr>
<tr><td>GET</td><td>/quotes/mine · /quotes/request/:requestId</td><td>Artisan / client</td><td>200</td><td>403, 404</td><td>Le client voit tous les devis de sa demande, l'artisan seulement le sien</td></tr>
<tr><td>POST</td><td>/quotes/:id/accept · /reject</td><td>Client</td><td>200</td><td>403, 404, 409</td><td>Propriétaire de la demande ; acceptation atomique, les autres devis sont refusés</td></tr>
<tr><td>DELETE</td><td>/quotes/:id</td><td>Artisan</td><td>204</td><td>403, 404, 409</td><td>Auteur du devis, tant qu'il est en attente</td></tr>
<tr><td>POST</td><td>/reviews</td><td>Client</td><td>201</td><td>403, 409, 422</td><td>Demande terminée, auteur de la demande, un seul avis</td></tr>
<tr><td>GET</td><td>/reviews/artisan/:artisanId</td><td>Public</td><td>200</td><td>404</td><td>Avis paginés</td></tr>
<tr><td>GET / POST</td><td>/chat/conversations(/:id)(/messages)(/read) · /chat/unread-count</td><td>Connecté</td><td>200 / 201</td><td>403, 404, 422</td><td>Participants de la conversation uniquement</td></tr>
<tr><td>GET / POST / PATCH</td><td>/notifications · /unread-count · /read-all · /:id/read</td><td>Connecté</td><td>200</td><td>401, 404</td><td>Ses propres notifications</td></tr>
<tr><td>POST</td><td>/reports</td><td>Connecté</td><td>201</td><td>404, 422</td><td>Signalement d'une demande, d'un avis ou d'un message</td></tr>
<tr><td>GET</td><td>/admin/stats · /admin/settings · /admin/moderation-logs</td><td>Admin</td><td>200</td><td>401, 403</td><td>Tout administrateur</td></tr>
<tr><td>GET / PATCH / POST</td><td>/admin/users(/:id)(/suspend)</td><td>Admin</td><td>200</td><td>403, 404, 422</td><td>Permission <code>users:read</code> / <code>users:write</code> ; suspension = sessions révoquées</td></tr>
<tr><td>GET / POST</td><td>/admin/artisans(/:id)(/verify | /reject)</td><td>Admin</td><td>200</td><td>403, 404, 409, 422</td><td><code>artisans:read</code> / <code>artisans:write</code> ; motif obligatoire pour un refus</td></tr>
<tr><td>GET / PATCH</td><td>/admin/requests(/:id)(/status) · /admin/categories</td><td>Admin</td><td>200</td><td>403, 404, 422</td><td><code>requests:*</code>, <code>categories:read</code></td></tr>
<tr><td>GET / PATCH / POST</td><td>/admin/claims(/:id)(/notes)</td><td>Admin</td><td>200</td><td>403, 404, 422</td><td><code>claims:read</code> / <code>claims:write</code></td></tr>
<tr><td>GET / PATCH / DELETE</td><td>/admin/reports(/:id) · /admin/content/:type/:id</td><td>Admin</td><td>200 / 204</td><td>403, 404</td><td><code>reports:*</code> ; suppression journalisée</td></tr>
<tr><td>GET / POST / PATCH / DELETE</td><td>/admin/administrators(/:id)</td><td>SUPER_ADMIN (lecture : ADMIN)</td><td>200 / 201</td><td>403, 404, 409, 422</td><td>Seul un SUPER_ADMIN nomme un SUPER_ADMIN</td></tr>
<tr><td>GET</td><td>/admin/audit-logs</td><td>Admin</td><td>200</td><td>403</td><td>Permission <code>logs:read</code></td></tr>
<tr><td>PUT</td><td>/admin/settings</td><td>SUPER_ADMIN</td><td>200</td><td>403, 422</td><td>Maintenance, inscriptions, commission, zones</td></tr>
<tr><td>WS</td><td>/ws?token=…</td><td>Connecté</td><td>101</td><td>401</td><td>Canal privé <code>user:&lt;id&gt;</code> ; salons de conversation pour les participants</td></tr>
</tbody>
</table>

<p class="small muted">Les rôles <code>SUPER_ADMIN</code> et <code>ADMIN</code> disposent de toutes les permissions de module ; <code>MODERATOR</code> et <code>SUPPORT</code> n'ont que leurs permissions listées. Le tableau regroupe les 76 routes déclarées dans <code>api/src/modules/*/*.routes.ts</code>.</p>

# D. Application

## Maquettes fonctionnelles (wireframes)

<div class="wires">
  <div class="wire"><div class="t">Connexion</div><div class="b h">Bandeau « Bienvenue »</div><div class="b">Email</div><div class="b">Mot de passe · œil</div><div class="b">Mot de passe oublié ?</div><div class="b btn">Se connecter</div><div class="grow"></div><div class="b">Créer un compte</div></div>
  <div class="wire"><div class="t">Accueil client</div><div class="b h">Carrousel</div><div class="b">À suivre : demande en cours</div><div class="b">À suivre : devis à comparer</div><div class="b">Corps de métier (grille)</div><div class="grow"></div><div class="nav"><span>Accueil</span><span>Disc.</span><span>+</span><span>Dem.</span><span>Profil</span></div></div>
  <div class="wire"><div class="t">Ma demande</div><div class="b h">Métier · statut · titre · lieu</div><div class="b">Devis reçus (n)</div><div class="b h">Artisan · montant · délai · message</div><div class="b btn">Discuter · Refuser · Accepter</div><div class="grow"></div><div class="b">Annuler la demande</div></div>
  <div class="wire"><div class="t">Demande (artisan)</div><div class="b h">Détail de la demande</div><div class="b">Montant (FCFA) · Délai</div><div class="b h">Message au client</div><div class="b btn">Envoyer le devis</div><div class="grow"></div><div class="nav"><span>Acc.</span><span>Dem.</span><span>Disc.</span><span>Miss.</span><span>Prof.</span></div></div>
  <div class="wire"><div class="t">Admin · tableau de bord</div><div class="b">Utilisateurs · Artisans</div><div class="b">Demandes · Devis</div><div class="b">Catégories</div><div class="b h">Artisan à vérifier · Vérifier / Refuser</div><div class="grow"></div><div class="nav"><span>Bord</span><span>Util.</span><span>Art.</span><span>Cat.</span><span>Plus</span></div></div>
</div>

<div class="avoid">
<h2>Carte de navigation</h2>
<p>Navigation déclarative (<code>go_router</code>) avec un garde par rôle : chaque rôle n'accède qu'à son espace ; <code>/chat/*</code>, <code>/notifications</code> et <code>/change-password</code> sont partagés.</p>
<div class="diagram">
  <div class="layer"><div class="box soft"><b>/splash</b><span>restauration de session</span></div><div class="harrow">→</div><div class="box soft"><b>/login</b><span>/register · /forgot-password</span></div></div>
  <div class="arrow">▼ selon le rôle connecté ▼</div>
  <div class="layer">
    <div class="box"><b>Espace client</b><span>/home · /discussions · /requests · /profile<br>→ /artisans(/:id) · /request-quote · /requests/:id</span></div>
    <div class="box"><b>Espace artisan</b><span>/agent/home · /agent/requests · /agent/discussions<br>/agent/missions · /agent/profile → /agent/requests/:id</span></div>
    <div class="box"><b>Espace admin</b><span>/admin/dashboard · users · artisans(/:id) · categories<br>requests · claims · stats · administrators · audit-logs · settings · moderation · profile</span></div>
  </div>
  <div class="arrow">▼ partagés ▼</div>
  <div class="layer"><div class="box soft"><b>/chat/:conversationId · /notifications · /change-password</b></div></div>
</div>
</div>

## Fonctionnalités et BLoC

| Fonctionnalité | BLoC / Cubit | Événements principaux |
| :--- | :--- | :--- |
| Authentification | `AuthBloc` | CheckAuthStatus, LoginSubmitted, RegisterSubmitted, LogoutRequested |
| Mot de passe oublié | `PasswordResetCubit` | requestCode, verifyCode, resetPassword |
| Recherche d'artisans | `ArtisanListBloc` | LoadArtisans, SearchQueryChanged (debounce 300 ms), RefreshArtisans |
| Demandes du client | `RequestBloc`, `RequestDetailCubit` | LoadMyRequests, CreateRequestSubmitted, CancelRequestOptimistic |
| Travail de l'artisan | `ArtisanWorkCubit` | chargement des demandes, devis et missions, mises à jour temps réel |
| Messagerie | `ConversationsCubit`, `ChatBloc` | chargement, envoi, réception WebSocket |
| Notifications | `NotificationsCubit` | chargement, marquer comme lu, réception WebSocket |
| Administration | `AdminDashboardBloc`, `AdminArtisansBloc`, `CategoriesBloc`, `ModerationBloc` | statistiques, vérification, catégories, signalements |

# E. Architecture

## Système

<div class="diagram">
  <div class="layer"><div class="box fill" style="width:520px"><b>Application Flutter FasoSkills (Android · iOS · Web)</b><span>Espaces client, artisan et administration · BLoC · go_router · get_it</span></div></div>
  <div class="arrow">▼ HTTPS REST (JSON, JWT Bearer) &nbsp;·&nbsp; WebSocket /ws authentifié ▼</div>
  <div class="layer"><div class="box dark" style="width:520px"><b>API FasoSkills — Node.js 24 · Express 5 · TypeScript</b><span>routes → validation Zod → contrôleurs → services → modèles · Helmet · CORS · rate limiting · RBAC</span></div></div>
  <div class="layer">
    <div class="box" style="width:170px"><b>MongoDB</b><span>Atlas (production) · local (Docker)</span></div>
    <div class="box" style="width:170px"><b>Serveur SMTP</b><span>codes OTP par email</span></div>
    <div class="box" style="width:170px"><b>GitHub Actions</b><span>tests et analyse à chaque push</span></div>
  </div>
</div>

## Couches d'une fonctionnalité : « Mes demandes »

<div class="diagram">
  <div class="layer">
    <div class="box"><b>presentation</b><span>MyRequestsScreen<br>RequestDetailScreen</span></div><div class="harrow">⇄</div>
    <div class="box"><b>BLoC</b><span>RequestBloc<br>événements → états</span></div><div class="harrow">→</div>
    <div class="box soft"><b>domain</b><span>RequestRepository (contrat)<br>ServiceRequest, Quote</span></div><div class="harrow">←</div>
    <div class="box"><b>data</b><span>RequestRepositoryImpl<br>→ Result&lt;T&gt; / Failure</span></div><div class="harrow">→</div>
    <div class="box dark"><b>core</b><span>ApiClient (HTTP, JWT)<br>WebSocketClient</span></div>
  </div>
</div>

La couche `domain` est en Dart pur ; `data` convertit les réponses et erreurs HTTP en `Result` ; l'écran ne connaît que le BLoC, injecté par `get_it`.

# F. Planification

## Répartition des responsabilités

D'après le plan de répartition validé par l'équipe (25 novembre 2026) :

| Membre | Responsabilité principale |
| :--- | :--- |
| Cedric YAMEOGO | Interfaces Flutter des espaces client et artisan |
| Prisca Nana | API des espaces client et artisan, temps réel, lien avec l'administration |
| Aman YABRE | Administration : interface Flutter et API d'administration |
| GRACE BAMOUNI | Documentation et livrables académiques (conception, rapport, présentation) |

**Tableau de suivi des tâches :** <span class="todo">lien à fournir par l'équipe (aucun tableau n'est référencé dans le dépôt)</span>

## Jalons

| Jalon | Contenu |
| :--- | :--- |
| M1 — Conception | Ce document : produit, données, API, application, architecture, plan |
| M2 — Squelette fonctionnel | Authentification de bout en bout, liste des artisans, intégration continue |
| M3 — Fonctionnalités complètes | Règles métier T18, tests API et BLoC |
| M4 — Version finale | Temps réel, administration, rapport, APK v1.0.0, API déployée, vidéo |

## Risques

| Risque | Type | Probabilité / impact | Mesure |
| :--- | :--- | :--- | :--- |
| Réseau mobile instable | Technique | Élevée / élevé | Cache puis réseau, délais d'attente, messages d'erreur avec relance |
| Coupure du WebSocket | Technique | Moyenne / moyen | Reconnexion automatique (2 à 32 s) ; données relues par REST |
| Deux acceptations simultanées d'un devis | Technique | Faible / élevé | Mise à jour atomique : le premier verrouille la demande |
| Fuite de secrets | Sécurité | Faible / élevé | `.env` ignoré, `.env.example` sans secret, validation Zod au démarrage |
| Hébergement indisponible (Render, Atlas) | Technique | Moyenne / élevé | Vidéo de démonstration de secours ; lancement local en Docker |
| Charge inégale entre membres | Organisation | Moyenne / élevé | Revue de code croisée, chaque membre explique l'architecture globale |
| Conflits de fusion | Organisation | Moyenne / moyen | Branches par fonctionnalité, pull requests, CI obligatoire |
