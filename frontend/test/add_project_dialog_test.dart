import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/add_project_dialog.dart';

void main() {
  group('AddProjectDialog Widget Tests', () {
    testWidgets('zeigt Validierungsfehler, wenn Felder leer sind', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: AddProjectDialog(token: 'dummy'),
        ),
      ));

      await tester.tap(find.text('Erstellen'));
      await tester.pumpAndSettle();

      expect(find.text('Pflichtfeld'), findsOneWidget);
      expect(find.text('Bitte alle Pflichtfelder ausfüllen'), findsOneWidget);
    });
  });
} 