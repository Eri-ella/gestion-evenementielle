// Tests des écrans B : connexion, détail, annonces, notifications et profil.
import 'package:evenement_app/main.dart';
import 'package:evenement_app/screens/auth/login_page.dart';
import 'package:evenement_app/screens/events/announcements_page.dart';
import 'package:evenement_app/screens/events/event_detail_page.dart';
import 'package:evenement_app/screens/notifications/notifications_page.dart';
import 'package:evenement_app/screens/profile/profile_page.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    ApiService.resetMockState();
  });

  testWidgets('Affiche la page de connexion', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('Détail : abonnement puis désabonnement', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: EventDetailPage(eventId: 1)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsWidgets);
    expect(find.text("S'abonner"), findsOneWidget);

    await tester.tap(find.text("S'abonner"));
    await tester.pumpAndSettle();
    expect(find.text('Se désabonner'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Se désabonner'));
    await tester.pumpAndSettle();
    expect(find.text("S'abonner"), findsOneWidget);
  });

  testWidgets('Annonces d’un événement', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AnnouncementsPage(eventId: 1)),
    );
    await tester.pumpAndSettle();

    expect(find.text("Changement d'horaire"), findsOneWidget);
    expect(find.text('Le concert commence à 19h.'), findsOneWidget);
  });

  testWidgets('Notification non lue puis marquée comme lue', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotificationsPage()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Non lu'), findsOneWidget);
    expect(find.text('Marquer comme lu'), findsOneWidget);

    await tester.tap(find.text('Marquer comme lu'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Lu •'), findsOneWidget);
    expect(find.text('Marquer comme lu'), findsNothing);
  });

  testWidgets('Profil affiche /me et déconnecte', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/profile',
        routes: {
          '/profile': (_) => const ProfilePage(),
          '/login': (_) => const LoginPage(),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Awa'), findsOneWidget);
    expect(find.text('awa@test.com'), findsOneWidget);
    expect(find.text('Participant'), findsOneWidget);

    await tester.tap(find.text('Déconnexion'));
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsOneWidget);
  });
}
