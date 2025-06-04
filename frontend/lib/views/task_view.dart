import 'package:flutter/material.dart';
import '../../models/task.dart';
import '../../services/task_service.dart';
import '../../widgets/add_task_dialog_global.dart';
import '../core/components/status_chip.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../widgets/task_detail_dialog.dart';
import '../core/components/ui_constants.dart';

class TaskView extends StatefulWidget {
  const TaskView({super.key});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  late Future<List<Task>> _tasks;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    _tasks = TaskService().fetchTasks();
  }

  Future<void> _openAddTaskDialog() async {
    final created = await showDialog<Task>(
      context: context,
      builder: (_) => const AddTaskDialogGlobal(),
    );

    if (created != null) {
      setState(() {
        _loadTasks();
      });
    }
  }

  void _showTaskDetails(Task task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => TaskDetailDialog(task: task),
    );

    if (result == true) {
      setState(() {
        _loadTasks();
      });
    }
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
      body: FutureBuilder<List<Task>>(
        future: _tasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Fehler: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Keine Aufgaben vorhanden'));
          } else {
            final tasks = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final isHovered = _hoveredIndex == index;
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => setState(() => _hoveredIndex = index),
                  onExit: (_) => setState(() => _hoveredIndex = null),
                  child: GestureDetector(
                    onTap: () => _showTaskDetails(task),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isHovered ? Colors.grey.shade100 : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              StatusChip(status: task.status),
                              const SizedBox(width: 8),
                              const Icon(LucideIcons.chevronRight, size: 18, color: Colors.black54),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  task.project.title,
                                  style: const TextStyle(fontSize: 12, color: Colors.blue),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'Due: ${task.dueDate.toLocal().toString().split(' ')[0]}',
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}