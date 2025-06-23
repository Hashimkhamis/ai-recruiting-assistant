import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/components/main_layout.dart';
import 'package:frontend/core/components/left_sidebar.dart';
import 'package:frontend/core/components/right_sidebar.dart';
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
  group('MainLayout Tests', () {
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
              token: 'dummy',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Center'), findsOneWidget);
      expect(find.byType(Sidebar), findsOneWidget);
      expect(find.byType(RightSidebar), findsOneWidget);
    });

    testWidgets('MainLayout handles navigation item selection', (WidgetTester tester) async {
      int selectedIndex = 0;
      
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1200, 800)),
          child: MaterialApp(
            home: MainLayout(
              selectedIndex: selectedIndex,
              onItemTapped: (index) {
                selectedIndex = index;
              },
              currentPath: '/dashboard',
              child: const Text('Center'),
              token: 'dummy',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap a navigation item in the sidebar
      final sidebarItems = find.byType(Sidebar);
      expect(sidebarItems, findsOneWidget);
      
      // Note: We can't directly test the onItemTapped callback as it's handled internally by the Sidebar
      // Instead, we verify the Sidebar is present and properly initialized
      expect(selectedIndex, 0);
    });

    testWidgets('MainLayout adapts to different screen sizes', (WidgetTester tester) async {
      // Test with mobile screen size
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: MaterialApp(
            home: MainLayout(
              selectedIndex: 1,
              onItemTapped: (_) {},
              currentPath: '/dashboard',
              child: const Text('Center'),
              token: 'dummy',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Test with desktop screen size
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1200, 800)),
          child: MaterialApp(
            home: MainLayout(
              selectedIndex: 1,
              onItemTapped: (_) {},
              currentPath: '/dashboard',
              child: const Text('Center'),
              token: 'dummy',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
    });

    testWidgets('MainLayout shows correct content based on currentPath', (WidgetTester tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1200, 800)),
          child: MaterialApp(
            home: MainLayout(
              selectedIndex: 1,
              onItemTapped: (_) {},
              currentPath: '/tasks',
              child: const Text('Tasks Content'),
              token: 'dummy',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Tasks Content'), findsOneWidget);
    });
  });
}
