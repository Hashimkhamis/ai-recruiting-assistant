import 'package:flutter/material.dart';
import '../../models/task.dart';
import '../../services/task_service.dart';
import '../../widgets/add_task_dialog_global.dart';
import '../../widgets/inline_task_editor.dart';
import '../../widgets/task_row_display.dart';
import '../core/components/ui_constants.dart';

class TaskView extends StatefulWidget {
  final String token;

  const TaskView({super.key, required this.token});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  late final TaskService _taskService;
  List<Task> _tasks = [];
  bool _isLoading = true;
  int? _hoveredIndex;
  int? _editingTaskId;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService(widget.token);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await _taskService.fetchTasks();
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Laden der Aufgaben: $e')),
      );
    }
  }

  Future<void> _openAddTaskDialog() async {
    final created = await showDialog<Task>(
      context: context,
      builder: (_) => AddTaskDialogGlobal(token: widget.token),
    );

    if (created != null) {
      await _loadTasks();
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
    return Scaffold(
      backgroundColor: UIConstants.backgroundDefault,
      appBar: AppBar(
        title: const Text('Tasks', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        backgroundColor: UIConstants.backgroundDefault,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Neue Aufgabe erstellen',
            onPressed: _openAddTaskDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
          ? const Center(child: Text('Keine Aufgaben vorhanden'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          final isHovered = _hoveredIndex == index;
          final isEditing = _editingTaskId == task.id;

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
      ),
    );
  }
}
