import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/Login.dart';
import 'package:frontend/widgets/signup.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    testWidgets('zeigt Login-UI', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      expect(find.text('Log In'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });
  });

  group('CreateAccountScreen Widget Tests', () {
    testWidgets('zeigt Validierungsfehler bei leerem Formular', (WidgetTester tester) async {
      tester.binding.window.physicalSizeTestValue = const Size(1200, 1200);
      tester.binding.window.devicePixelRatioTestValue = 1.0;
      addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
      addTearDown(tester.binding.window.clearDevicePixelRatioTestValue);

      await tester.pumpWidget(const MaterialApp(home: CreateAccountScreen()));
      await tester.ensureVisible(find.byKey(const Key('signup_button')));
      await tester.tap(find.byKey(const Key('signup_button')));
      await tester.pumpAndSettle();
      expect(find.text('Vorname darf nicht leer sein'), findsOneWidget);
      expect(find.text('Nachname darf nicht leer sein'), findsOneWidget);
      expect(find.text('Email darf nicht leer sein'), findsOneWidget);
      expect(find.text('Passwort muss mindestens 6 Zeichen haben'), findsOneWidget);
      expect(find.text('Bitte Passwort bestätigen'), findsOneWidget);
    });

    testWidgets('zeigt Validierungsfehler bei ungültiger Email', (WidgetTester tester) async {
      tester.binding.window.physicalSizeTestValue = const Size(1200, 1200);
      tester.binding.window.devicePixelRatioTestValue = 1.0;
      addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
      addTearDown(tester.binding.window.clearDevicePixelRatioTestValue);

      await tester.pumpWidget(const MaterialApp(home: CreateAccountScreen()));
      await tester.enterText(find.byType(TextFormField).at(0), 'Max');
      await tester.enterText(find.byType(TextFormField).at(1), 'Mustermann');
      await tester.enterText(find.byType(TextFormField).at(2), 'falscheemail');
      await tester.enterText(find.byType(TextFormField).at(3), '123456');
      await tester.enterText(find.byType(TextFormField).at(4), '123456');
      await tester.ensureVisible(find.byKey(const Key('signup_button')));
      await tester.tap(find.byKey(const Key('signup_button')));
      await tester.pumpAndSettle();
      expect(find.text('Ungültige Email'), findsOneWidget);
    });

    testWidgets('zeigt Validierungsfehler bei Passwort-Mismatch', (WidgetTester tester) async {
      tester.binding.window.physicalSizeTestValue = const Size(1200, 1200);
      tester.binding.window.devicePixelRatioTestValue = 1.0;
      addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
      addTearDown(tester.binding.window.clearDevicePixelRatioTestValue);

      await tester.pumpWidget(const MaterialApp(home: CreateAccountScreen()));
      await tester.enterText(find.byType(TextFormField).at(0), 'Max');
      await tester.enterText(find.byType(TextFormField).at(1), 'Mustermann');
      await tester.enterText(find.byType(TextFormField).at(2), 'max@example.com');
      await tester.enterText(find.byType(TextFormField).at(3), '123456');
      await tester.enterText(find.byType(TextFormField).at(4), 'abcdef');
      await tester.ensureVisible(find.byKey(const Key('signup_button')));
      await tester.tap(find.byKey(const Key('signup_button')));
      await tester.pumpAndSettle();
      expect(find.text('Passwörter stimmen nicht überein'), findsOneWidget);
    });
  });
} 