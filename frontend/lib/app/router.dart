import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:frontend/core/components/main_layout.dart';
import 'package:frontend/models/project.dart';
import 'package:frontend/services/project_service.dart';

// Views
import 'package:frontend/views/dashboard_view.dart';
import 'package:frontend/views/habit_view.dart';
import 'package:frontend/views/task_view.dart';
import 'package:frontend/views/project_view.dart';
import 'package:frontend/views/project_detail_view.dart';
import 'package:frontend/views/report_view.dart';
import 'package:frontend/views/settings_view.dart';
import 'package:frontend/views/calendar_view.dart';

import 'package:frontend/widgets/login.dart';
import 'package:frontend/widgets/SignUp.dart';

class AppRouter {
  // ValueNotifier erlaubt dynamisches Reagieren auf Token-Änderungen
  final ValueNotifier<String?> tokenNotifier;

  AppRouter({String? token}) : tokenNotifier = ValueNotifier<String?>(token);

  String? get token => tokenNotifier.value;

  late final GoRouter router = GoRouter(
    // Startroute je nach Loginstatus
    initialLocation: token == null ? '/login' : '/dashboard',

    // Hier registrieren wir den Notifier, damit GoRouter bei Token-Änderung neu prüft
    refreshListenable: tokenNotifier,

    // Redirects zentral verwalten, damit kein unautorisierter Zugriff möglich ist
    redirect: (context, state) {
      final loggedIn = tokenNotifier.value != null;
      final path = state.subloc;

      // Alle Seiten, die ohne Login erreichbar sein sollen
      const publicPaths = ['/login', '/signup'];

      // Eingeloggt und auf Login/Signup-Seite → Dashboard weiterleiten
      if (loggedIn && loggingIn) return '/dashboard';

      // Ansonsten kein Redirect nötig
      return null;
    },

    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => MainLayout(
          selectedIndex: 0,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: DashboardView(token: token!),
        ),
      ),
      GoRoute(
        path: '/projects',
        builder: (context, state) => MainLayout(
          selectedIndex: 1,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: ProjectView(token: token!),
        ),
      ),
      GoRoute(
        path: '/projects/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const Scaffold(
              body: Center(child: Text('Ungültige Projekt-ID')),
            );
          }

          return FutureBuilder<Project>(
            future: ProjectService(token!).getProjectById(id),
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
                onItemTapped: (index) => _onItemTapped(context, index),
                child: ProjectDetailView(
                  project: snapshot.data!,
                  token: token!,
                ),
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
          onItemTapped: (index) => _onItemTapped(context, index),
          child: TaskView(token: token!),
        ),
      ),
      GoRoute(
        path: '/habits',
        builder: (context, state) => MainLayout(
          selectedIndex: 3,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: HabitView(token: token!),
        ),
      ),
      GoRoute(
        path: '/calendar',
        builder: (context, state) => MainLayout(
          selectedIndex: 4,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: CalendarScreen(token: token!),
        ),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => MainLayout(
          selectedIndex: 5,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: ReportView(token: token!),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => MainLayout(
          selectedIndex: 6,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: SettingsView(token: token!),
        ),
      ),
    ],
  );

  // Callback für BottomNavigationBar oder ähnliche Navigationselemente
  void _onItemTapped(BuildContext context, int index) {
    final routes = [
      '/dashboard',
      '/projects',
      '/tasks',
      '/habits',
      '/calendar',
      '/reports',
      '/settings',
    ];
    context.go(routes[index]);
  }

  // Methode, um den Token dynamisch zu aktualisieren und Router zu refreshen
  void updateToken(String? newToken) {
    tokenNotifier.value = newToken;
  }
}
