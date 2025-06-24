import 'package:frontend/models/task.dart';
import 'package:frontend/models/member.dart';
import 'package:json_annotation/json_annotation.dart';

part 'project.g.dart';

/// Projekt-Stufen entsprechend den neuen Anforderungen
/// Feste drei Werte ohne dynamische Erweiterung
enum ProjectStage {
  @JsonValue('ACTIVE')
  active,
  @JsonValue('ARCHIVED') 
  archived,
  @JsonValue('COMPLETED')
  completed;

  String get displayName {
    switch (this) {
      case ProjectStage.active:
        return 'Aktiv';
      case ProjectStage.archived:
        return 'Archiviert';
      case ProjectStage.completed:
        return 'Abgeschlossen';
    }
  }
}

@JsonSerializable()
class Project {
  final int? id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final List<Task> tasks;
  final List<Member> members;
  
  /// NEU: Projekt-Stadium entsprechend den Anforderungen 1.2
  final ProjectStage? stage;

  const Project({
    this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.tasks = const [],
    this.members = const [],
    this.stage = ProjectStage.active, // Standard: Aktiv
  });

  factory Project.fromJson(Map<String, dynamic> json) => _$ProjectFromJson(json);
  Map<String, dynamic> toJson() => _$ProjectToJson(this);

  Project copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    List<Task>? tasks,
    List<Member>? members,
    ProjectStage? stage,
  }) {
    return Project(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      tasks: tasks ?? this.tasks,
      members: members ?? this.members,
      stage: stage ?? this.stage,
    );
  }

  @override
  String toString() {
    return 'Project(id: $id, title: $title, stage: ${stage?.displayName})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Project &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.tasks == tasks &&
        other.members == members &&
        other.stage == stage;
  }

  @override
  int get hashCode {
    return Object.hash(id, title, description, startDate, endDate, tasks, members, stage);
  }
}
