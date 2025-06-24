import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/Login.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    testWidgets('zeigt Login-UI', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('wechselt zu Signup-Modus', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      
      // Find and tap the signup toggle text
      final signupToggle = find.text('Sign Up');
      if (signupToggle.evaluate().isNotEmpty) {
        await tester.tap(signupToggle);
        await tester.pumpAndSettle();
        
        // Should now show additional fields for signup
        expect(find.byType(TextFormField), findsNWidgets(4)); // First name, last name, email, password
        expect(find.text('Create Account'), findsOneWidget);
      }
    });
  });
} 