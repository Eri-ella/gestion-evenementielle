# Instructions pour GitHub Copilot

## Règle principale

Réponds en français simple. Explique d'abord quoi faire, puis donne les commandes exactes.

## Projet

- Backend : Laravel dans `backend/`.
- Application mobile : Flutter dans `mobile/`.
- Contrat commun : `docs/API_CONTRAT.md`.
- Priorités et avancement : `docs/STATUS.md`.
- Guide de travail : `CONTRIBUTING.md`.

## Règles obligatoires

- Utilise `docs/API_CONTRAT.md` comme source de vérité pour les routes, champs JSON, rôles et erreurs.
- Ne modifie pas directement `main`; travaille sur une branche `feat/*` ou `fix/*`.
- Ne modifie pas les fichiers de configuration ou secrets `.env`.
- Ne propose aucun changement de nom de champ ou de route sans mettre à jour d'abord le contrat.
- Ne supprime jamais une migration ou un fichier utilisateur pour résoudre un conflit.
- Avant une modification Laravel, vérifie les conventions existantes dans les contrôleurs proches.
- Avant une modification Flutter, vérifie `mobile/lib/services/api_service.dart` : l'API doit passer par ce service, pas par des appels dispersés.
- En cas d'incertitude sur une responsabilité, indique la personne et les fichiers concernés au lieu de modifier plusieurs parties à la fois.

## Validation attendue

- Backend : lance au minimum `php artisan test` depuis `backend/`.
- Mobile : lance au minimum `flutter analyze` depuis `mobile/`.
- Pour une correction de contrat ou d'intégration, vérifie aussi un parcours complet entre Laravel et Flutter.
