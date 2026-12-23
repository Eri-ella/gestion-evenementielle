// Éléments colorés communs aux pages de billets.
import 'package:evenement_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

const ticketGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppTheme.primary, AppTheme.adminColor],
);

// Une couleur différente d'un billet à l'autre.
Color ticketColor(int index) => const [
  AppTheme.primary,
  AppTheme.adminColor,
  AppTheme.organizerColor,
  AppTheme.accent,
][index % 4];

PreferredSizeWidget colorAppBar(String title) => AppBar(
  title: Text(title, style: const TextStyle(color: Colors.white)),
  foregroundColor: Colors.white,
  flexibleSpace: const DecoratedBox(
    decoration: BoxDecoration(gradient: ticketGradient),
    child: SizedBox.expand(),
  ),
);

// Carte en forme de billet : souche colorée à gauche, informations à droite.
class TicketTile extends StatelessWidget {
  const TicketTile({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.details,
    this.trailing,
    this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String details;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: color,
                child: SizedBox(
                  width: 64,
                  child: Icon(icon, color: Colors.white, size: 30),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: color,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(details),
                    ],
                  ),
                ),
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(child: trailing),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
