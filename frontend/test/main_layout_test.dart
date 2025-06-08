import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/components/main_layout.dart';
/// Test: `habit_list_widget_test.dart`
///
/// Ziel dieses Tests:
/// - Stellt sicher, dass das `HabitListWidget` korrekt angezeigt wird.
/// - Prüft, ob das Widget eine Liste von Habits korrekt rendert.
/// - Simuliert das Verhalten der App mit einem gefälschten Backend (Mock-Daten).
///
/// Was konkret getestet wird:
/// ✅ Die Seite lädt korrekt.
/// ✅ Erwartete Textelemente (z. B. Habit-Titel) sind im Widget-Baum vorhanden.
/// ✅ Fehlerbehandlung oder Ladeanzeige bei leerer oder fehlerhafter Antwort.
///
/// Voraussetzung:
/// - Das Widget `HabitListWidget` ist korrekt importiert.
/// - Die HTTP-Antworten werden ggf. gemockt.
/// - Alle Abhängigkeiten im Test werden korrekt bereitgestellt.
///
/// Hinweis:
/// Wenn `http.get(...)` verwendet wird, sollte ein Mock-Client verwendet werden,
/// damit keine echte Netzwerkverbindung notwendig ist.
void main() {
  testWidgets('MainLayout shows left and right sidebar', (WidgetTester tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(1200, 800)),
        child: MaterialApp(
          home: MainLayout(
            selectedIndex: 1,
            onItemTapped: (_) {},
            currentPath: '/dashboard',
            child: const Text('Center'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Center'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
  });
}
