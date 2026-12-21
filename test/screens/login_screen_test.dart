import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_app/screens/login_screen.dart';

void main() {
  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
  }

  testWidgets('affiche le formulaire de connexion', (tester) async {
    await pumpLogin(tester);

    expect(find.text('Bon retour !'), findsOneWidget);
    expect(find.text('+228 '), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('refuse un numéro incomplet sans appeler l\'API', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextField).at(0), '9000');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text('Veuillez saisir un numéro valide (8 chiffres) et un mot de passe'), findsOneWidget);
  });

  testWidgets('le mot de passe est masqué', (tester) async {
    await pumpLogin(tester);

    final password = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(password.obscureText, isTrue);
  });
}
