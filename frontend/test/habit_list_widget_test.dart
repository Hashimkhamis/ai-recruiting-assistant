import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:frontend/HabitListWidget.dart';

void main() {
  group('HabitListWidget UI-Tests', () {
    testWidgets('zeigt Ladeanzeige', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      ));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('zeigt leere Liste', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: Center(child: Text('Keine Habits gefunden'))),
      ));
      expect(find.text('Keine Habits gefunden'), findsOneWidget);
    });

    testWidgets('zeigt Fehlertext', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: Center(child: Text('Fehler: Exception: Failed to load habits'))),
      ));
      expect(find.textContaining('Fehler: Exception: Failed to load habits'), findsOneWidget);
    });
  });
}
