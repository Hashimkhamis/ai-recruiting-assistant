import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import 'package:intl/intl.dart';
import '../models/project.dart';
import '../services/project_service.dart';

class EditProjectDialog extends StatefulWidget {
  final String token;
  final Project project;

  const EditProjectDialog({super.key, required this.token, required this.project});

  @override
  State<EditProjectDialog> createState() => _EditProjectDialogState();
}

class _EditProjectDialogState extends State<EditProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _startDate;
  late DateTime _endDate;
  late String _status;

  late final ProjectService _service;

  final List<String> _allStages = ['Active', 'Archived', 'Completed'];

  final Map<String, String> _backendToLabel = {
    'ACTIVE': 'Active',
    'ARCHIVED': 'Archived',
    'COMPLETED': 'Completed',
    'Aktiv': 'Active', // fallback für alte Werte
    'Archiviert': 'Archived',
    'Abgeschlossen': 'Completed',
  };
  final Map<String, String> _labelToBackend = {
    'Active': 'ACTIVE',
    'Archived': 'ARCHIVED',
    'Completed': 'COMPLETED',
  };

  @override
  void initState() {
    super.initState();
    _service = ProjectService(widget.token);
    _titleController = TextEditingController(text: widget.project.title);
    _descriptionController = TextEditingController(text: widget.project.description);
    _startDate = widget.project.startDate;
    _endDate = widget.project.endDate;
    _status = _backendToLabel[widget.project.status] ?? 'Active';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate() && _startDate != null && _endDate != null) {
      final updatedProject = Project(
        id: widget.project.id,
        title: _titleController.text,
        description: _descriptionController.text,
        status: _labelToBackend[_status] ?? 'ACTIVE',
        startDate: _startDate,
        endDate: _endDate,
        color: widget.project.color,
        tasks: widget.project.tasks,
        members: widget.project.members,
      );

      try {
        final updated = await _service.updateProject(updatedProject);
        Navigator.of(context).pop(updated);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update project: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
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
      title: const Text('Edit Project'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value == null || value.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                items: _allStages.map((stage) => DropdownMenuItem(
                  value: stage,
                  child: Text(stage),
                )).toList(),
                onChanged: (val) => setState(() => _status = val ?? _status),
                decoration: const InputDecoration(labelText: 'Status'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => _pickDate(isStart: true),
                      child: Text(_startDate == null
                          ? 'Select start date'
                          : 'Start: ${dateFormat.format(_startDate)}'),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => _pickDate(isStart: false),
                      child: Text(_endDate == null
                          ? 'Select end date'
                          : 'End: ${dateFormat.format(_endDate)}'),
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
          child: const Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: const Text('Save'),
          onPressed: _submit,
        ),
      ],
    );
  }
} 