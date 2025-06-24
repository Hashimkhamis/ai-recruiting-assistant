import 'package:flutter/material.dart';
import 'package:frontend/core/components/ui_constants.dart';
import '../models/task.dart';
import '../models/project.dart';
import '../services/project_service.dart';
import '../services/task_service.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/member.dart';

class AddTaskDialogGlobal extends StatefulWidget {
  final String token;

  const AddTaskDialogGlobal({super.key, required this.token});

  @override
  State<AddTaskDialogGlobal> createState() => _AddTaskDialogGlobalState();
}

class _AddTaskDialogGlobalState extends State<AddTaskDialogGlobal> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _dueDate;
  String _priority = 'UNWICHTIG'; // #48 Projects und Tasks verfeinern: Initialwert für die Priorität, passend zu den neuen Dropdown-Items.
  String _status = 'TODO'; // #48 Projects und Tasks verfeinern: Initialwert für den Status.
  Project? _selectedProject;
  late Future<List<Project>> _projects;

  @override
  void initState() {
    super.initState();
    // Hier den token aus dem Widget weitergeben
    _projects = ProjectService(widget.token).fetchProjects();
  }

  // #48 Projects und Tasks verfeinern: Mapping-Funktion für alte Prioritätswerte auf die neuen Dropdown-Labels.
  // Stellt sicher, dass auch Tasks, die mit alten Prioritätswerten (LOW/MEDIUM/HIGH) aus dem Backend kommen,
  // korrekt im Frontend angezeigt und ausgewählt werden können.
  String mapPriority(String? value) {
    switch (value) {
      case 'LOW':
        return 'UNWICHTIG';
      case 'MEDIUM':
        return 'NICHT_DRINGEND';
      case 'HIGH':
        return 'WICHTIG';
      case 'DRINGEND':
        return 'DRINGEND';
      case 'WICHTIG':
        return 'WICHTIG';
      case 'UNWICHTIG':
        return 'UNWICHTIG';
      case 'NICHT_DRINGEND':
        return 'NICHT_DRINGEND';
      default:
        return 'WICHTIG'; // Default-Wert, falls unbekannter Wert auftaucht
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: UIConstants.backgroundDefault,
      title: const Text('Neue Aufgabe erstellen'),
      content: FutureBuilder<List<Project>>(
        future: _projects,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();

          return SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Project>(
                    value: _selectedProject,
                    decoration: const InputDecoration(labelText: 'Projekt'),
                    items: snapshot.data!
                        .map((p) => DropdownMenuItem(
                      value: p,
                      child: Text(p.title),
                    ))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedProject = val),
                    validator: (value) => value == null ? 'Projekt erforderlich' : null,
                  ),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Titel'),
                    validator: (value) => value!.isEmpty ? 'Titel erforderlich' : null,
                  ),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Beschreibung'),
                    validator: (value) => value!.isEmpty ? 'Beschreibung erforderlich' : null,
                  ),
                  // #48 Projects und Tasks verfeinern: Dropdown für die Priorität mit den neuen definierten Werten (Wichtig, Dringend, Unwichtig, Nicht Dringend).
                  // Der Initialwert wird auf 'UNWICHTIG' gesetzt, um Konsistenz zu gewährleisten.
                  DropdownButtonFormField<String>(
                    value: _priority,
                    decoration: const InputDecoration(labelText: 'Priorität'),
                    items: const [
                      DropdownMenuItem(value: 'WICHTIG', child: Text('Wichtig')),
                      DropdownMenuItem(value: 'DRINGEND', child: Text('Dringend')),
                      DropdownMenuItem(value: 'UNWICHTIG', child: Text('Unwichtig')),
                      DropdownMenuItem(value: 'NICHT_DRINGEND', child: Text('Nicht Dringend')),
                    ],
                    onChanged: (val) => setState(() => _priority = val!)),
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
                        child: Text(_dueDate != null
                            ? _dueDate!.toLocal().toString().split(' ')[0]
                            : 'Datum wählen'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate() && _dueDate != null && _selectedProject != null) {
              final Map<String, dynamic> decodedToken = JwtDecoder.decode(widget.token);
              final dynamic userIdOrEmail = decodedToken['userId'] ?? decodedToken['sub'];
              //Member ownerMember;
              //try {
              //  ownerMember = _selectedProject!.members.firstWhere(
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
                title: _titleController.text,
                description: _descriptionController.text,
                status: _status,
                priority: _priority,
                dueDate: _dueDate!,
                project: _selectedProject!,
                //owner: ownerMember,
              );
              try {
                await TaskService(widget.token).createTask(task);
                Navigator.pop(context, task);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Fehler beim Speichern: $e')),
                );
              }
            }
          },
          child: const Text('Erstellen'),
        )
      ],
    );
  }
}
