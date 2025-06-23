import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/views/habit_detail_view.dart';

void main() {
  group('HabitDetailView Widget Tests', () {
    testWidgets('zeigt Ladeanzeige', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: HabitDetailView(habitId: 1, token: 'dummy'),
      ));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    // Hinweis: Fehlertext kann nur getestet werden, wenn die View so gebaut ist, dass sie ohne Daten einen Fehler anzeigt.
    // Da keine echten Daten geladen werden, bleibt der Ladezustand bestehen.
  });
} 