// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subtask.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubtaskLogEntry _$SubtaskLogEntryFromJson(Map<String, dynamic> json) =>
    SubtaskLogEntry(
      id: (json['id'] as num?)?.toInt(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      author: json['author'] as String,
      text: json['text'] as String,
    );

Map<String, dynamic> _$SubtaskLogEntryToJson(SubtaskLogEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'timestamp': instance.timestamp.toIso8601String(),
      'author': instance.author,
      'text': instance.text,
    };

Subtask _$SubtaskFromJson(Map<String, dynamic> json) => Subtask(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String,
  description: json['description'] as String?,
  owner: json['owner'] as String,
  logs:
      (json['logs'] as List<dynamic>?)
          ?.map((e) => SubtaskLogEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  done: json['done'] as bool? ?? false,
  taskId: (json['taskId'] as num?)?.toInt(),
);

Map<String, dynamic> _$SubtaskToJson(Subtask instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'owner': instance.owner,
  'logs': instance.logs,
  'done': instance.done,
  'taskId': instance.taskId,
};
