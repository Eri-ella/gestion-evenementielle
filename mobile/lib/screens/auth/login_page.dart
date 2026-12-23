// Formulaire de connexion : appelle ApiService et garde le token.
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/widgets/auth_layout.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _api = ApiService();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final data = await _api.login(_email.text.trim(), _password.text);
      await _api.saveToken(data['token'] as String);
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        ApiService.homeRouteFor(ApiService.cachedRole),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.errors['email'] ?? e.errors['password'] ?? e.message);
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Connexion impossible.');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      icon: Icons.confirmation_number_outlined,
      title: 'Connexion',
      subtitle: 'Connectez-vous pour découvrir les événements.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email requis.';
                }
                if (!value.contains('@')) return 'Email invalide.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Mot de passe requis.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Se connecter'),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Pas de compte ? S’inscrire'),
            ),
          ],
        ),
      ),
    );
  }
}
