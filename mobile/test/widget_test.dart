// Test simple : l'application démarre sur la page de connexion.
import 'package:flutter_test/flutter_test.dart';

import 'package:evenement_app/main.dart';

void main() {
  testWidgets('Affiche la page de connexion', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
