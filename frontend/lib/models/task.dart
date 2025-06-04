import 'package:frontend/models/project.dart';

class Task {
  final int id;
  final String title;
  final String description;
  final String status; // e.g. 'TODO', 'IN_PROGRESS', 'CLOSED'
  final String priority;
  final DateTime dueDate;
  final Project project;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
    required this.project,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'TODO',
      priority: json['priority'] ?? 'LOW',
      dueDate: DateTime.tryParse(json['dueDate'] ?? '') ?? DateTime.now(),
      project: json['project'] != null
          ? Project.fromJson(json['project'])
          : Project(
        id: -1,
        title: 'Unbekannt',
        description: '',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'dueDate': dueDate.toIso8601String(),
      'project': project.toJson(),
    };
  }
  /// Hilfsmethode, um erledigte Aufgaben im UI leichter zu erkennen
  bool get isCompleted => status == 'DONE';
}