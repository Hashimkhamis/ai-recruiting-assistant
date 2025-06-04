import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../../models/project.dart';
import '../../models/task.dart';
import '../../services/task_service.dart';
import '../core/components/status_chip.dart';
import '../../widgets/add_task_dialog.dart';

class ProjectDetailView extends StatefulWidget {
  final Project project;

  const ProjectDetailView({super.key, required this.project});

  @override
  State<ProjectDetailView> createState() => _ProjectDetailViewState();
}

class _ProjectDetailViewState extends State<ProjectDetailView> {
  final TaskService _taskService = TaskService();
  late Future<List<Task>> _tasks;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    _tasks = _taskService
        .fetchTasks()
        .then((all) => all.where((t) => t.project.id == widget.project.id).toList());
  }

  Future<void> _openAddTaskDialog() async {
    final created = await showDialog<Task>(
      context: context,
      builder: (_) => AddTaskDialog(project: widget.project),
    );

    if (created != null) {
      await _loadTasks();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    return Scaffold(
      backgroundColor: UIConstants.backgroundDefault,
      appBar: AppBar(
        title: Text(project.title),
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black, // optional für bessere Lesbarkeit
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Row(
              children: [
                const CircleAvatar(radius: 30, backgroundImage: AssetImage('assets/avatar.png')),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Projekt Lead', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Jenny'),
                  ],
                ),
                const Spacer(),
                Column(
                  children: [
                    const Text('Zeitraum', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('${project.startDate.toLocal().toString().split(' ')[0]} - ${project.endDate.toLocal().toString().split(' ')[0]}'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Beschreibung:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(project.description),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tasks', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Task hinzufügen',
                  onPressed: _openAddTaskDialog,
                )
              ],
            ),
            const Divider(),
            FutureBuilder<List<Task>>(
              future: _tasks,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text('Fehler: ${snapshot.error}');
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('Keine Tasks vorhanden.');
                } else {
                  return Column(
                    children: snapshot.data!
                        .map(
                          (task) => ListTile(
                        title: Text(task.title),
                        subtitle: Text('Fällig: ${task.dueDate.toLocal().toString().split(' ')[0]}'),
                        trailing: StatusChip(status: task.status),
                      ),
                    )
                        .toList(),
                  );
                }
              },
            )
          ],
        ),
      ),
    );
  }
}