import '/core/components/main_layout.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../views/dashboard_view.dart';
import '../../views/habit_view.dart';
import '../../views/task_view.dart';
import '../../views/project_view.dart';
import '../../views/report_view.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => MainLayout(
          selectedIndex: 0,
          onItemTapped: (i) {
            final routes = ['/dashboard', '/habits', '/tasks', '/projects', '/reports'];
            context.go(routes[i]);
          },
          child: DashboardView(),
        ),
      ),
      GoRoute(
        path: '/habits',
        builder: (context, state) => MainLayout(
          selectedIndex: 1,
          onItemTapped: (i) {
            final routes = ['/dashboard', '/habits', '/tasks', '/projects', '/reports'];
            context.go(routes[i]);
          },
          child: HabitView(),
        ),
      ),
      GoRoute(
        path: '/tasks',
        builder: (context, state) => MainLayout(
          selectedIndex: 2,
          onItemTapped: (i) {
            final routes = ['/dashboard', '/habits', '/tasks', '/projects', '/reports'];
            context.go(routes[i]);
          },
          child: TaskView(),
        ),
      ),
      GoRoute(
        path: '/projects',
        builder: (context, state) => MainLayout(
          selectedIndex: 3,
          onItemTapped: (i) {
            final routes = ['/dashboard', '/habits', '/tasks', '/projects', '/reports'];
            context.go(routes[i]);
          },
          child: ProjectView(),
        ),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => MainLayout(
          selectedIndex: 4,
          onItemTapped: (i) {
            final routes = ['/dashboard', '/habits', '/tasks', '/projects', '/reports'];
            context.go(routes[i]);
          },
          child: ReportView(),
        ),
      ),
    ],
  );
}