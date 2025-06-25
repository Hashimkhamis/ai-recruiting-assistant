import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import 'package:intl/intl.dart';
import '../models/project.dart';
import '../services/project_service.dart';

class AddProjectDialog extends StatefulWidget {
  final String token;

  const AddProjectDialog({super.key, required this.token});

  @override
  State<AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends State<AddProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;

  late final ProjectService _service;

  @override
  void initState() {
    super.initState();
    _service = ProjectService(widget.token);  // Token vom Widget-Konstruktor nutzen
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate() && _startDate != null && _endDate != null) {
      final newProject = Project(
        title: _titleController.text,
        description: _descriptionController.text,
        status: 'Aktiv',
        startDate: _startDate!,
        endDate: _endDate!,
      );

      try {
        final created = await _service.createProject(newProject);
        Navigator.of(context).pop(created);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fehler beim Erstellen des Projekts: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte alle Pflichtfelder ausfüllen')),
      );
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    return AlertDialog(
      backgroundColor: UIConstants.backgroundDefault,
      title: const Text('Neues Projekt'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Titel'),
                validator: (value) => value == null || value.isEmpty ? 'Pflichtfeld' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Beschreibung'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => _pickDate(isStart: true),
                      child: Text(_startDate == null
                          ? 'Startdatum wählen'
                          : 'Start: ${dateFormat.format(_startDate!)}'),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => _pickDate(isStart: false),
                      child: Text(_endDate == null
                          ? 'Enddatum wählen'
                          : 'Ende: ${dateFormat.format(_endDate!)}'),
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
          child: const Text('Abbrechen'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: const Text('Erstellen'),
          onPressed: _submit,
        ),
      ],
    );
  }
}
