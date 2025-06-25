import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class InlineTaskEditor extends StatefulWidget {
  final Task task;
  final String token;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final Function(String) onError;

  const InlineTaskEditor({
    super.key,
    required this.task,
    required this.token,
    required this.onSave,
    required this.onCancel,
    required this.onError,
  });

  @override
  State<InlineTaskEditor> createState() => _InlineTaskEditorState();
}

class _InlineTaskEditorState extends State<InlineTaskEditor> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _dueDate;
  late String _status;
  late String _priority;
  bool _isLoading = false;
  String? _errorMessage;
  late FocusNode _titleFocusNode;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);
    _dueDate = widget.task.dueDate;
    _status = widget.task.status;
    _priority = widget.task.priority;
    _titleFocusNode = FocusNode();

    // Fokus auf das erste Eingabefeld setzen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (_titleController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Titel ist erforderlich');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final updatedTask = widget.task.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _dueDate,
        status: _status,
        priority: _priority,
      );

      final taskService = TaskService(widget.token);
      await taskService.updateTask(updatedTask);

      widget.onSave();
    } catch (e) {
      setState(() {
        _errorMessage = 'Fehler beim Speichern: $e';
        _isLoading = false;
      });
      widget.onError(_errorMessage!);
    }
  }

  void _cancel() {
    widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.enter && !_isLoading) {
            _saveTask();
          } else if (event.logicalKey == LogicalKeyboardKey.escape && !_isLoading) {
            _cancel();
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50, // Hervorhebung der Editor-Zeile
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withAlpha(25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titel
            TextFormField(
              controller: _titleController,
              focusNode: _titleFocusNode,
              decoration: const InputDecoration(
                labelText: 'Titel',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
                hintText: 'Drücken Sie Enter zum Speichern, Esc zum Abbrechen',
              ),
              onFieldSubmitted: (_) => _saveTask(),
            ),
            const SizedBox(height: 8),
            if (widget.task.owner != null)
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.black54),
                  const SizedBox(width: 4),
                  Text('Owner: ${widget.task.owner!.fullName}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            if (widget.task.assignees.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.group, size: 16, color: Colors.black54),
                  const SizedBox(width: 4),
                  Text('Bearbeiter: ${widget.task.assignees.map((a) => a.fullName).join(", ")}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            const SizedBox(height: 8),

            // Beschreibung
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Beschreibung',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),

            // Status und Priorität in einer Zeile
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _status,
                    isExpanded: true, // verhindert Overflow
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'IDEA_STORAGE', child: Text('Ideenspeicher')),
                      DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                      DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Bearbeitung')),
                      DropdownMenuItem(value: 'REVIEW', child: Text('Review')),
                      DropdownMenuItem(value: 'CLOSED', child: Text('Abgeschlossen')),
                      DropdownMenuItem(value: 'ARCHIVED', child: Text('Archiviert')),
                    ],
                    onChanged: (value) => setState(() => _status = value!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _priority,
                    isExpanded: true, // verhindert Overflow
                    decoration: const InputDecoration(
                      labelText: 'Priorität',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'DRINGEND_WICHTIG',
                        child: Text('Dringend & Wichtig', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'DRINGEND_NICHT_WICHTIG',
                        child: Text('Dringend & Nicht wichtig', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'NICHT_DRINGEND_WICHTIG',
                        child: Text('Nicht dringend & Wichtig', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'NICHT_DRINGEND_NICHT_WICHTIG',
                        child: Text('Nicht dringend & Nicht wichtig', overflow: TextOverflow.ellipsis),
                      ),
                    ],
                    onChanged: (value) => setState(() => _priority = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Fälligkeitsdatum
            Row(
              children: [
                const Text('Fälligkeitsdatum: '),
                TextButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () async {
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
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_dueDate.toLocal().toString().split(' ')[0]),
                ),
              ],
            ),

            // Fehlermeldung
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red.shade700, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Aktions-Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : _cancel,
                  child: const Text('Abbrechen (Esc)'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveTask,
                  child: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Speichern (Enter)'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String mapPriority(String? value) {
    switch (value) {
      case 'DRINGEND_WICHTIG':
      case 'DRINGEND_NICHT_WICHTIG':
      case 'NICHT_DRINGEND_WICHTIG':
      case 'NICHT_DRINGEND_NICHT_WICHTIG':
        return value!;
      default:
        return 'NICHT_DRINGEND_NICHT_WICHTIG';
    }
  }
}