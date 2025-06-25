import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/add_task_dialog.dart';
import 'package:frontend/models/project.dart';

void main() {
  group('AddTaskDialog Widget Tests', () {
    late Project dummyProject;

    setUp(() {
      dummyProject = Project(id: 1, title: 'Test', description: '', status: 'Aktiv', startDate: DateTime.now(), endDate: DateTime.now());
    });

    testWidgets('zeigt Validierungsfehler, wenn Felder leer sind', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: AddTaskDialog(project: dummyProject, token: 'dummy'),
      ));

      // Button klicken ohne Eingabe
      await tester.tap(find.text('Erstellen'));
      await tester.pump();

      // Erwartet Fehlermeldungen
      expect(find.text('Titel erforderlich'), findsOneWidget);
      expect(find.text('Beschreibung erforderlich'), findsOneWidget);
    });
  });
} 