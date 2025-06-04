import 'package:frontend/models/task.dart';

class Project {
  final int? id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final List<Task> tasks;

  Project({
    this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.tasks = const [],
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      title: json['title'] ?? 'Ohne Titel',
      description: json['description'] ?? '',
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime(2000),
      endDate: DateTime.tryParse(json['endDate'] ?? '') ?? DateTime(2000),
      tasks: (json['tasks'] as List<dynamic>?)
          ?.map((e) => Task.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'tasks': tasks.map((t) => t.toJson()).toList(),
    };
  }
}
