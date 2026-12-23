// Habillage commun à la connexion et à l'inscription : fond coloré et carte blanche.
import 'package:evenement_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

const authGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppTheme.primary, AppTheme.adminColor, AppTheme.accent],
);

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: authGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    // Sur Chrome, le formulaire reste étroit et centré.
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: AppTheme.mango,
                          child: Icon(icon, size: 36, color: AppTheme.primary),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 30,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          // Champs teintés pour rester visibles sur la carte blanche.
                          child: Theme(
                            data: theme.copyWith(
                              inputDecorationTheme: theme.inputDecorationTheme
                                  .copyWith(fillColor: AppTheme.background),
                            ),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (Navigator.canPop(context))
                const Positioned(
                  top: 4,
                  left: 4,
                  child: BackButton(color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
