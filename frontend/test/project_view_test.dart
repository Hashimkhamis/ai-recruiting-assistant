import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/views/project_view.dart';
import 'package:frontend/services/project_service.dart';
import 'package:frontend/models/project.dart';

class FakeProjectService extends ProjectService {
  FakeProjectService() : super('dummy');
  @override
  Future<List<Project>> fetchProjects() async => [];
}

void main() {
  group('ProjectView Widget Tests', () {
    testWidgets('zeigt Ladeanzeige', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ProjectView(token: 'dummy'),
      ));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('zeigt leere Liste, wenn keine Projekte vorhanden', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: ProjectView(token: 'dummy', projectService: FakeProjectService()),
      ));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Keine Projekte vorhanden'), findsOneWidget);
    });
  });
} 