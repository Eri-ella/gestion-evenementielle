# État du projet

Échéance : mercredi 23/12. Gel du code : mardi soir.
Légende : ✅ fait · 🟡 en cours · ⬜ à faire. Chacun met à jour ses lignes.

## Backend (A)
| Fonctionnalité | Priorité | État |
|---|---|---|
| Migrations, modèles, seeders | P1 | ✅ |
| Auth (register, login, logout, me) | P1 | ✅ |
| Middleware des rôles | P1 | ✅ |
| Événements : liste + filtres + détail | P1 | ✅ |
| Abonnement / désabonnement | P1 | ✅ |
| Annonces + notifications aux abonnés | P1 | ✅ |
| Liste des notifications + marquer lue | P1 | ✅ |
| Événements : créer / modifier / supprimer | P2 | ✅ |

## Mobile écrans (B, Aryx)
| Fonctionnalité | Priorité | État |
|---|---|---|
| Thème, navigation, ApiService, mode mock | P1 | ✅ |
| Login + Register | P1 | ✅ |
| Liste des événements | P1 | ✅ |
| Détail + abonnement | P1 | ✅ (mock) |
| Annonces | P1 | ✅ (mock) |
| Notifications | P1 | ✅ (mock) |
| Profil + déconnexion | P1 | ✅ (mock) |
| Design selon les maquettes | P3 | ⬜ |

## Billets (C)
| Fonctionnalité | Priorité | État |
|---|---|---|
| Réservation API + contrôle du stock | P1 | ✅ |
| Écran réservation | P1 | ✅ (mock) |
| Écran Mes billets | P1 | ✅ (mock) |
| Espace organisateur (créer événement, annonce) | P2 | ✅ (mock) |

## Intégration (tous)
| Tâche | État |
|---|---|
| Passer useMock = false et tester chaque écran contre l'API | ⬜ |
| Parcours de démo : connexion, événements, abonnement, réservation, notification | ⬜ |

## Règles
- Ne touchez qu'à vos fichiers. Fichiers partagés (`main.dart`, `api_service.dart`) : ajoutez vos méthodes/routes, ne modifiez pas celles des autres.
- Commit et push chaque soir sur votre branche.
- Le contrat `docs/API_CONTRAT.md` est la référence : on ne change pas les noms de champs.

## Espaces par rôle (ajout)

| Fonctionnalité | Priorité | État |
|---|---|---|
| API : tableau de bord organisateur (`/organizer/dashboard`) | P2 | ✅ |
| API : administration (stats, validation des organisateurs, modération) | P2 | ✅ |
| Mobile : navigation et accueil propres à chaque rôle | P1 | ✅ (mock) |
| Mobile : tableau de bord organisateur | P2 | ✅ (mock) |
| Mobile : espace administrateur (stats, organisateurs, événements) | P2 | ✅ (mock) |
| Design : thème par rôle, cartes, navigation | P2 | ⬜ première version, à affiner |