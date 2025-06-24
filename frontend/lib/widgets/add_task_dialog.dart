import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../models/task.dart';
import '../models/project.dart';
import '../services/task_service.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/member.dart';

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
  String _priority = 'NICHT_DRINGEND_NICHT_WICHTIG'; // Änderung Leif 24.06., Grund: Default auf neuen Enum-Wert gesetzt
  String _status = 'TODO'; // #48 Projects und Tasks verfeinern: Initialwert für den Status.
  late final TaskService _taskService;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService(widget.token); // Token hier weitergeben
  }

  // #48 Projects und Tasks verfeinern: Mapping-Funktion für alte Prioritätswerte auf die neuen Dropdown-Labels.
  // Stellt sicher, dass auch Tasks, die mit alten Prioritätswerten (LOW/MEDIUM/HIGH) aus dem Backend kommen,
  // korrekt im Frontend angezeigt und ausgewählt werden können.
  String mapPriority(String? value) {
    // Änderung Leif 24.06., Grund: Mapping auf neue Enum-Werte, robust gegen alte Werte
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
              // #48 Projects und Tasks verfeinern: Dropdown für die Priorität mit den neuen definierten Werten (Wichtig, Dringend, Unwichtig, Nicht Dringend).
              // Der Initialwert wird auf 'UNWICHTIG' gesetzt, um Konsistenz zu gewährleisten.
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priorität'),
                items: const [
                  DropdownMenuItem(value: 'DRINGEND_WICHTIG', child: Text('Dringend & Wichtig')),
                  DropdownMenuItem(value: 'DRINGEND_NICHT_WICHTIG', child: Text('Dringend & Nicht wichtig')),
                  DropdownMenuItem(value: 'NICHT_DRINGEND_WICHTIG', child: Text('Nicht dringend & Wichtig')),
                  DropdownMenuItem(value: 'NICHT_DRINGEND_NICHT_WICHTIG', child: Text('Nicht dringend & Nicht wichtig')),
                ], // Änderung Leif 24.06., Grund: Dropdown auf neue Enum-Werte umgestellt
                onChanged: (val) => setState(() => _priority = val!),
              ),
              // #48 Projects und Tasks verfeinern: Dropdown für den Status mit allen Backend-Enum-Werten und deren deutschen Labels.
              // Dies stellt das konsistente Mapping zwischen Frontend und Backend sicher.
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'IDEA_STORAGE', child: Text('Ideenspeicher')),
                  DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                  DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Bearbeitung')),
                  DropdownMenuItem(value: 'REVIEW', child: Text('Review')),
                  DropdownMenuItem(value: 'CLOSED', child: Text('Abgeschlossen')),
                  DropdownMenuItem(value: 'ARCHIVED', child: Text('Archiviert')),
                ],
                onChanged: (val) => setState(() => _status = val!)),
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

              //Member? ownerMember;
              //try {
              //  final Map<String, dynamic> decodedToken = JwtDecoder.decode(widget.token); // Token hier übergeben
              //  final dynamic userIdOrEmail = decodedToken['userId'] ?? decodedToken['sub'];
              //  ownerMember = widget.project.members.firstWhere(
              //    (m) =>
              //      (userIdOrEmail is int && m.userId == userIdOrEmail) ||
              //      (userIdOrEmail is String && m.email == userIdOrEmail),
              //  );
              //} catch (_) {
              //  ScaffoldMessenger.of(context).showSnackBar(
              //    const SnackBar(content: Text('Du bist kein Mitglied dieses Projekts!')),
              //  );
              //  return;
              //}
              final task = Task(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                status: _status,
                priority: _priority,
                dueDate: _dueDate!,
                project: widget.project,
                //owner: ownerMember,
              );

              try {
                // #48 Projects und Tasks verfeinern: Task an das Backend senden.
                // createTask gibt den erstellten Task mit seiner ID zurück, was für die Konsistenz wichtig ist.
                final createdTask = await _taskService.createTask(task);
                if (context.mounted) {
                  // #48: Den erstellten Task zurückgeben, um die aufrufende Komponente zu benachrichtigen
                  Navigator.pop(context, createdTask);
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