// Point d'entrée : thème et routes nommées de l'application.
import 'package:evenement_app/screens/admin/admin_events_page.dart';
import 'package:evenement_app/screens/admin/admin_home_page.dart';
import 'package:evenement_app/screens/admin/admin_users_page.dart';
import 'package:evenement_app/screens/auth/auth_gate.dart';
import 'package:evenement_app/screens/auth/login_page.dart';
import 'package:evenement_app/screens/auth/register_page.dart';
import 'package:evenement_app/screens/events/announcements_feed_page.dart';
import 'package:evenement_app/screens/events/announcements_page.dart';
import 'package:evenement_app/screens/events/event_detail_page.dart';
import 'package:evenement_app/screens/events/events_list_page.dart';
import 'package:evenement_app/screens/notifications/notifications_page.dart';
import 'package:evenement_app/screens/organizer/create_event_page.dart';
import 'package:evenement_app/screens/organizer/organizer_home_page.dart';
import 'package:evenement_app/screens/organizer/organizer_page.dart';
import 'package:evenement_app/screens/profile/profile_page.dart';
import 'package:evenement_app/screens/tickets/my_tickets_page.dart';
import 'package:evenement_app/screens/tickets/reserve_page.dart';
import 'package:evenement_app/screens/tickets/tickets_page.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

int _eventIdFrom(RouteSettings settings) {
  final arguments = settings.arguments;
  if (arguments is int) return arguments;
  if (arguments is String) return int.tryParse(arguments) ?? 1;
  return 1;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion événementielle',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      // Toutes les routes nommées de l'application.
      routes: {
        '/': (context) => const AuthGate(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/events': (context) => const EventsListPage(),
        '/announcements-feed': (context) => const AnnouncementsFeedPage(),
        '/notifications': (context) => const NotificationsPage(),
        '/tickets': (context) => const TicketsPage(),
        '/reserve': (context) => const ReservePage(),
        '/my-tickets': (context) => const MyTicketsPage(),
        '/organizer-home': (context) => const OrganizerHomePage(),
        '/organizer': (context) => const OrganizerPage(),
        '/admin-home': (context) => const AdminHomePage(),
        '/admin-users': (context) => const AdminUsersPage(),
        '/admin-events': (context) => const AdminEventsPage(),
        '/create-event': (context) => const CreateEventPage(),
        '/profile': (context) => const ProfilePage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/event-detail') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => EventDetailPage(eventId: _eventIdFrom(settings)),
          );
        }
        if (settings.name == '/announcements') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => AnnouncementsPage(eventId: _eventIdFrom(settings)),
          );
        }
        return null;
      },
    );
  }
}
