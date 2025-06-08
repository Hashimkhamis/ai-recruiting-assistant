import '/core/components/main_layout.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../views/dashboard_view.dart';
import '../../views/habit_view.dart';
import '../../views/task_view.dart';
import '../../views/project_view.dart';
import '../../views/project_detail_view.dart';
import '../../views/report_view.dart';
import '../../views/settings_view.dart';
import '../../views/calendar_view.dart';

import '../../services/project_service.dart';
import '../../models/project.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => MainLayout(
          selectedIndex: 0,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: DashboardView(),
        ),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => MainLayout(
          selectedIndex: 0,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: DashboardView(),
        ),
      ),
      GoRoute(
        path: '/projects',
        builder: (context, state) => MainLayout(
          selectedIndex: 1,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: ProjectView(),
        ),
      ),
      GoRoute(
        path: '/projects/:id',
        builder: (context, state) {
          final idParam = state.pathParameters['id'];
          if (idParam == null || idParam.isEmpty) {
            return const Scaffold(
              body: Center(child: Text('Ungültige Projekt-ID')),
            );
          }

          final id = int.tryParse(idParam);
          if (id == null) {
            return const Scaffold(
              body: Center(child: Text('Ungültige Projekt-ID')),
            );
          }

          return FutureBuilder<Project>(
            future: ProjectService().getProjectById(id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              } else if (snapshot.hasError) {
                return Scaffold(
                  body: Center(child: Text('Fehler: ${snapshot.error}')),
                );
              } else if (!snapshot.hasData) {
                return const Scaffold(
                  body: Center(child: Text('Projekt nicht gefunden')),
                );
              }

              return MainLayout(
                selectedIndex: 1,
                currentPath: state.uri.toString(),
                onItemTapped: (i) {
                  final routes = [
                    '/dashboard',
                    '/projects',
                    '/tasks',
                    '/habits',
                    '/calendar',
                    '/reports',
                    '/settings'
                  ];
                  context.go(routes[i]);
                },
                child: ProjectDetailView(project: snapshot.data!),
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/tasks',
        builder: (context, state) => MainLayout(
          selectedIndex: 2,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: TaskView(),
        ),
      ),
      GoRoute(
        path: '/habits',
        builder: (context, state) => MainLayout(
          selectedIndex: 3,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: HabitView(),
        ),
      ),
      GoRoute(
        path: '/calendar',
        builder: (context, state) => MainLayout(
          selectedIndex: 4,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: CalendarScreen(),
        ),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => MainLayout(
          selectedIndex: 5,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: ReportView(),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => MainLayout(
          selectedIndex: 6,
          currentPath: state.uri.toString(),
          onItemTapped: (i) {
            final routes = [
              '/dashboard',
              '/projects',
              '/tasks',
              '/habits',
              '/calendar',
              '/reports',
              '/settings'
            ];
            context.go(routes[i]);
          },
          child: SettingsView(),
        ),
      ),
    ],
  );
}