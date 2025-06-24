import 'package:json_annotation/json_annotation.dart';

part 'task_priority.g.dart';

/// Task-Priorität basierend auf der Eisenhower-Matrix
/// Entspricht der Backend-Implementation mit urgent/important Dimensionen
/// 
/// Gültige Kombinationen:
/// - urgent=true, important=true (Sofort erledigen)
/// - urgent=true, important=false (Planen)  
/// - urgent=false, important=true (Delegieren)
/// - urgent=false, important=false (Eliminieren)
@JsonSerializable()
class TaskPriority {
  @JsonKey(name: 'urgent')
  final bool urgent;
  
  @JsonKey(name: 'important')
  final bool important;

  const TaskPriority({
    this.urgent = false,
    this.important = false,
  });

  /// Factory constructor für die Standard-Prioritäten
  factory TaskPriority.high() => const TaskPriority(urgent: true, important: true);
  factory TaskPriority.medium() => const TaskPriority(urgent: false, important: true);
  factory TaskPriority.low() => const TaskPriority(urgent: false, important: false);
  factory TaskPriority.urgent() => const TaskPriority(urgent: true, important: false);

  /// Gibt den Anzeige-Namen für die UI zurück
  String get displayName {
    if (urgent && important) return 'Hoch (Dringend & Wichtig)';
    if (urgent && !important) return 'Dringend (Nicht wichtig)';
    if (!urgent && important) return 'Wichtig (Nicht dringend)';
    return 'Niedrig';
  }

  /// Kurzer Name für kompakte Darstellung
  String get shortName {
    if (urgent && important) return 'Hoch';
    if (urgent && !important) return 'Dringend';
    if (!urgent && important) return 'Wichtig';
    return 'Niedrig';
  }

  /// Farbe für die UI-Darstellung
  String get colorName {
    if (urgent && important) return 'red';
    if (urgent && !important) return 'orange';
    if (!urgent && important) return 'blue';
    return 'gray';
  }

  /// Prüft ob die Kombination gültig ist
  bool get isValid {
    // Alle Kombinationen sind erlaubt in der Eisenhower-Matrix
    return true;
  }

  /// Prioritätsstufe für Sortierung (höhere Zahl = höhere Priorität)
  int get level {
    if (urgent && important) return 4; // Höchste Priorität
    if (urgent && !important) return 3;
    if (!urgent && important) return 2;
    return 1; // Niedrigste Priorität
  }

  factory TaskPriority.fromJson(Map<String, dynamic> json) => _$TaskPriorityFromJson(json);
  Map<String, dynamic> toJson() => _$TaskPriorityToJson(this);

  TaskPriority copyWith({
    bool? urgent,
    bool? important,
  }) {
    return TaskPriority(
      urgent: urgent ?? this.urgent,
      important: important ?? this.important,
    );
  }

  @override
  String toString() {
    return 'TaskPriority(urgent: $urgent, important: $important) - ${displayName}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskPriority &&
        other.urgent == urgent &&
        other.important == important;
  }

  @override
  int get hashCode => Object.hash(urgent, important);

  /// Erstellt TaskPriority aus dem alten String-Format für Rückwärtskompatibilität
  static TaskPriority fromLegacyString(String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return TaskPriority.high();
      case 'MEDIUM':
        return TaskPriority.medium();
      case 'LOW':
        return TaskPriority.low();
      default:
        return TaskPriority.low();
    }
  }

  /// Konvertiert zu String für Rückwärtskompatibilität
  String toLegacyString() {
    if (urgent && important) return 'HIGH';
    if (!urgent && important) return 'MEDIUM';
    return 'LOW';
  }
} 