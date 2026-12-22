# Contrat du projet : Application de Gestion Événementielle

Ce fichier est la **source de vérité**. Si un nom de champ ou une route change, on modifie d'abord ce fichier, on prévient le groupe, puis on code.

## 1. Architecture du repo

```
/
├─ backend/                      Laravel (API)
│  ├─ app/Http/Controllers/Api/  AuthController, EventController, SubscriptionController,
│  │                             AnnouncementController, NotificationController, ReservationController
│  ├─ app/Http/Middleware/       RoleMiddleware
│  ├─ app/Models/                User, Event, Subscription, Announcement, UserNotification, Reservation
│  ├─ database/migrations|seeders
│  └─ routes/api.php
├─ mobile/                       Flutter
│  └─ lib/
│     ├─ main.dart, config.dart
│     ├─ models/                 user.dart, event.dart, announcement.dart, notification_item.dart, reservation.dart
│     ├─ services/api_service.dart   (seul fichier qui parle à l'API, mode useMock)
│     ├─ screens/                auth/, events/, notifications/, tickets/, organizer/, profile/
│     └─ widgets/
├─ docs/API_CONTRAT.md           ce fichier
└─ README.md                     installation
```

## 2. Qui fait quoi

| Membre | Backend (Laravel) | Mobile (Flutter) |
|---|---|---|
| A | Auth, Events, Subscriptions, Announcements, Notifications | - |
| B | - | ApiService, auth, liste/détail événements, abonnement, annonces, notifications, profil |
| C | Reservations (route, stock) | Écrans billets, Mes billets, espace organisateur (P2) |

Un fichier = un propriétaire. Pour modifier le fichier de quelqu'un d'autre, on le prévient.

## 3. Conventions

- Préfixe de toutes les routes : `/api`. Format JSON uniquement. Header : `Accept: application/json`.
- Authentification : `Authorization: Bearer <token>` (Laravel Sanctum).
- Noms de champs en `snake_case`. Dates en ISO 8601 (`2026-12-30T18:00:00Z`).
- Réponse d'un objet : `{ "data": {...} }`. Réponse d'une liste : `{ "data": [...] }` (pagination : voir `meta`).
- Rôles : `admin`, `organizer`, `participant`.
- Erreurs : 401 `{message}`, 403 `{message}`, 404 `{message}`, 422 `{message, errors:{champ:["..."]}}`.
- URL de l'API depuis le mobile : émulateur Android `http://10.0.2.2:8000/api`, vrai téléphone `http://IP_DU_PC:8000/api` (lancer `php artisan serve --host=0.0.0.0`).

## 4. Tables

| Table | Colonnes |
|---|---|
| users | id, name, email (unique), password, role, is_verified (bool, défaut false), timestamps |
| events | id, organizer_id (FK users), title, description, city, category, start_date, price (decimal, défaut 0), tickets_available (int), timestamps |
| subscriptions | id, user_id (FK), event_id (FK), unique(user_id, event_id), timestamps |
| announcements | id, event_id (FK), title, message, timestamps |
| user_notifications | id, user_id (FK), event_id (FK), message, is_read (bool, défaut false), timestamps |
| reservations | id, user_id (FK), event_id (FK), quantity, total_price, status (`confirmed`), timestamps |

Seeders : `admin@test.com`, `organizer@test.com` (is_verified = true), `participant@test.com`, mot de passe `password`, plus 5 événements de démo.

À l'inscription, un organizer reçoit is_verified = true (validation admin non implémentée).

## 5. Routes

P1 = obligatoire, P2 = si le temps le permet.

| Méthode | URL | Accès | Priorité | Corps / remarque |
|---|---|---|---|---|
| POST | /register | public | P1 | `name, email, password, role` (participant ou organizer) |
| POST | /login | public | P1 | `email, password` |
| POST | /logout | connecté | P1 | |
| GET | /me | connecté | P1 | |
| GET | /events | connecté | P1 | filtres `?city=&category=&date=&page=` |
| GET | /events/{id} | connecté | P1 | |
| POST | /events | organizer vérifié | P2 | `title, description, city, category, start_date, price, tickets_available` |
| PUT | /events/{id} | propriétaire | P2 | mêmes champs |
| DELETE | /events/{id} | propriétaire | P2 | |
| POST | /events/{id}/subscribe | connecté | P1 | |
| DELETE | /events/{id}/subscribe | connecté | P1 | |
| GET | /events/{id}/announcements | connecté | P1 | |
| POST | /events/{id}/announcements | propriétaire | P1 | `title, message` ; crée une notification par abonné |
| GET | /notifications | connecté | P1 | |
| PATCH | /notifications/{id}/read | connecté | P1 | |
| POST | /events/{id}/reserve | participant | P1 | `quantity` ; 422 si stock insuffisant |
| GET | /my-reservations | connecté | P1 | |

## 6. Formats JSON

```json
// POST /login ou /register -> 200/201
{ "token": "1|abc...", "user": { "id": 1, "name": "Awa", "email": "a@b.com", "role": "participant", "is_verified": false } }

// GET /events
{ "data": [ {
  "id": 1, "title": "Concert Live", "description": "...", "city": "Cotonou", "category": "Musique",
  "start_date": "2026-12-30T18:00:00Z", "price": 5000, "tickets_available": 120,
  "organizer_id": 2, "is_subscribed": false
} ], "meta": { "current_page": 1, "last_page": 3, "total": 25 } }

// GET /events/{id}
{ "data": { ...même objet qu'un événement de la liste... } }

// GET /events/{id}/announcements
{ "data": [ { "id": 1, "event_id": 1, "title": "Changement d'horaire", "message": "...", "created_at": "2026-12-21T10:00:00Z" } ] }

// GET /notifications
{ "data": [ { "id": 1, "event_id": 1, "message": "Nouvelle annonce : ...", "is_read": false, "created_at": "2026-12-21T10:00:00Z" } ] }

// POST /events/{id}/reserve  -> 201
{ "data": { "id": 1, "event_id": 1, "event_title": "Concert Live", "quantity": 2, "total_price": 10000, "status": "confirmed", "created_at": "..." } }

// Erreur de validation -> 422
{ "message": "Données invalides", "errors": { "email": ["Cet email est déjà utilisé."] } }
```

## 7. Règles Git

- Une branche par personne : `feat/api-core` (A), `feat/mobile-ecrans` (B), `feat/tickets` (C). Personne ne pousse sur `main` sauf le chef de projet pour la fondation.
- Chaque soir : `git checkout main && git pull`, puis `git checkout ta-branche && git merge main`, puis Pull Request vers `main`.
- Après chaque merge : tout le monde fait `git pull`. Backend : `composer install` et `php artisan migrate`. Mobile : `flutter pub get`.
- Jamais de `.env` ni de mot de passe dans le repo.
- Mardi soir : gel des fonctionnalités. Mercredi matin : corrections et APK de démo.

## 8. Parcours de démo (à faire marcher en priorité)

Connexion participant, liste des événements, abonnement à un événement, réservation d'un billet, notification reçue après une annonce de l'organisateur.

## 9. Espaces organisateur et administrateur (ajout)

Toutes les routes ci-dessous exigent un token. Une réponse 403 `{ "message": "Accès interdit." }` est renvoyée si le rôle ne correspond pas.

### Organisateur (rôle `organizer`)

`GET /organizer/dashboard` : chiffres de mes événements (réservations confirmées uniquement).

```json
{ "data": {
  "events_count": 2, "tickets_sold": 12, "revenue": 60000.0, "subscribers_count": 8,
  "events": [ { "id": 1, "title": "Concert Live", "city": "Cotonou", "start_date": "2026-12-30T18:00:00Z",
                "tickets_available": 108, "tickets_sold": 12, "revenue": 60000.0, "subscribers_count": 5 } ]
} }
```

### Administrateur (rôle `admin`)

- `GET /admin/stats` : `users_count`, `participants_count`, `organizers_count`, `pending_organizers_count`, `events_count`, `reservations_count`, `tickets_sold`, `revenue`.
- `GET /admin/users?role=organizer` : liste `{ id, name, email, role, is_verified, created_at }`.
- `POST /admin/users/{id}/verify` : valide un organisateur (`is_verified = true`). 422 si l'utilisateur n'est pas organisateur.
- `DELETE /admin/users/{id}/verify` : retire la validation. Un organisateur non validé reçoit 403 sur `POST /events`.
- `GET /admin/events` : tous les événements `{ id, title, city, start_date, price, tickets_available, tickets_sold, organizer_id, organizer_name }`.
- `DELETE /admin/events/{id}` : supprime n'importe quel événement (modération).