// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_priority.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskPriority _$TaskPriorityFromJson(Map<String, dynamic> json) => TaskPriority(
  urgent: json['urgent'] as bool? ?? false,
  important: json['important'] as bool? ?? false,
);

Map<String, dynamic> _$TaskPriorityToJson(TaskPriority instance) =>
    <String, dynamic>{
      'urgent': instance.urgent,
      'important': instance.important,
    };
