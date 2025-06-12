import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../models/task.dart';
import '../models/project.dart';
import '../services/task_service.dart';

class AddTaskDialog extends StatefulWidget {
  final Project project;
  final String token; // Token hinzufügen

  const AddTaskDialog({super.key, required this.project, required this.token});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _dueDate;
  String _priority = 'LOW';
  String _status = 'TODO';
  late final TaskService _taskService;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService(widget.token); // Token hier weitergeben
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: UIConstants.backgroundDefault,
      title: const Text('Neuen Task anlegen'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Titel'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Titel erforderlich' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Beschreibung'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Beschreibung erforderlich' : null,
              ),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priorität'),
                items: const [
                  DropdownMenuItem(value: 'LOW', child: Text('Niedrig')),
                  DropdownMenuItem(value: 'MEDIUM', child: Text('Mittel')),
                  DropdownMenuItem(value: 'HIGH', child: Text('Hoch')),
                ],
                onChanged: (val) => setState(() => _priority = val!),
              ),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                  DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Bearbeitung')),
                  DropdownMenuItem(value: 'REVIEW', child: Text('Review')),
                  DropdownMenuItem(value: 'CLOSED', child: Text('Abgeschlossen')),
                ],
                onChanged: (val) => setState(() => _status = val!),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Fälligkeitsdatum:'),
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
                          : 'Datum wählen',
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
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () async {
            FocusScope.of(context).unfocus(); // Tastatur ausblenden
            if (_formKey.currentState!.validate()) {
              if (_dueDate == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bitte Fälligkeitsdatum auswählen.')),
                );
                return;
              }

              final task = Task(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                status: _status,
                priority: _priority,
                dueDate: _dueDate!,
                project: widget.project,
              );

              try {
                await _taskService.createTask(task);
                if (context.mounted) {
                  Navigator.pop(context, task); // gibt neuen Task zurück
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Fehler beim Speichern: $e')),
                  );
                }
              }
            }
          },
          child: const Text('Erstellen'),
        ),
      ],
    );
  }
}