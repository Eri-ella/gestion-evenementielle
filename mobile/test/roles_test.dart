// Tests des espaces par rôle (mode mock) : participant, organisateur, administrateur.
import 'package:evenement_app/config.dart';
import 'package:evenement_app/main.dart';
import 'package:evenement_app/screens/admin/admin_events_page.dart';
import 'package:evenement_app/screens/admin/admin_users_page.dart';
import 'package:evenement_app/screens/organizer/organizer_home_page.dart';
import 'package:evenement_app/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _login(WidgetTester tester, String email) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();

  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), 'password');
  await tester.tap(find.text('Se connecter'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    setUseMock(true);
    ApiService.resetMockState();
  });

  testWidgets('Un participant arrive sur la liste des événements', (
    WidgetTester tester,
  ) async {
    await _login(tester, 'participant@test.com');

    expect(find.text('Concert Live'), findsOneWidget);
    expect(find.text('Mes billets'), findsOneWidget);
  });

  testWidgets('Un organisateur arrive sur son tableau de bord', (
    WidgetTester tester,
  ) async {
    await _login(tester, 'organizer@test.com');

    expect(find.text('Billets vendus'), findsOneWidget);
    expect(find.text('Créer un événement'), findsOneWidget);
    expect(find.text('Mes billets'), findsNothing);
  });

  testWidgets('Un administrateur arrive sur l\'administration', (
    WidgetTester tester,
  ) async {
    await _login(tester, 'admin@test.com');

    expect(find.text('Utilisateurs'), findsOneWidget);
    expect(find.text('Mes billets'), findsNothing);
    // Un organisateur est en attente dans les données de démonstration.
    expect(find.textContaining('en attente de validation'), findsOneWidget);
  });

  testWidgets('Tableau de bord organisateur : chiffres et événements', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OrganizerHomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Abonnés'), findsOneWidget);

    // La page contient plusieurs zones défilantes : on cible la liste principale.
    await tester.scrollUntilVisible(
      find.text('Concert Live'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Concert Live'), findsOneWidget);
  });

  testWidgets('Admin : valider un organisateur en attente', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AdminUsersPage()));
    await tester.pumpAndSettle();

    expect(find.byType(Switch), findsNWidgets(3));
    expect(find.textContaining('En attente de validation'), findsOneWidget);

    await tester.tap(find.byType(Switch).at(2));
    await tester.pumpAndSettle();

    expect(find.textContaining('En attente de validation'), findsNothing);
  });

  testWidgets('Admin : supprimer un événement', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AdminEventsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Concert Live'), findsNothing);
  });
}
