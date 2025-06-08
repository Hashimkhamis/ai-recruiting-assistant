
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:frontend/HabitListWidget.dart';

/// Testet das Verhalten von HabitListWidget:
/// - Erwartet, dass während des Ladens ein CircularProgressIndicator angezeigt wird.
/// - Prüft, ob das Widget korrekt initialisiert wird, auch ohne vorhandene Daten.
void main() {
  testWidgets('HabitListWidget shows loading or error state', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: HabitListWidget(),
    ));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
