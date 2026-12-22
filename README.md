# Gestion Événementielle

Backend : Laravel (`backend/`). Mobile : Flutter (`mobile/`). Contrat : `docs/API_CONTRAT.md`.

## Travail à plusieurs

- **Commencer ici** : lire [`CONTRIBUTING.md`](CONTRIBUTING.md).
- **Voir les tâches restantes** : [`docs/STATUS.md`](docs/STATUS.md).
- **Respecter les noms d'API** : [`docs/API_CONTRAT.md`](docs/API_CONTRAT.md).
- **Poser une question ou signaler un problème** : ouvrir une Issue avec le bon modèle dans l'onglet **Issues**.

## Installation backend
1. `cd backend` puis `composer install`
2. Copier `.env.example` en `.env`, puis `php artisan key:generate`
3. Base de données : SQLite par défaut (rien à créer, le fichier est généré). Pour MySQL : `CREATE DATABASE evenementiel CHARACTER SET utf8mb4;` puis régler `DB_CONNECTION=mysql` et `DB_DATABASE` dans `.env`
4. `php artisan migrate:fresh --seed`
5. `php artisan serve --host=0.0.0.0`

## Installation mobile
1. Windows : activer le mode développeur (`start ms-settings:developers`)
2. `cd mobile` puis `flutter pub get`
3. `flutter run`
4. URL de l'API : `mobile/lib/config.dart` (émulateur : `http://10.0.2.2:8000/api`, vrai téléphone : `http://IP_DU_PC:8000/api`). On peut aussi la changer sans modifier le code : `flutter run --dart-define=USE_MOCK=false --dart-define=API_URL=http://IP_DU_PC:8000/api`

## Comptes de test
admin@test.com, organizer@test.com, participant@test.com, mot de passe : `password`

## Pour tout autre Infos 
veuillez checker dans  Docs\STATUS.md