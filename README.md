# ChillZie — Gestion événementielle

ChillZie est une application mobile de gestion événementielle développée dans le cadre du cours de Développement Mobile à l'Informatique de Gestion 3, AIP.

Le projet réunit une application Flutter, une API Laravel et une documentation de présentation destinée au professeur.

## Présentation du projet

ChillZie permet de découvrir des événements au Bénin, de s'abonner à un événement, de réserver des billets et de recevoir les annonces de l'organisateur.

| Profil | Fonctionnalités principales |
|---|---|
| Participant | Parcourir les événements, filtrer, s'abonner, réserver, consulter ses billets et ses notifications |
| Organisateur | Consulter son tableau de bord, créer et gérer ses événements, gérer les types de billets et publier des annonces |
| Administrateur | Consulter les statistiques, vérifier les organisateurs et modérer les événements |

Le paiement Mobile Money ou carte bancaire est simulé : aucune transaction réelle n'est effectuée.

## Contenu du dépôt

```text
gestion-evenementielle/
├── backend/                  API Laravel
├── mobile/                   Application Flutter
├── docs/
│   ├── API_CONTRAT.md        Contrat d'interface de l'API
│   ├── ChillZie_Groupe11.pdf  Présentation du projet, membres et routes
│   └── STATUS.md             État détaillé du projet
└── README.md                 Présentation générale
```

## Architecture

```text
Application Flutter (mobile/)
        ↓ requêtes HTTP JSON
API Laravel (backend/)
        ↓
Base SQLite par défaut
```

Toutes les routes API commencent par `/api`. Laravel Sanctum fournit un jeton après connexion ; ce jeton est envoyé dans l'en-tête `Authorization: Bearer <jeton>`. Les rôles déterminent les routes accessibles.

## Lancer le backend

```powershell
cd backend
composer install
Copy-Item .env.example .env
php artisan key:generate
php artisan migrate:fresh --seed
php artisan storage:link
php artisan serve --host=0.0.0.0
```

L'API est alors disponible sur `http://127.0.0.1:8000/api`.

## Lancer le mobile

```powershell
cd mobile
flutter pub get
flutter run
```

Pour un téléphone réel, l'URL de l'API doit pointer vers l'adresse IP de l'ordinateur :

```powershell
flutter run --dart-define=USE_MOCK=false --dart-define=API_URL=http://IP_DU_PC:8000/api
```

Pour l'émulateur Android, la valeur habituelle est `http://10.0.2.2:8000/api`.

## Comptes de démonstration

Mot de passe commun : `password`

- Administrateur : `admin@test.com`
- Organisateur : `organizer@test.com`
- Participant : `participant@test.com`

## Documentation

- [Contrat de l'API](docs/API_CONTRAT.md)
- [Présentation PDF ChillZie_Groupe11](docs/ChillZie_Groupe11.pdf)
- [État du projet](docs/STATUS.md)
- [Guide de collaboration](CONTRIBUTING.md)

## Groupe 11

- MIASSI Aryx
- AKOUEDENOUDJE Manuela
- EGBO Bienderan
- SEHOMI Arinesse
- TINKOU Judicaël
- KOUKOUROUN Charles-Junior

Copilot a été utilisé uniquement pour structurer le travail.