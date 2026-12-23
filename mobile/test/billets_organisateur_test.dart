// Tests des écrans billets et organisateur (mode mock).
import 'package:evenement_app/config.dart';
import 'package:evenement_app/screens/organizer/create_event_page.dart';
import 'package:evenement_app/screens/organizer/organizer_page.dart';
import 'package:evenement_app/screens/tickets/my_tickets_page.dart';
import 'package:evenement_app/screens/tickets/reserve_page.dart';
import 'package:evenement_app/screens/tickets/tickets_page.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    setUseMock(true);
    ApiService.resetMockState();
  });

  testWidgets('Choisir un billet : liste les événements avec des places', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TicketsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsOneWidget);
  });

  testWidgets('Réservation : quantité, total puis Mes billets', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/reserve', arguments: 1),
              child: const Text('ouvrir'),
            ),
          ),
          '/reserve': (_) => const ReservePage(),
          '/my-tickets': (_) => const MyTicketsPage(),
        },
      ),
    );

    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('10\u00A0000 FCFA'), findsOneWidget);

    await tester.ensureVisible(find.text('Confirmer la réservation'));
    await tester.tap(find.text('Confirmer la réservation'));
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsOneWidget);
    expect(find.textContaining('billet(s)'), findsOneWidget);
  });

  testWidgets('Mes billets : affiche les réservations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MyTicketsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsOneWidget);
    expect(find.text('Confirmée'), findsOneWidget);
  });

  testWidgets('Espace organisateur : liste et bouton de création', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OrganizerPage()));
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsOneWidget);
    expect(find.text('Créer un événement'), findsOneWidget);
  });

  testWidgets('Création : les champs vides sont refusés', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CreateEventPage()));

    await tester.ensureVisible(find.text('Enregistrer'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(find.text('Titre requis.'), findsOneWidget);
    expect(find.text('Date et heure requises.'), findsOneWidget);
  });
}
