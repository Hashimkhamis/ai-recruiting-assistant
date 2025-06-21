import 'package:frontend/models/task.dart';
import 'package:frontend/models/member.dart';

class Project {
  final int? id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final List<Task> tasks;
  final List<Member> members;

  Project({
    this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.tasks = const [],
    this.members = const [],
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
      members: (json['members'] as List<dynamic>?)
          ?.map((e) => Member.fromJson(e))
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
      'members': members.map((m) => m.toJson()).toList(),
    };
  }
}
