import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '/core/components/main_layout.dart';
import '../../models/project.dart';
import '../../services/project_service.dart';

// Views
import '../../views/dashboard_view.dart';
import '../../views/habit_view.dart';
import '../../views/habit_detail_view.dart';
import '../../views/task_view.dart';
import '../../views/project_view.dart';
import '../../views/project_detail_view.dart';
import '../../views/report_view.dart';
import '../../views/settings_view.dart';
import '../../views/calendar_view.dart';
import '../../widgets/login.dart';
import '../../widgets/signup.dart';

class AppRouter {
  // ValueNotifier für den Token, damit GoRouter auf Änderungen reagieren kann
  final ValueNotifier<String?> tokenNotifier;

  // Konstruktor mit optionalem Initial-Token
  AppRouter({String? token}) : tokenNotifier = ValueNotifier<String?>(token);

  // Getter für den aktuellen Token (optional, aber nützlich)
  String? get token => tokenNotifier.value;

  // Methode zum Aktualisieren des Tokens
  void updateToken(String? newToken) {
    tokenNotifier.value = newToken;
  }

  // GoRouter-Konfiguration
  late final GoRouter router = GoRouter(
    // Startroute: Login, wenn kein Token vorhanden, sonst Dashboard
    initialLocation: token == null ? '/login' : '/dashboard',

    // Notifier registrieren, damit GoRouter bei Token-Änderung neu prüft
    refreshListenable: tokenNotifier,

    // Redirect-Logik: Verhindert unautorisierte Zugriffe und leitet korrekt weiter
    redirect: (BuildContext context, GoRouterState state) {
      final isLoggedIn = token != null;
      final isLoggingIn = state.uri.path == '/login';
      final isSigningUp = state.uri.path == '/signup';

      // Wenn nicht eingeloggt und nicht auf Login/Signup: Zurück zum Login
      if (!isLoggedIn && !isLoggingIn && !isSigningUp) {
        return '/login';
      }

      // Wenn eingeloggt aber auf Login/Signup: Zum Dashboard
      if (isLoggedIn && (isLoggingIn || isSigningUp)) {
        return '/dashboard';
      }

      // Kein Redirect notwendig
      return null;
    },

    // Alle Routen definieren
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) {
          debugPrint("Opening signup screen");
          return const CreateAccountScreen();
        },
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => MainLayout(
          token: token,
          selectedIndex: 0,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: DashboardView(token: token!),
        ),
      ),
      GoRoute(
        path: '/projects',
        builder: (context, state) => MainLayout(
          token: token,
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
                token: token,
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
          token: token,
          selectedIndex: 2,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: TaskView(token: token!),
        ),
      ),
      GoRoute(
        path: '/habits',
        builder: (context, state) => MainLayout(
          token: token,
          selectedIndex: 3,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: HabitView(token: token!),
        ),
      ),
      GoRoute(
        path: '/habits/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const Scaffold(
              body: Center(child: Text('Ungültige Habit-ID')),
            );
          }
          return MainLayout(
            token: token,
            selectedIndex: 3,
            currentPath: state.uri.toString(),
            onItemTapped: (index) => _onItemTapped(context, index),
            child: HabitDetailView(habitId: id, token: token!),
          );
        },
      ),
      GoRoute(
        path: '/calendar',
        builder: (context, state) => MainLayout(
          token: token,
          selectedIndex: 4,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: CalendarScreen(token: token!),
        ),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => MainLayout(
          token: token,
          selectedIndex: 5,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: ReportView(token: token!),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => MainLayout(
          token: token,
          selectedIndex: 6,
          currentPath: state.uri.toString(),
          onItemTapped: (index) => _onItemTapped(context, index),
          child: SettingsView(token: token!),
        ),
      ),
    ],
  );

  // Callback für Navigationselemente wie BottomNavigationBar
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
}
