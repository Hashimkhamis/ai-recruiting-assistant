// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Project _$ProjectFromJson(Map<String, dynamic> json) => Project(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String,
  description: json['description'] as String,
  status: json['status'] as String,
  startDate: DateTime.parse(json['startDate'] as String),
  endDate: DateTime.parse(json['endDate'] as String),
  color: json['color'] == null
      ? Colors.purple
      : const ColorConverter().fromJson(json['color'] as String),
  tasks:
      (json['tasks'] as List<dynamic>?)
          ?.map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  members:
      (json['members'] as List<dynamic>?)
          ?.map((e) => Member.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  stage:
      $enumDecodeNullable(_$ProjectStageEnumMap, json['stage']) ??
      ProjectStage.active,
);

Map<String, dynamic> _$ProjectToJson(Project instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'status': instance.status,
  'startDate': instance.startDate.toIso8601String(),
  'endDate': instance.endDate.toIso8601String(),
  'color': const ColorConverter().toJson(instance.color),
  'tasks': instance.tasks,
  'members': instance.members,
  'stage': _$ProjectStageEnumMap[instance.stage],
};

const _$ProjectStageEnumMap = {
  ProjectStage.active: 'ACTIVE',
  ProjectStage.archived: 'ARCHIVED',
  ProjectStage.completed: 'COMPLETED',
};
