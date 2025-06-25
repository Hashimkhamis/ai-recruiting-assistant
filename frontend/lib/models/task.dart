import 'package:frontend/models/project.dart';
import 'subtask.dart';
import 'package:frontend/models/member.dart';

class Task {
  final int? id;
  final String title;
  final String description;
  final String status; // e.g. 'TODO', 'IN_PROGRESS', 'CLOSED'
  final String priority;
  final DateTime dueDate;
  final Project project;
  final List<Subtask> subtasks;
  final Member? owner;
  final List<Member> assignees;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
    required this.project,
    this.subtasks = const [],
    this.owner,
    this.assignees = const [],
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    List<Member> assigneesList = [];
    if (json['assignees'] is List) {
      assigneesList = (json['assignees'] as List<dynamic>).map((e) => Member.fromJson(e)).toList();
    }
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
        status: 'Aktiv',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      ),
      subtasks: (json['subtasks'] as List<dynamic>?)
          ?.map((e) => Subtask.fromJson(e))
          .toList() ?? [],
      owner: (json['owner'] != null && json['owner'] is Map<String, dynamic>) ? Member.fromJson(json['owner']) : null,
      assignees: assigneesList,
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
      'owner': owner?.toJson(),
      'assignees': assignees.map((a) => a.toJson()).toList(),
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
    Member? owner,
    List<Member>? assignees,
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
      owner: owner ?? this.owner,
      assignees: assignees ?? this.assignees,
    );
  }
}