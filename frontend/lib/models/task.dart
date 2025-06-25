import 'package:frontend/models/project.dart';
import 'package:frontend/models/subtask.dart';
import 'package:frontend/models/task_priority.dart';
import 'package:frontend/models/member.dart';
import 'package:json_annotation/json_annotation.dart';

part 'task.g.dart';

// Helper functions for TaskPriority JSON serialization
String? _priorityToJson(TaskPriority? priority) => priority?.toLegacyString();
TaskPriority? _priorityFromJson(String? priority) => 
    priority != null ? TaskPriority.fromLegacyString(priority) : null;

@JsonSerializable()
class Task {
  final int? id;
  final String title;
  final String description;
  final String status; // e.g. 'TODO', 'IN_PROGRESS', 'CLOSED'
  
  /// NEU: Eisenhower-Matrix Prioritätssystem
  /// Ersetzt das alte String-basierte priority Feld
  @JsonKey(toJson: _priorityToJson, fromJson: _priorityFromJson)
  final TaskPriority? priority;
  
  final DateTime? dueDate;
  final Project? project;
  
  /// NEU: Erweiterte Subtasks mit Owner, Logs und Done-Status
  final List<Subtask> subtasks;
  
  final int commentCount;
  final Member? owner;
  final List<Member> assignees;

  const Task({
    this.id,
    required this.title,
    this.description = '',
    this.status = 'TODO',
    this.priority,
    this.dueDate,
    this.project,
    this.subtasks = const [],
    this.commentCount = 0,
    this.owner,
    this.assignees = const [],
  });

  /// Factory constructor mit Rückwärtskompatibilität für String-Prioritäten
  factory Task.withLegacyPriority({
    int? id,
    required String title,
    String description = '',
    String status = 'TODO', 
    String? legacyPriority,
    DateTime? dueDate,
    Project? project,
    List<Subtask> subtasks = const [],
    int commentCount = 0,
    Member? owner,
    List<Member> assignees = const [],
  }) {
    return Task(
      id: id,
      title: title,
      description: description,
      status: status,
      priority: legacyPriority != null 
          ? TaskPriority.fromLegacyString(legacyPriority)
          : TaskPriority.low(),
      dueDate: dueDate,
      project: project,
      subtasks: subtasks,
      commentCount: commentCount,
      owner: owner,
      assignees: assignees,
    );
  }

  /// Gibt die Priorität als String zurück (für Rückwärtskompatibilität)
  String get priorityString => priority?.toLegacyString() ?? 'LOW';

  /// Prüft ob die Task abgeschlossen ist
  bool get isCompleted => status == 'CLOSED';

  /// Gibt die Anzahl erledigter Subtasks zurück
  int get completedSubtasksCount => subtasks.where((s) => s.done).length;

  /// Prüft ob alle Subtasks erledigt sind
  bool get allSubtasksCompleted => subtasks.isNotEmpty && subtasks.every((s) => s.done);

  /// Gibt den Fortschritt der Subtasks als Prozentsatz zurück (0.0 - 1.0)
  double get subtaskProgress {
    if (subtasks.isEmpty) return 0.0;
    return completedSubtasksCount / subtasks.length;
  }

  /// Fügt eine neue Subtask hinzu
  Task addSubtask(Subtask subtask) {
    return copyWith(subtasks: [...subtasks, subtask]);
  }

  /// Aktualisiert eine Subtask
  Task updateSubtask(int subtaskId, Subtask updatedSubtask) {
    final updatedSubtasks = subtasks.map((s) => 
        s.id == subtaskId ? updatedSubtask : s).toList();
    return copyWith(subtasks: updatedSubtasks);
  }

  /// Entfernt eine Subtask
  Task removeSubtask(int subtaskId) {
    final updatedSubtasks = subtasks.where((s) => s.id != subtaskId).toList();
    return copyWith(subtasks: updatedSubtasks);
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    // Defensive fromJson logic from teammate's branch
    final assigneesList = (json['assignees'] as List<dynamic>?)
        ?.map((e) => Member.fromJson(e as Map<String, dynamic>))
        .toList() ??
        [];
    return Task(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'TODO',
      priority: _priorityFromJson(json['priority']),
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
  Map<String, dynamic> toJson() => _$TaskToJson(this);

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? status,
    TaskPriority? priority,
    DateTime? dueDate,
    Project? project,
    List<Subtask>? subtasks,
    int? commentCount,
    Member? owner,
    List<Member>? assignees,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      project: project ?? this.project,
      subtasks: subtasks ?? this.subtasks,
      commentCount: commentCount ?? this.commentCount,
      owner: owner ?? this.owner,
      assignees: assignees ?? this.assignees,
    );
  }

  @override
  String toString() {
    return 'Task{id: $id, title: $title, status: $status, priority: ${priority?.displayName}, dueDate: $dueDate}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          status == other.status &&
          priority == other.priority &&
          dueDate == other.dueDate &&
          project == other.project;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      description.hashCode ^
      status.hashCode ^
      priority.hashCode ^
      dueDate.hashCode ^
      project.hashCode;
}