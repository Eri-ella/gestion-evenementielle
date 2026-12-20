# Gestion Événementielle

Backend : Laravel (`backend/`). Mobile : Flutter (`mobile/`). Contrat : `docs/API_CONTRAT.md`.

## Installation backend
1. `cd backend` puis `composer install`
2. Copier `.env.example` en `.env`, puis `php artisan key:generate`
3. Créer la base : `CREATE DATABASE evenementiel CHARACTER SET utf8mb4;`
4. `php artisan migrate:fresh --seed`
5. `php artisan serve --host=0.0.0.0`

## Installation mobile
1. Windows : activer le mode développeur (`start ms-settings:developers`)
2. `cd mobile` puis `flutter pub get`
3. `flutter run`
4. URL de l'API : `mobile/lib/config.dart` (émulateur : `http://10.0.2.2:8000/api`, vrai téléphone : `http://IP_DU_PC:8000/api`)

## Comptes de test
admin@test.com, organizer@test.com, participant@test.com, mot de passe : `password`

## Pour tout autre Infos 
veuillez checker dans  Docs\STATUS.md