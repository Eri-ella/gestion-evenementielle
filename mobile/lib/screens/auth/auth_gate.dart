// Écran de démarrage : si un token valide existe, on ouvre les événements, sinon la connexion.
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final api = ApiService();
    var route = '/login';

    try {
      final token = await api.getToken();
      if (token != null && token.isNotEmpty) {
        await api.me(); // Une 401 efface le token et renvoie vers la connexion.
        route = ApiService.homeRouteFor(ApiService.cachedRole);
      }
    } catch (_) {
      route = '/login';
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(color: AppTheme.primary),
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.onPrimary),
        ),
      ),
    );
  }
}
