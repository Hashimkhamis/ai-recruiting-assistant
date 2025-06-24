import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/task.dart';
import '../models/task_priority.dart';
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
  late String _status;
  late String _priority;
  DateTime? _dueDate;
  bool _isLoading = false;
  String? _errorMessage;
  late FocusNode _titleFocusNode;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);
    _status = widget.task.status;
    _priority = _mapPriorityToBackend(widget.task.priority?.toLegacyString() ?? 'MEDIUM');
    _dueDate = widget.task.dueDate;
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

  // Map any old/inconsistent priority values to backend values
  String _mapPriorityToBackend(String priority) {
    switch (priority.toUpperCase()) {
      case 'UNWICHTIG':
      case 'NIEDRIG':
      case 'LOW':
        return 'LOW';
      case 'NICHT_DRINGEND':
      case 'MITTEL':
      case 'MEDIUM':
        return 'MEDIUM';
      case 'WICHTIG':
      case 'DRINGEND':
      case 'HOCH':
      case 'HIGH':
        return 'HIGH';
      default:
        return 'LOW'; // Default fallback
    }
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
      case 'IDEA_STORAGE': return 'Idea Storage';
      case 'REVIEW': return 'Review';
      case 'CLOSED': return 'Done';
      case 'ARCHIVED': return 'Archived';
      default: return status;
    }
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
      final updatedTask = Task(
        id: widget.task.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _status,
        priority: TaskPriority.fromLegacyString(_priority),
        dueDate: _dueDate,
        project: widget.task.project,
        subtasks: widget.task.subtasks,
        commentCount: widget.task.commentCount,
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
        child: Material(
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
                  Text('Owner: ${widget.task.owner!.fullName}', style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            if (widget.task.assignees.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.group, size: 16, color: Colors.black54),
                  const SizedBox(width: 4),
                  Text('Bearbeiter: ${widget.task.assignees.map((a) => a.fullName).join(", ")}', style: TextStyle(fontSize: 12, color: Colors.black54)),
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
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'IDEA_STORAGE', child: Text('Idea Storage')),
                      DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                      DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Progress')),
                      DropdownMenuItem(value: 'REVIEW', child: Text('Review')),
                      DropdownMenuItem(value: 'CLOSED', child: Text('Done')),
                      DropdownMenuItem(value: 'ARCHIVED', child: Text('Archived')),
                    ],
                    onChanged: (value) => setState(() => _status = value!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _priority,
                    decoration: const InputDecoration(
                      labelText: 'Priorität',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'LOW', child: Text('Low')),
                      DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                      DropdownMenuItem(value: 'HIGH', child: Text('High')),
                    ],
                    onChanged: (value) => setState(() => _priority = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Fälligkeitsdatum
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() => _dueDate = picked);
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                                     labelText: 'Due Date',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(_dueDate?.toLocal().toString().split(' ')[0] ?? 'Kein Datum'),
                    const Spacer(),
                    Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                  ],
                ),
              ),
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
      ),
    );
  }
} 