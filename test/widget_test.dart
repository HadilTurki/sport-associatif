import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// Utilise le bon nom de package
import 'package:devmob_sportassociatif/main.dart';
import 'package:devmob_sportassociatif/controllers/auth_controller.dart';

void main() {
  testWidgets('L\'application démarre sans erreur', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Vérifier que l'application contient des éléments de base
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('L\'écran de chargement ou connexion est affiché', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Vérifier que soit l'écran de chargement, soit l'écran de connexion est présent
    final circularProgress = find.byType(CircularProgressIndicator);
    final scaffold = find.byType(Scaffold);
    
    expect(circularProgress, findsNothing);
    expect(scaffold, findsOneWidget);
  });

  testWidgets('Les providers sont initialisés', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Vérifier que l'application utilise Provider
    expect(find.byType(MultiProvider), findsOneWidget);
  });
}