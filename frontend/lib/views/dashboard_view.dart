import 'package:flutter/material.dart';
import '../../models/project.dart';
import '../../models/task.dart';
import '../../services/project_service.dart';
import '../../services/task_service.dart';
import '../widgets/kpi_card.dart';
import '../core/components/app_text.dart';
import '../core/components/ui_constants.dart';
import '../../widgets/priority_task_list.dart';
import '../../widgets/upcoming_task_list.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class DashboardView extends StatefulWidget {
  final String token;
  const DashboardView({super.key, required this.token});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  Future<List<Project>>? _projects;
  Future<List<Task>>? _tasks;

  @override
  void initState() {
    super.initState();

    initializeDateFormatting('de_DE', null).then((_) {
      setState(() {
        _projects = ProjectService(widget.token).fetchProjects();
        _tasks = TaskService(widget.token).fetchTasks();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_projects == null || _tasks == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: UIConstants.backgroundDefault,
      appBar: AppBar(
        title: const Text('Dashboard', style: AppText.heading),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(UIConstants.defaultPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Linke Seite: Dashboard Inhalt
            Expanded(
              flex: 3,
              child: FutureBuilder<List<Project>>(
                future: _projects,
                builder: (context, projectSnapshot) {
                  return FutureBuilder<List<Task>>(
                    future: _tasks,
                    builder: (context, taskSnapshot) {
                      if (projectSnapshot.connectionState == ConnectionState.waiting ||
                          taskSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (projectSnapshot.hasError || taskSnapshot.hasError) {
                        return Text('Fehler: ${projectSnapshot.error ?? taskSnapshot.error}');
                      } else {
                        final projects = projectSnapshot.data ?? [];
                        final tasks = taskSnapshot.data ?? [];

                        final highPriorityTasks =
                        tasks.where((t) => t.priority?.toLegacyString() == 'HIGH').toList();
                        final completedTasks =
                            tasks.where((t) => t.isCompleted).length;
                        final completionRate = tasks.isNotEmpty
                            ? (completedTasks / tasks.length * 100).toStringAsFixed(0)
                            : '0';

                        final now = DateTime.now();

                        final upcomingTasks = tasks
                            .where((t) =>
                        t.dueDate != null &&
                        t.dueDate!.isAfter(now) &&
                            t.dueDate!.isBefore(now.add(const Duration(days: 7))))
                            .toList();

                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  KpiCard(
                                    title: 'Offene Tasks',
                                    value: '${tasks.length - completedTasks}',
                                    icon: Icons.task_alt,
                                    color: Colors.orange,
                                  ),
                                  KpiCard(
                                    title: 'Projektabschlussrate',
                                    value: '$completionRate%',
                                    icon: Icons.bar_chart,
                                    color: Colors.green,
                                  ),
                                  KpiCard(
                                    title: 'Projektanzahl',
                                    value: '${projects.length}',
                                    icon: Icons.folder_open,
                                    color: Colors.blue,
                                  ),
                                ],
                              ),
                              const SizedBox(height: UIConstants.spacing * 2),
                              const Text(
                                'Wichtige Aufgaben',
                                style: AppText.title,
                              ),
                              const SizedBox(height: UIConstants.spacing),
                              PriorityTaskList(tasks: highPriorityTasks),
                              const SizedBox(height: UIConstants.spacing * 2),
                              const Text(
                                'Bevorstehende Deadlines',
                                style: AppText.title,
                              ),
                              const SizedBox(height: UIConstants.spacing),
                              UpcomingTaskList(tasks: upcomingTasks),
                            ],
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
