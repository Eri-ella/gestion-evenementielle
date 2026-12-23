// Barre de navigation : les onglets et la couleur changent selon le rôle connecté.
import 'package:evenement_app/services/api_service.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class _NavTab {
  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _NavTab(this.route, this.label, this.icon, this.selectedIcon);
}

class AppBottomNav extends StatelessWidget {
  // Onglet à surligner si la route courante n'est pas reconnue (ex. dans un test).
  final int selectedIndex;

  const AppBottomNav({super.key, required this.selectedIndex});

  static const _participantTabs = <_NavTab>[
    _NavTab('/events', 'Événements', Icons.event_outlined, Icons.event),
    _NavTab(
      '/my-tickets',
      'Mes billets',
      Icons.confirmation_number_outlined,
      Icons.confirmation_number,
    ),
    _NavTab(
      '/notifications',
      'Notifications',
      Icons.notifications_none_outlined,
      Icons.notifications,
    ),
    _NavTab('/profile', 'Profil', Icons.person_outline, Icons.person),
  ];

  static const _organizerTabs = <_NavTab>[
    _NavTab(
      '/organizer-home',
      'Tableau de bord',
      Icons.space_dashboard_outlined,
      Icons.space_dashboard,
    ),
    _NavTab(
      '/organizer',
      'Mes événements',
      Icons.event_note_outlined,
      Icons.event_note,
    ),
    _NavTab(
      '/announcements-feed',
      'Annonces',
      Icons.campaign_outlined,
      Icons.campaign,
    ),
    _NavTab('/profile', 'Profil', Icons.person_outline, Icons.person),
  ];

  static const _adminTabs = <_NavTab>[
    _NavTab(
      '/admin-home',
      'Tableau de bord',
      Icons.space_dashboard_outlined,
      Icons.space_dashboard,
    ),
    _NavTab(
      '/admin-users',
      'Organisateurs',
      Icons.groups_outlined,
      Icons.groups,
    ),
    _NavTab(
      '/admin-events',
      'Événements',
      Icons.event_available_outlined,
      Icons.event_available,
    ),
    _NavTab('/profile', 'Profil', Icons.person_outline, Icons.person),
  ];

  static List<_NavTab> _tabsFor(String role) {
    switch (role) {
      case 'organizer':
        return _organizerTabs;
      case 'admin':
        return _adminTabs;
      default:
        return _participantTabs;
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = ApiService.cachedRole;
    final tabs = _tabsFor(role);
    final color = AppTheme.roleColor(role);

    final routeName = ModalRoute.of(context)?.settings.name;
    var index = tabs.indexWhere((tab) => tab.route == routeName);
    if (index < 0) index = selectedIndex < tabs.length ? selectedIndex : 0;

    return NavigationBarTheme(
      data: NavigationBarTheme.of(context).copyWith(
        indicatorColor: color.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected ? color : const Color(0xFF667085),
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
      ),
      child: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (newIndex) {
          if (newIndex == index) return;
          Navigator.pushReplacementNamed(context, tabs[newIndex].route);
        },
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon, color: color),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
