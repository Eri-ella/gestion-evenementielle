// Formulaire d'inscription : envoie name, email, password et role.
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/widgets/auth_layout.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _api = ApiService();
  String _role = 'participant';
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final data = await _api.register({
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        'password': _password.text,
        'role': _role,
      });
      await _api.saveToken(data['token'] as String);
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        ApiService.homeRouteFor(ApiService.cachedRole),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.errors.values.isNotEmpty ? e.errors.values.first : e.message,
      );
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Inscription impossible.');
      setState(() => _loading = false);
    }
  }

  // Une tuile par rôle, à la couleur de son espace.
  Widget _roleChoice(String role, IconData icon) {
    final selected = _role == role;
    final color = AppTheme.roleColor(role);

    return Expanded(
      child: Material(
        color: selected ? color : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _role = role),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, color: selected ? AppTheme.onPrimary : color),
                const SizedBox(height: 6),
                Text(
                  AppTheme.roleLabel(role),
                  style: TextStyle(
                    color: selected ? AppTheme.onPrimary : color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      icon: Icons.celebration_outlined,
      title: 'Créer un compte',
      subtitle: 'Rejoignez la communauté événementielle.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nom',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nom requis.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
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
                if (value == null || value.length < 6) {
                  return '6 caractères minimum.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _roleChoice('participant', Icons.local_activity_outlined),
                const SizedBox(width: 12),
                _roleChoice('organizer', Icons.campaign_outlined),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.roleColor(_role),
              ),
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('S’inscrire'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Déjà un compte ? Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}
