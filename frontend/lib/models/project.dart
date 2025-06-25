import 'package:flutter/material.dart';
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

// Color JSON Converter
class ColorConverter implements JsonConverter<Color, String> {
  const ColorConverter();

  @override
  Color fromJson(String json) {
    try {
      return Color(int.parse(json.replaceFirst('#', '0xFF')));
    } catch (_) {
      return Colors.purple;
    }
  }

  @override
  String toJson(Color color) {
    return '#${color.value.toRadixString(16).substring(2)}';
  }
}

@JsonSerializable()
class Project {
  final int? id;
  final String title;
  final String description;
  final String status; // z.B. 'Aktiv', 'Archiviert', 'Abgeschlossen'
  final DateTime startDate;
  final DateTime endDate;
  
  @ColorConverter()
  final Color color;              // ← neu
  
  final List<Task> tasks;
  final List<Member> members;
  
  /// NEU: Projekt-Stadium entsprechend den Anforderungen 1.2
  final ProjectStage? stage;

  const Project({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.color = Colors.purple,   // Default-Farbe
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
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    Color? color,
    List<Task>? tasks,
    List<Member>? members,
    ProjectStage? stage,
  }) {
    return Project(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      color: color ?? this.color,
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
        other.color == color &&
        other.tasks == tasks &&
        other.members == members &&
        other.stage == stage;
  }

  @override
  int get hashCode {
    return Object.hash(id, title, description, startDate, endDate, color, tasks, members, stage);
  }
}