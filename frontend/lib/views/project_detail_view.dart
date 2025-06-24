import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../core/components/standard_plus_button.dart';
import '../../models/project.dart';
import '../../models/task.dart';
import '../../services/task_service.dart';
import '../../services/project_service.dart';
import '../../widgets/project_task_dialog.dart';
import '../../widgets/inline_task_editor.dart';
import '../../widgets/task_row_display.dart';
import 'package:go_router/go_router.dart';

class ProjectDetailView extends StatefulWidget {
  final Project project;
  final String token;

  const ProjectDetailView({super.key, required this.project, required this.token});

  @override
  _ProjectDetailViewState createState() => _ProjectDetailViewState();
}

class _ProjectDetailViewState extends State<ProjectDetailView> {
  late final TaskService _taskService;
  late ProjectService _projectService;
  late Future<List<Task>> _tasks;
  int? _editingTaskId;
  int? _hoveredIndex;
  int _currentPage = 0;
  static const int _tasksPerPage = 20;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService(widget.token);
    _projectService = ProjectService(widget.token);
    _loadTasks();
  }

  void _loadTasks() {
    setState(() {
      _tasks = _taskService.fetchTasks().then(
            (all) => all.where((t) => t.project?.id == widget.project.id).toList(),
      );
    });
  }

  Future<void> _openAddTaskDialog() async {
    final created = await showDialog<Task>(
      context: context,
      builder: (_) => ProjectTaskDialog(project: widget.project, token: widget.token),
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

  Future<void> _deleteProject() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete "${widget.project.title}"?'),
            SizedBox(height: 8),
            Text(
              'This action cannot be undone. All tasks in this project will also be deleted.',
              style: TextStyle(
                color: Colors.red.shade600,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete Project'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _projectService.deleteProject(widget.project.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Project "${widget.project.title}" deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Navigate back to projects list
          context.go('/projects');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete project: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.assignment_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'No Tasks in ${widget.project.title}',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            'Ready to start adding tasks to this project?\nBreak down your project into manageable tasks.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32),
          ElevatedButton(
            onPressed: _openAddTaskDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1976D2),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_task, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text(
                  'Add First Task',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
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
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: _deleteProject,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
                          Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tasks', style: Theme.of(context).textTheme.titleMedium),
                  StandardPlusIcon(
                    onPressed: _openAddTaskDialog,
                    tooltip: 'Task hinzufügen',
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
                  return _buildEmptyState();
                } else {
                  final allTasks = snapshot.data!;
                  final int totalPages = (allTasks.length / _tasksPerPage).ceil();
                  final List<Task> pagedTasks = allTasks.skip(_currentPage * _tasksPerPage).take(_tasksPerPage).toList();
                  return Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: pagedTasks.length,
                        itemBuilder: (context, index) {
                          final task = pagedTasks[index];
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
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left),
                              onPressed: _currentPage > 0
                                  ? () => setState(() => _currentPage--)
                                  : null,
                            ),
                            Text('Seite: ${_currentPage + 1}${totalPages > 1 ? ' von $totalPages' : ''}'),
                            IconButton(
                              icon: const Icon(Icons.chevron_right),
                              onPressed: _currentPage < totalPages - 1
                                  ? () => setState(() => _currentPage++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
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
