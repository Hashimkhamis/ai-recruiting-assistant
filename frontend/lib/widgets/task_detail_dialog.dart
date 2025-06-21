import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../../models/task.dart';
import '../../models/subtask.dart';
import '../../services/task_service.dart';

class TaskDetailDialog extends StatefulWidget {
  final Task task;
  final String token;

  const TaskDetailDialog({
    super.key,
    required this.task,
    required this.token,
  });

  @override
  State<TaskDetailDialog> createState() => _TaskDetailDialogState();
}

class _TaskDetailDialogState extends State<TaskDetailDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _dueDate;
  late String _status;
  late List<Subtask> _subtasks;
  final TextEditingController _newSubtaskController = TextEditingController();

  late TaskService _taskService;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);
    _dueDate = widget.task.dueDate;
    _status = widget.task.status;
    _subtasks = widget.task.subtasks ?? [];

    // TaskService mit Token initialisieren
    _taskService = TaskService(widget.token);
  }

  Future<void> _saveChanges() async {
    final updatedTask = widget.task.copyWith(
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _dueDate,
      status: _status,
      subtasks: _subtasks,
    );

    try {
      await _taskService.updateTask(updatedTask);
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Speichern: $e')),
      );
    }
  }

  Future<void> _deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Aufgabe löschen"),
        content: const Text("Möchtest du diese Aufgabe wirklich löschen?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Abbrechen")),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Löschen")),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _taskService.deleteTask(widget.task.id!);
        if (context.mounted) Navigator.of(context).pop(true);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Fehler beim Löschen: $e')),
          );
        }
      }
    }
  }

  void _addSubtask() {
    if (_newSubtaskController.text.trim().isEmpty) return;

    final newSubtask = Subtask(
      title: _newSubtaskController.text.trim(),
      description: '',
      status: 'TODO',
    );

    setState(() {
      _subtasks.add(newSubtask);
      _newSubtaskController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: UIConstants.backgroundDefault,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Task Details", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Titel"),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: "Status"),
                items: const [
                  DropdownMenuItem(value: 'IDEA_STORAGE', child: Text('Ideenspeicher')),
                  DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                  DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Bearbeitung')),
                  DropdownMenuItem(value: 'REVIEW', child: Text('Review')),
                  DropdownMenuItem(value: 'CLOSED', child: Text('Abgeschlossen')),
                  DropdownMenuItem(value: 'ARCHIVED', child: Text('Archiviert')),
                ],
                onChanged: (val) => setState(() => _status = val!),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text("Fälligkeitsdatum:"),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _dueDate = picked);
                      }
                    },
                    child: Text(_dueDate.toLocal().toString().split(' ')[0]),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Beschreibung"),
              ),
              const SizedBox(height: 20),
              const Text("Subtasks", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._subtasks.map((sub) {
                return ListTile(
                  title: TextFormField(
                    initialValue: sub.title,
                    onChanged: (val) => setState(() => sub.title = val),
                    decoration: const InputDecoration(labelText: "Subtask Titel"),
                  ),
                  subtitle: DropdownButtonFormField<String>(
                    value: sub.status,
                    items: const [
                      DropdownMenuItem(value: 'IDEA_STORAGE', child: Text('Ideenspeicher')),
                      DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                      DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Bearbeitung')),
                      DropdownMenuItem(value: 'REVIEW', child: Text('Review')),
                      DropdownMenuItem(value: 'CLOSED', child: Text('Abgeschlossen')),
                      DropdownMenuItem(value: 'ARCHIVED', child: Text('Archiviert')),
                    ],
                    onChanged: (val) => setState(() => sub.status = val ?? 'TODO'),
                    decoration: const InputDecoration(labelText: "Status"),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => setState(() => _subtasks.remove(sub)),
                  ),
                );
              }),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newSubtaskController,
                      decoration: const InputDecoration(hintText: "Neuer Subtask Titel"),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addSubtask,
                  )
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _deleteTask,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text("Löschen", style: TextStyle(color: Colors.red)),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() => _status = 'CLOSED');
                          _saveChanges();
                        },
                        child: const Text("Mark as Complete"),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _saveChanges,
                        child: const Text("Save Changes"),
                      ),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
