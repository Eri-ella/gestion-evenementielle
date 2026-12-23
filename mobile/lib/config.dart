// Adresse de l'API et choix du mode simulation.
// Valeurs par défaut pour l'émulateur Android. Sans modifier le code :
// flutter run --dart-define=USE_MOCK=true --dart-define=API_URL=http://IP_DU_PC:8000/api
const String baseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://127.0.0.1:8000/api',
);

bool _useMock = const bool.fromEnvironment('USE_MOCK', defaultValue: false);

// true : l'appli utilise des données simulées, sans serveur Laravel.
bool get useMock => _useMock;

// Réservé aux tests : ils forcent le mode simulation quel que soit le réglage ci-dessus.
void setUseMock(bool value) => _useMock = value;
