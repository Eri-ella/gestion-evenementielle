// Habillage commun à la connexion et à l'inscription : fond coloré et carte blanche.
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/widgets/leaf_pattern.dart';
import 'package:flutter/material.dart';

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
      body: ColoredBox(
        color: AppTheme.background,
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
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: SizedBox(
                            height: 180,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                const LeafPattern(eventId: 0),
                                Positioned(
                                  left: 16,
                                  top: 16,
                                  child: CircleAvatar(
                                    radius: 30,
                                    backgroundColor: AppTheme.surface,
                                    foregroundColor: AppTheme.primary,
                                    child: Icon(icon, size: 30),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.shadow,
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: AppTheme.text,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  subtitle,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.muted,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                child,
                              ],
                            ),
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
                  child: BackButton(color: AppTheme.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
