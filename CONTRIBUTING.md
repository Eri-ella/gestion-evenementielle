# Guide d'équipe

Ce guide sert à travailler sur le projet sans avoir besoin de quelqu'un en permanence.
Les règles sont volontaires mais simples : elles évitent de perdre du travail ou d'écraser celui des autres.

## 1. Avant de commencer

1. Lire `docs/STATUS.md` pour connaître les tâches faites et celles qui restent.
2. Lire `docs/API_CONTRAT.md` avant toute modification de route, champ ou réponse JSON.
3. Créer une Issue pour la tâche que tu prends.
4. Créer une branche depuis `main` :

```bash
git switch main
git pull origin main
git switch -c feat/ta-tache
```

Exemples :

- Backend : `feat/backend-abonnements`
- Mobile : `feat/mobile-reservation`
- Correction : `fix/mobile-login`

Ne travaille pas directement sur `main`.

## 2. Qui travaille sur quoi

| Besoin | Endroit à ouvrir |
|---|---|
| API Laravel : route, contrôleur, modèle ou base de données | `backend/` |
| Écran Flutter : page, modèle ou widget | `mobile/lib/` |
| Connexion entre Flutter et Laravel | `mobile/lib/services/api_service.dart` et `docs/API_CONTRAT.md` |
| État du projet ou priorité | `docs/STATUS.md` |
| Règle commune ou format JSON | `docs/API_CONTRAT.md` |

Si plusieurs personnes doivent toucher au même fichier, elles se mettent d'accord dans une Issue ou une Pull Request avant de modifier ce fichier.

## 3. À quoi correspond chaque erreur

| Problème | Première action |
|---|---|
| L'application ne démarre pas | Vérifier `.env`, puis relire la partie Installation du `README.md` |
| Une route API ne répond pas | Vérifier `backend/routes/api.php`, puis lancer `php artisan route:list` |
| Flutter ne trouve pas l'API | Vérifier `mobile/lib/config.dart` et lancer le serveur Laravel avec `--host=0.0.0.0` |
| Les données reçues ne correspondent pas | Comparer la réponse avec `docs/API_CONTRAT.md` |
| Une migration échoue | Vérifier l'état avec `php artisan migrate:status` |
| Un fichier est déjà modifié par quelqu'un | Ne pas écraser les changements : lire `git status`, faire `git pull`, puis résoudre avec Git |
| Un champ ou une route doit changer | Modifier d'abord `docs/API_CONTRAT.md`, puis demander une validation dans une Issue |

## 4. Sauvegarder ton travail

Après avoir vérifié que ton code démarre :

```bash
git add -A
git commit -m "feat: description courte"
git push origin ta-branche
```

Puis ouvre une Pull Request vers `main`.

À la fin de chaque journée :

```bash
git switch main
git pull origin main
git switch ta-branche
git merge main
git push origin ta-branche
```

Si Git affiche un conflit :

1. Ne fais pas `git reset --hard`.
2. Ouvre les fichiers signalés.
3. Garde les deux modifications si elles sont utiles.
4. Supprime les marques `<<<<<<<`, `=======` et `>>>>>>>`.
5. Reviens sur l'Issue concernée et demande une revue si tu hésites.

## 5. Avant d'envoyer une Pull Request

- [ ] J'ai mis à jour `docs/STATUS.md` si mon travail est terminé ou bloqué.
- [ ] J'ai suivi `docs/API_CONTRAT.md`.
- [ ] Je n'ai ajouté aucun `.env`, token, mot de passe ou clé.
- [ ] J'ai testé le parcours concerné.
- [ ] J'ai décrit ce qui a changé et comment tester dans la Pull Request.
- [ ] Les modifications ont été poussées sur ma branche, pas sur `main`.

## 6. Commandes utiles

Backend :

```bash
cd backend
php artisan migrate
php artisan migrate:fresh --seed
php artisan test
php artisan serve --host=0.0.0.0
```

Mobile :

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

En cas de blocage, ouvre une Issue avec :

- ce que tu essayais de faire ;
- la commande ou l'écran concerné ;
- le message exact ;
- ce que tu as déjà essayé ;
- une capture d'écran si elle aide.
