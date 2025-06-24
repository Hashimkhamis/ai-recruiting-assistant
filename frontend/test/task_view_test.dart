import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/views/task_view.dart';

void main() {
  group('TaskView Widget Tests', () {
    testWidgets('zeigt TaskView korrekt', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: TaskView(),
      ));
      
      // Should show the task view widget
      expect(find.byType(TaskView), findsOneWidget);
    });

    testWidgets('zeigt leere Liste, wenn keine Aufgaben vorhanden', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: TaskView(),
      ));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Should show empty state text
      expect(find.text('No Tasks Yet'), findsOneWidget);
    });
  });
} 