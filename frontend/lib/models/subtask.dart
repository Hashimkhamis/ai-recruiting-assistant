import 'package:json_annotation/json_annotation.dart';

part 'subtask.g.dart';

/// Log-Eintrag für Subtask-Verfolgung
/// Speichert chronologische Einträge mit Zeitstempel, Autor und Text
@JsonSerializable()
class SubtaskLogEntry {
  final int? id;
  final DateTime timestamp;
  final String author;
  final String text;

  const SubtaskLogEntry({
    this.id,
    required this.timestamp,
    required this.author,
    required this.text,
  });

  factory SubtaskLogEntry.fromJson(Map<String, dynamic> json) => _$SubtaskLogEntryFromJson(json);
  Map<String, dynamic> toJson() => _$SubtaskLogEntryToJson(this);

  SubtaskLogEntry copyWith({
    int? id,
    DateTime? timestamp,
    String? author,
    String? text,
  }) {
    return SubtaskLogEntry(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      author: author ?? this.author,
      text: text ?? this.text,
    );
  }

  @override
  String toString() {
    return 'SubtaskLogEntry(id: $id, timestamp: $timestamp, author: $author, text: $text)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubtaskLogEntry &&
        other.id == id &&
        other.timestamp == timestamp &&
        other.author == author &&
        other.text == text;
  }

  @override
  int get hashCode => Object.hash(id, timestamp, author, text);
}

/// Erweiterte Subtask-Entität entsprechend den neuen Anforderungen
/// 
/// NEUE FEATURES:
/// - Owner-Feld (read-only, initial der Ersteller)
/// - Log-Einträge für chronologische Verfolgung
/// - Done-Boolean für Abschluss-Status mit Strikethrough-Darstellung
/// - Erweiterte Beziehungsverwaltung
@JsonSerializable()
class Subtask {
  final int? id;
  final String title;
  final String? description;
  
  /// Owner der Subtask (read-only, initial der Ersteller)
  final String owner;
  
  /// Chronologische Log-Einträge für Updates
  final List<SubtaskLogEntry> logs;
  
  /// Abschluss-Status (ersetzt das alte Status-Enum)
  final bool done;
  
  /// Referenz zur Haupt-Task (wird vom Backend gesetzt)
  final int? taskId;

  const Subtask({
    this.id,
    required this.title,
    this.description,
    required this.owner,
    this.logs = const [],
    this.done = false,
    this.taskId,
  });

  /// Factory constructor für neue Subtasks
  factory Subtask.create({
    required String title,
    String? description,
    required String owner,
    int? taskId,
  }) {
    return Subtask(
      title: title,
      description: description,
      owner: owner,
      logs: [
        SubtaskLogEntry(
          timestamp: DateTime.now(),
          author: owner,
          text: 'Subtask erstellt',
        ),
      ],
      done: false,
      taskId: taskId,
    );
  }

  /// Fügt einen neuen Log-Eintrag hinzu
  Subtask addLogEntry(String author, String text) {
    final newLog = SubtaskLogEntry(
      timestamp: DateTime.now(),
      author: author,
      text: text,
    );
    
    return copyWith(
      logs: [...logs, newLog],
    );
  }

  /// Markiert die Subtask als erledigt/nicht erledigt
  Subtask toggleDone(String author) {
    final newDone = !done;
    final logText = newDone ? 'Als erledigt markiert' : 'Als nicht erledigt markiert';
    
    return addLogEntry(author, logText).copyWith(done: newDone);
  }

  /// CSS-Klasse für Strikethrough-Darstellung
  String get cssClass => done ? 'subtask-done' : 'subtask-pending';

  /// Status-Text für UI-Darstellung
  String get statusText => done ? 'Erledigt' : 'Offen';

  factory Subtask.fromJson(Map<String, dynamic> json) => _$SubtaskFromJson(json);
  Map<String, dynamic> toJson() => _$SubtaskToJson(this);

  Subtask copyWith({
    int? id,
    String? title,
    String? description,
    String? owner,
    List<SubtaskLogEntry>? logs,
    bool? done,
    int? taskId,
  }) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      owner: owner ?? this.owner,
      logs: logs ?? this.logs,
      done: done ?? this.done,
      taskId: taskId ?? this.taskId,
    );
  }

  @override
  String toString() {
    return 'Subtask(id: $id, title: $title, owner: $owner, done: $done, logs: ${logs.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Subtask &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.owner == owner &&
        other.logs == logs &&
        other.done == done &&
        other.taskId == taskId;
  }

  @override
  int get hashCode {
    return Object.hash(id, title, description, owner, logs, done, taskId);
  }
}