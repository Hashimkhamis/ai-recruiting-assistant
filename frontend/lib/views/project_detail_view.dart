import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../../models/project.dart';
import '../../models/task.dart';
import '../../services/task_service.dart';
import '../../widgets/add_task_dialog.dart';
import '../../widgets/inline_task_editor.dart';
import '../../widgets/task_row_display.dart';

class ProjectDetailView extends StatefulWidget {
  final Project project;
  final String token;

  const ProjectDetailView({Key? key, required this.project, required this.token}) : super(key: key);

  @override
  _ProjectDetailViewState createState() => _ProjectDetailViewState();
}

class _ProjectDetailViewState extends State<ProjectDetailView> {
  late final TaskService _taskService;
  late Future<List<Task>> _tasks;
  int? _editingTaskId;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService(widget.token);
    _loadTasks();
  }

  void _loadTasks() {
    setState(() {
      _tasks = _taskService.fetchTasks().then(
            (all) => all.where((t) => t.project.id == widget.project.id).toList(),
      );
    });
  }

  Future<void> _openAddTaskDialog() async {
    final created = await showDialog<Task>(
      context: context,
      builder: (_) => AddTaskDialog(project: widget.project, token: widget.token),
    );

    if (created != null) {
      _loadTasks();
    }
  }

  void _startEditing(int taskId) {
    setState(() {
      _editingTaskId = taskId;
    });
  }

  void _stopEditing() {
    setState(() {
      _editingTaskId = null;
    });
  }

  void _onTaskSaved() {
    _stopEditing();
    _loadTasks();
  }

  void _onTaskError(String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
      ),
    );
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
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tasks', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Task hinzufügen',
                  onPressed: _openAddTaskDialog,
                ),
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
                  final tasks = snapshot.data!;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final isEditing = _editingTaskId == task.id;
                      final isHovered = _hoveredIndex == index;

                      if (isEditing) {
                        return InlineTaskEditor(
                          task: task,
                          token: widget.token,
                          onSave: _onTaskSaved,
                          onCancel: _stopEditing,
                          onError: _onTaskError,
                        );
                      }

                      return MouseRegion(
                        onEnter: (_) => setState(() => _hoveredIndex = index),
                        onExit: (_) => setState(() => _hoveredIndex = null),
                        child: TaskRowDisplay(
                          task: task,
                          isHovered: isHovered,
                          onTap: () => _startEditing(task.id!),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
