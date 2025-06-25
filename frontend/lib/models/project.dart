import 'package:flutter/material.dart';
import 'package:frontend/models/task.dart';
import 'package:frontend/models/member.dart';

class Project {
  final int? id;
  final String title;
  final String description;
  final String status; // z.B. 'Aktiv', 'Archiviert', 'Abgeschlossen'
  final DateTime startDate;
  final DateTime endDate;
  final Color color;              // ← neu
  final List<Task> tasks;
  final List<Member> members;

  Project({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.color = Colors.purple,   // Default-Farbe
    this.tasks = const [],
    this.members = const [],
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    // Farbangabe als Hex-String im Backend (z.B. "#FF5722")
    final hex = (json['color'] as String?) ?? '#9C27B0';
    Color parsed;
    try {
      parsed = Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      parsed = Colors.purple;
    }

    return Project(
      id: json['id'],
      title: json['title'] ?? 'Ohne Titel',
      description: json['description'] ?? '',
      status: json['status'] ?? 'Aktiv',
      startDate:
      DateTime.tryParse(json['startDate'] ?? '') ?? DateTime(2000),
      endDate:
      DateTime.tryParse(json['endDate'] ?? '') ?? DateTime(2000),
      color: parsed,               // ← aus JSON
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
      if (id != null) 'id': id!,
      'title': title,
      'description': description,
      'status': status,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'color': '#${color.value.toRadixString(16).substring(2)}', // als Hex
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'members': members.map((m) => m.toJson()).toList(),
    };
  }
}