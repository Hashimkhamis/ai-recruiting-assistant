import 'package:frontend/models/project.dart';
import 'package:frontend/models/subtask.dart';
import 'package:frontend/models/task_priority.dart';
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

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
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
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, status: $status, priority: ${priority?.displayName}, subtasks: ${subtasks.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.status == status &&
        other.priority == priority &&
        other.dueDate == dueDate &&
        other.project == project &&
        other.subtasks == subtasks &&
        other.commentCount == commentCount;
  }

  @override
  int get hashCode {
    return Object.hash(
      id, title, description, status, priority, 
      dueDate, project, subtasks, commentCount
    );
  }
}