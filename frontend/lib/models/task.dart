import 'package:frontend/models/project.dart';
import 'subtask.dart';

class Task {
  final int? id;
  final String title;
  final String description;
  final String status; // e.g. 'TODO', 'IN_PROGRESS', 'CLOSED'
  final String priority;
  final DateTime dueDate;
  final Project project;
  final List<Subtask> subtasks;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
    required this.project,
    this.subtasks = const [],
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
      subtasks: (json['subtasks'] as List<dynamic>?)
          ?.map((e) => Subtask.fromJson(e))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'dueDate': dueDate.toIso8601String(),
      'project': project.toJson(),
      'subtasks': subtasks.map((t) => t.toJson()).toList(),
    };

    if (id != null) {
      map['id'] = id!;
    }

    return map;
  }

  bool get isCompleted => status == 'DONE';

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? dueDate,
    Project? project,
    List<Subtask>? subtasks,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      project: project ?? this.project,
      subtasks: subtasks ?? this.subtasks,
    );
  }
}