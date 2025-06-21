import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:frontend/HabitListWidget.dart';
import 'package:mockito/mockito.dart';
import 'package:frontend/models/habit.dart';
import 'package:frontend/services/habit_service.dart';

import 'mock_habit_service.mocks.dart'; // Der generierte Mock-Import

/// Testet das Verhalten von HabitListWidget:
/// - Erwartet, dass während des Ladens ein CircularProgressIndicator angezeigt wird.
/// - Prüft, ob das Widget korrekt initialisiert wird, auch ohne vorhandene Daten.
void main() {
  group('HabitListWidget Tests', () {
    late MockHabitService mockHabitService;

    setUp(() {
      mockHabitService = MockHabitService();
    });

    testWidgets('shows loading indicator initially', (WidgetTester tester) async {
      when(mockHabitService.fetchHabits())
          .thenAnswer((_) => Future.value([])); // Leere Liste für den Ladezustand

      await tester.pumpWidget(MaterialApp(
        home: Material(
          child: HabitListWidget(habitService: mockHabitService),
        ),
      ));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows habits when data is available', (WidgetTester tester) async {
      final habits = [ // Mock-Daten
        Habit(id: 1, title: 'Read a book', description: 'Read for 30 minutes', xp: 10, streak: 5),
        Habit(id: 2, title: 'Exercise', description: 'Go for a run', xp: 20, streak: 10),
      ];

      when(mockHabitService.fetchHabits())
          .thenAnswer((_) => Future.value(habits));

      await tester.pumpWidget(MaterialApp(
        home: Material(
          child: HabitListWidget(habitService: mockHabitService),
        ),
      ));

      await tester.pumpAndSettle(); // Warten, bis der FutureBuilder seine Arbeit beendet hat

      expect(find.textContaining('Read a book'), findsOneWidget);
      expect(find.textContaining('Exercise'), findsOneWidget);
      expect(find.byWidgetPredicate((widget) =>
          widget is Text &&
          widget.data != null &&
          RegExp(r'XP: 10, Streak: 5').hasMatch(widget.data!)), findsOneWidget);
      expect(find.byWidgetPredicate((widget) =>
          widget is Text &&
          widget.data != null &&
          RegExp(r'XP: 20, Streak: 10').hasMatch(widget.data!)), findsOneWidget);
    });

    testWidgets('shows "No Habits found" when data is empty', (WidgetTester tester) async {
      when(mockHabitService.fetchHabits())
          .thenAnswer((_) => Future.value([]));

      await tester.pumpWidget(MaterialApp(
        home: Material(
          child: HabitListWidget(habitService: mockHabitService),
        ),
      ));

      await tester.pumpAndSettle();

      expect(find.text('Keine Habits gefunden'), findsOneWidget);
    });

    testWidgets('shows error message when fetchHabits fails', (WidgetTester tester) async {
      when(mockHabitService.fetchHabits())
          .thenThrow(Exception('Failed to load habits'));

      await tester.pumpWidget(MaterialApp(
        home: Material(
          child: HabitListWidget(habitService: mockHabitService),
        ),
      ));

      await tester.pumpAndSettle();

      expect(find.byWidgetPredicate((widget) =>
          widget is Text &&
          widget.data != null &&
          RegExp(r'Fehler: Exception: Failed to load habits').hasMatch(widget.data!)), findsOneWidget);
    });
  });
}
