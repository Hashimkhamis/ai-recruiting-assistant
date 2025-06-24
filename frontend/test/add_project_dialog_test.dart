import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/add_project_dialog.dart';

void main() {
  group('AddProjectDialog Widget Tests', () {
    testWidgets('zeigt Validierungsfehler, wenn Felder leer sind', (WidgetTester tester) async {
      // Set a larger screen size to avoid UI overflow
      tester.binding.window.physicalSizeTestValue = const Size(800, 1200);
      tester.binding.window.devicePixelRatioTestValue = 1.0;
      addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
      addTearDown(tester.binding.window.clearDevicePixelRatioTestValue);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: AddProjectDialog(token: 'dummy'),
        ),
      ));

      // Look for the correct button text
      final createButton = find.text('Create');
      expect(createButton, findsOneWidget);
      
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      // Should show validation error for the required title field
      expect(find.text('Project title is required'), findsOneWidget);
    });
  });
} 