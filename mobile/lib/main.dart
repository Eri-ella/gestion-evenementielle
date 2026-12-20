// Point d'entrée : thème et routes nommées de l'application.
import 'package:evenement_app/screens/auth/login_page.dart';
import 'package:evenement_app/screens/auth/register_page.dart';
import 'package:evenement_app/screens/events/announcements_page.dart';
import 'package:evenement_app/screens/events/event_detail_page.dart';
import 'package:evenement_app/screens/events/events_list_page.dart';
import 'package:evenement_app/screens/notifications/notifications_page.dart';
import 'package:evenement_app/screens/organizer/create_event_page.dart';
import 'package:evenement_app/screens/organizer/organizer_page.dart';
import 'package:evenement_app/screens/profile/profile_page.dart';
import 'package:evenement_app/screens/tickets/my_tickets_page.dart';
import 'package:evenement_app/screens/tickets/reserve_page.dart';
import 'package:evenement_app/screens/tickets/tickets_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion événementielle',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      // Toutes les routes nommées de l'application.
      routes: {
        '/': (context) => const LoginPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/events': (context) => const EventsListPage(),
        '/event-detail': (context) => const EventDetailPage(),
        '/announcements': (context) => const AnnouncementsPage(),
        '/notifications': (context) => const NotificationsPage(),
        '/tickets': (context) => const TicketsPage(),
        '/reserve': (context) => const ReservePage(),
        '/my-tickets': (context) => const MyTicketsPage(),
        '/organizer': (context) => const OrganizerPage(),
        '/create-event': (context) => const CreateEventPage(),
        '/profile': (context) => const ProfilePage(),
      },
    );
  }
}
