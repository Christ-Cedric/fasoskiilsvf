# SOUTENANCE FINALE DU PROJET : FASOSKILLS
## Sujet T18 – HomeService (Local Artisans Marketplace)
**Advanced Mobile Development – Year 3 (BIT)**  
**Enseignant :** Dr Lebian Wilfried NIKIEMA  
**Format officiel :** 25 minutes (3 min setup, 7 min slides, 7 min démo live, 8 min questions jury)

---

## SLIDE 1 : TITRE & PRÉSENTATION DE L'ÉQUIPE (0:00 - 0:45)

```
========================================================================
                              FASOSKILLS
            La plateforme de mise en relation de confiance 
                     entre clients et artisans locaux
========================================================================
Sujet : T18 - HomeService (Local Artisans Marketplace)
Stack : Flutter (BLoC) • Node.js (Express 5 + TypeScript) • MongoDB Atlas
```

### Rôles et Répartition des Responsabilités (Section 2.2) :
- **Team Lead & Integration** : *[Nom de l'étudiant 1]* — Coordination, planification, revue finale des PRs, intégration monorepo.
- **API Lead & Security** : *[Nom de l'étudiant 2]* — Conception de l'API REST, schéma de données Mongoose, sécurité RBAC, tests d'intégration Vitest.
- **App Lead & Architecture** : *[Nom de l'étudiant 3]* — Clean Architecture Flutter, feature-first, injection de dépendances, route guards.
- **Quality & State Management Lead** : *[Nom de l'étudiant 4]* — Logique BLoC/Cubit, optimistic updates & transformers, pipeline CI GitHub Actions.
- **Product / UX Lead** : *[Nom de l'étudiant 5]* — Parcours clients/artisans/admins, gestion des 4 états d'UI (loading/empty/error/content), accessibilité.

> *"Chaque membre a contribué à la fois sur l'API et sur l'application mobile Flutter, conformément au Project Book."*

---

## SLIDE 2 : LE PROBLÈME MÉTIER & LA VALEUR AJOUTÉE (0:45 - 1:45)

### Le Contexte (Burkina Faso / Afrique de l'Ouest) :
- Trouver un électricien, plombier ou maçon qualifié repose quasi-exclusivement sur le bouche-à-oreille informel.
- **Problèmes récurrents** :
  - Manque de traçabilité et devis opaques.
  - Risques d'escroquerie ou de travail non achevé.
  - Aucune visibilité numérique pour les artisans compétents.

### La Solution FasoSkills :
1. **Pour le Client** : Recherche géolocalisée par catégorie, soumission de besoin avec photos, réception et comparaison de devis compétitifs, système d'avis vérifiés post-mission.
2. **Pour l'Artisan** : Tableau de bord des opportunités locales, émission de devis formels, valorisation via un **badge artisan vérifié**.
3. **Pour l'Administrateur** : Modération des annonces, vérification rigoureuse des pièces d'identité et diplômes, traitement des réclamations avec traçabilité immuable (Audit Log).

---

## SLIDE 3 : ARCHITECTURE GLOBALE & CLEAN ARCHITECTURE (1:45 - 3:00)

### 1. Vue d'Ensemble du Système :
```
[ Application Flutter (Client / Artisan) ]      [ Console Flutter Web (Admin) ]
                 │                                              │
                 └───► [ HTTPS / JSON REST API (Node.js 24) ] ◄─┘
                                   │
                      [ Couche de Sécurité & RBAC ]
                                   │
                    ┌──────────────┴──────────────┐
                    ▼                             ▼
            [ MongoDB Atlas ]            [ Stockage Fichiers ]
```

### 2. Architecture en Couches Côté Flutter (Clean Architecture & Feature-First) :
- **`presentation/`** : Widgets UI déclaratifs sans logique métier, consommant des états de BLoC via `BlocBuilder` et `BlocListener`.
- **`domain/`** : Cœur métier pur (**aucun import Flutter ni Dio**). Définit les entités, les cas d'usage et les contrats d'interfaces des `Repository`.
- **`data/`** : Implémentation des contrats, modèles DTO avec sérialisation JSON, gestion du cache local (offline-first) et mapping unifié des erreurs HTTP en `Failure`.
- **`core/di/injection.dart`** : Composition root unique avec `get_it`.
- **`core/router/`** : Navigation déclarative sécurisée (`go_router`) avec redirection automatique selon le statut d'authentification.

---

## SLIDE 4 : CONCEPTION DE L'API REST & MODÈLE DE DONNÉES (3:00 - 4:15)

### 1. Principes d'Ingénierie de l'API (Section 3.1) :
- **Stack** : Node.js 24, Express 5, TypeScript en mode strict, validation Zod.
- **Ressources Liées** : `Users` ➔ `ArtisanProfiles` ➔ `Services` ➔ `JobRequests` ➔ `Quotes` ➔ `Reviews` + `Claims` & `AuditLogs`.
- **Validation Zod** : Chaque `body`, `query` et `param` est validé avant d'atteindre le contrôleur ; les champs non déclarés sont automatiquement rejetés.
- **Pagination & Indexation** : Pagination systématique plafonnée (`limit <= 50`), index simples et composés sur les clés de tri et de filtrage (`category`, `artisanId`, `status`, `createdAt`).

### 2. Gestion Unifiée des Erreurs :
Toutes les erreurs renvoient un format JSON standardisé :
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Données de formulaire invalides",
    "details": [{ "field": "proposedPrice", "issue": "Le montant doit être supérieur à zéro" }]
  }
}
```

---

## SLIDE 5 : SÉCURITÉ OWASP & GESTION DES RÔLES (RBAC) (4:15 - 5:30)

### 1. Authentification & Cycle de Vie des Tokens (A6) :
- Mots de passe hashés avec **bcrypt** (salt rounds = 12).
- **Access Token JWT court** (15 min) transmis dans le header `Authorization: Bearer <token>`.
- **Refresh Token rotatif (7 jours)** : stocké hashé en base MongoDB. À chaque rafraîchissement, l'ancien token est révoqué et remplacé par un nouveau.
- Stockage mobile sécurisé via `flutter_secure_storage` avec mutex d'exclusion mutuelle contre les conditions de concurrence (401 simultanés).

### 2. Contrôle d'Accès Objet (A7) & RBAC :
- **Règles métier strictes appliquées côté serveur** :
  - Un client A ne peut voir et accepter que les devis associés à sa propre demande.
  - Un artisan ne peut modifier que ses propres devis et prestations.
  - Un avis ne peut être posté que par le client ayant complété la mission avec cet artisan.
- **Matrice RBAC d'administration** :
  - `SUPER_ADMIN` : Droits absolus, protégé contre la suppression et la suspension.
  - `ADMIN` : Gestion des utilisateurs et de la plateforme.
  - `MODERATOR` : Validation des artisans et prestations, traitement des litiges.
  - `SUPPORT` : Suivi des demandes et assistance utilisateurs.

---

## SLIDE 6 : STATE MANAGEMENT (BLOC) & FONCTIONNALITÉS AVANCÉES (5:30 - 6:30)

### 1. Rigueur du State Management (Section 3.2) :
- Modélisation exhaustive des 4 états d'écran : `Loading`, `Empty`, `Error` (avec bouton *Réessayer*), et `Success` (contenu).
- **Optimistic Update avec Rollback** :
  - L'action (ex: annulation d'une demande) est appliquée immédiatement dans l'UI du client sans latence perçue.
  - En cas d'échec réseau ou serveur, l'état précédent est restauré avec affichage d'un `SnackBar` explicatif.
- **Event Transformer (`debounce`)** :
  - Filtrage de la frappe utilisateur dans la recherche des artisans (300 ms de debounce) pour économiser la bande passante et limiter les requêtes API.

### 2. Fonctionnalités Avancées (Section 3.4) :
- **Upload de fichiers & photos** : Intégration de photos réelles pour illustrer les besoins de réparation et soumettre les diplômes d'artisan.
- **Offline-First (Cache-then-network)** : Visualisation instantanée de la dernière liste d'artisans et demandes même sans connexion Internet.
- **Audit Logging Immuable** : Traçabilité administrative intégrale (adresse IP, horodatage, action, résultat).

---

## SLIDE 7 : STRATÉGIE DE TEST, CI/CD & BILAN (6:30 - 7:00)

### 1. Pyramide des Tests :
- **Backend (Vitest)** : **71 tests d'intégration passés à 100%** (authentification, transactions, isolation client/artisan, RBAC étendu, claims, modération).
- **Frontend (Flutter Test)** : **53 tests passés** (`bloc_test` validant les transitions d'états et tests de rendu UI responsive).
- **Qualité de code** : `flutter analyze` = **0 avertissement**, code rigoureusement formaté.

### 2. Pipeline d'Intégration Continue (GitHub Actions) :
- Déclenchement automatique sur chaque Pull Request :
  1. Validation du typage TypeScript (`tsc --noEmit`).
  2. Exécution des tests d'intégration backend avec base MongoDB en mémoire.
  3. Linter Flutter (`flutter analyze`) et exécution des tests unitaires/BLoC (`flutter test`).
  4. Interdiction de merge si le pipeline est rouge.

---

## SCÉNARIO DE LA DÉMO EN DIRECT (LIVE DEMO - 7 MINUTES)

> *Conformément au barème (Section 6), la démo illustre un scénario réel impliquant 2 rôles simultanés (sur 2 téléphones ou 1 téléphone + client REST/Web).*

### Étape 1 : Le Client exprime son besoin (0:00 - 2:00)
1. Connexion en tant que Client sur l'application mobile.
2. Démonstration du **Cache-then-network** : consultation des artisans en mode hors ligne.
3. Recherche d'un électricien avec saisie dynamique (démonstration du **debounce transformer**).
4. Création d'une nouvelle demande de dépannage avec description, localisation et photo.
5. Démonstration de l'**Optimistic Update** : modification instantanée du statut dans la liste locale.

### Étape 2 : L'Artisan répond et chiffre l'intervention (2:00 - 4:00)
1. Connexion sur le second terminal en tant qu'Artisan.
2. Notification et consultation de la nouvelle demande disponible dans sa zone géographique.
3. Émission d'un devis chiffré (montant, délai d'intervention, détails techniques).
4. Validation des règles serveur (A7) : tentative simulée d'un artisan tiers d'accéder au devis rejetée avec code 403.

### Étape 3 : Acceptation et Cycle de Vie de la Mission (4:00 - 5:30)
1. Le Client reçoit le devis sur son écran, compare et clique sur **"Accepter le devis"**.
2. La demande passe automatiquement en statut `IN_PROGRESS` (mission en cours).
3. Une fois l'intervention terminée, l'Artisan clique sur **"Marquer comme achevée"**.
4. Le Client valide la clôture et soumet une note avec avis (5 étoiles).

### Étape 4 : L'Administration & la Traçabilité (5:30 - 7:00)
1. Connexion sur l'espace d'administration avec le compte Super Admin.
2. Visualisation du tableau de bord avec les statistiques réelles synchronisées.
3. Validation d'un nouvel artisan : passage du statut "En attente" à "Vérifié" (attribution du badge).
4. Consultation de la page **Logs et Journal d'Audit** : démonstration en direct de l'inscription immuable de l'action (`VERIFY_ARTISAN`, IP, horodatage).

---

## PRÉPARATION AUX QUESTIONS DU JURY (8 MINUTES)

### Q1 : « Ouvrez le fichier qui rafraîchit le token. Que se passe-t-il si 3 requêtes échouent avec 401 en même temps ? »
- **Fichier à ouvrir** : `app/lib/core/network/api_client.dart` (ou intercepteur Dio / HttpClient).
- **Réponse technique** :  
  *"Nous utilisons un système de verrou (mutex / Completer en Dart). Lorsque la première requête reçoit une 401, elle initie le rafraîchissement auprès de l'endpoint `/api/auth/refresh`. Les deux requêtes suivantes détectent que le rafraîchissement est déjà en cours et attendent la résolution du même Future. Une fois le nouveau jeton obtenu et enregistré dans le secure storage, les trois requêtes rejouent leur appel avec le nouveau Bearer token sans déconnecter l'utilisateur."*

### Q2 : « Montrez-moi la requête qui liste les commandes. Qu'est-ce qui empêche un autre utilisateur de les voir ? »
- **Fichiers à ouvrir** : `api/src/modules/requests/request.controller.ts` & `request.service.ts`.
- **Réponse technique** :  
  *"La requête de listing ne fait jamais confiance aux paramètres passés par le client. Elle extrait l'identifiant et le rôle directement depuis le token JWT vérifié par le middleware (`req.user.id`). Le filtre MongoDB applique strictement `{ clientId: req.user.id }` pour un client, et `{ artisanId: req.user.id }` pour un artisan. Côté base de données, un utilisateur ne peut mathématiquement pas récupérer les données d'un tiers."*

### Q3 : « Pourquoi avoir choisi un BLoC plutôt qu'un Cubit ici ? Quel transformer avez-vous utilisé ? »
- **Fichier à ouvrir** : `app/lib/features/artisan/presentation/bloc/artisan_search_bloc.dart`.
- **Réponse technique** :  
  *"Nous avons privilégié un BLoC sur la recherche d'artisans parce qu'il permet de manipuler les flux d'événements avec des event transformers avancés. Nous avons appliqué `debounceTime(const Duration(milliseconds: 300))` pour attendre que l'utilisateur termine sa saisie avant d'interroger le repository, évitant ainsi un bombardement de requêtes inutiles."*

### Q4 : « Ce test est vert. Cassez le code qu'il teste et montrez qu'il passe au rouge. »
- **Fichier de test** : `api/test/workflow.test.ts` ou `api/test/admin-extended.test.ts`.
- **Démonstration** :  
  1. Ouvrir le service et supprimer la vérification d'autorisation (ex: commenter `if (quote.artisanId !== userId) throw new ForbiddenError()`).
  2. Lancer `npm test` dans le terminal.
  3. Le test d'autorisation échoue immédiatement avec une erreur explicite.
  4. Rétablir le code et relancer : le test redevient vert.

### Q5 : « Que se passe-t-il si le réseau coupe au moment où l'utilisateur appuie sur ce bouton ? »
- **Réponse technique** :  
  *"Grâce à notre implémentation d'optimistic update avec rollback, l'interface affiche instantanément l'action voulue. Cependant, la couche réseau intercepte l'exception de connectivité (SocketException / DioException), mappe l'erreur en un `NetworkFailure`, déclenche un rollback de l'état du BLoC vers son état initial et informe l'utilisateur par un SnackBar avec bouton Réessayer."*
