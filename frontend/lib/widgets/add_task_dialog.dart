import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../models/task.dart';
import '../models/project.dart';
import '../models/task_priority.dart';
import '../services/task_service.dart';

class AddTaskDialog extends StatefulWidget {
  final Project project;
  final String token;

  const AddTaskDialog({super.key, required this.project, required this.token});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _dueDate;
  String _priority = 'LOW'; // Fixed: Use backend-compatible values
  String _status = 'TODO'; // Fixed: Use backend-compatible values
  late final TaskService _taskService;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService(widget.token);
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'HIGH': return 'High';
      case 'MEDIUM': return 'Medium';
      case 'LOW': return 'Low';
      default: return priority;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'TODO': return 'To Do';
      case 'IN_PROGRESS': return 'In Progress';
      case 'DONE': return 'Done';
      case 'IDEA_STORAGE': return 'Idea Storage';
      case 'REVIEW': return 'Review';
      case 'CLOSED': return 'Closed';
      case 'ARCHIVED': return 'Archived';
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: UIConstants.backgroundDefault,
      title: const Text('Create New Task'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Title required' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Description required' : null,
              ),
              // Fixed: Use standardized priority dropdown with backend values
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: const [
                  DropdownMenuItem(value: 'LOW', child: Text('Low')),
                  DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                  DropdownMenuItem(value: 'HIGH', child: Text('High')),
                ],
                onChanged: (val) => setState(() => _priority = val!)),
              // Fixed: Use standardized status dropdown with backend values
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'IDEA_STORAGE', child: Text('Idea Storage')),
                  DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                  DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Progress')),
                  DropdownMenuItem(value: 'REVIEW', child: Text('Review')),
                  DropdownMenuItem(value: 'DONE', child: Text('Done')),
                  DropdownMenuItem(value: 'CLOSED', child: Text('Closed')),
                  DropdownMenuItem(value: 'ARCHIVED', child: Text('Archived')),
                ],
                onChanged: (val) => setState(() => _status = val!)),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Due Date:'),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _dueDate = picked);
                      }
                    },
                    child: Text(
                      _dueDate != null
                          ? _dueDate!.toLocal().toString().split(' ')[0]
                          : 'Choose Date',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              if (_dueDate == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select a due date')),
                );
                return;
              }

              try {
                final task = Task(
                  title: _titleController.text.trim(),
                  description: _descriptionController.text.trim(),
                  priority: TaskPriority.fromLegacyString(_priority),
                  status: _status,
                  dueDate: _dueDate!,
                  project: widget.project,
                  subtasks: [],
                  commentCount: 0,
                );

                final createdTask = await _taskService.createTask(task);
                if (mounted) {
                  Navigator.pop(context, createdTask);
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error creating task: $e')),
                  );
                }
              }
            }
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}