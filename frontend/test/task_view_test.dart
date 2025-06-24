import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/views/task_view.dart';

void main() {
  group('TaskView Widget Tests', () {
    testWidgets('zeigt Ladeanzeige', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: TaskView(token: 'dummy'),
      ));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('zeigt leere Liste, wenn keine Aufgaben vorhanden', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: TaskView(token: 'dummy'),
      ));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Keine Aufgaben vorhanden'), findsOneWidget);
    });
  });
} 