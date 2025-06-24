// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Task _$TaskFromJson(Map<String, dynamic> json) => Task(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String,
  description: json['description'] as String? ?? '',
  status: json['status'] as String? ?? 'TODO',
  priority: _priorityFromJson(json['priority'] as String?),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  project: json['project'] == null
      ? null
      : Project.fromJson(json['project'] as Map<String, dynamic>),
  subtasks:
      (json['subtasks'] as List<dynamic>?)
          ?.map((e) => Subtask.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
  owner: json['owner'] == null
      ? null
      : Member.fromJson(json['owner'] as Map<String, dynamic>),
  assignees:
      (json['assignees'] as List<dynamic>?)
          ?.map((e) => Member.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$TaskToJson(Task instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'status': instance.status,
  'priority': _priorityToJson(instance.priority),
  'dueDate': instance.dueDate?.toIso8601String(),
  'project': instance.project,
  'subtasks': instance.subtasks,
  'commentCount': instance.commentCount,
  'owner': instance.owner,
  'assignees': instance.assignees,
};
