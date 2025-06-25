// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_calendar_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleCalendarEvent _$GoogleCalendarEventFromJson(Map<String, dynamic> json) =>
    GoogleCalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      allDay: json['allDay'] as bool,
      location: json['location'] as String?,
      meetingUrl: json['meetingUrl'] as String?,
      status: json['status'] as String?,
      colorId: json['colorId'] as String?,
      isRecurring: json['isRecurring'] as bool,
    );

Map<String, dynamic> _$GoogleCalendarEventToJson(
  GoogleCalendarEvent instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'startTime': instance.startTime.toIso8601String(),
  'endTime': instance.endTime.toIso8601String(),
  'allDay': instance.allDay,
  'location': instance.location,
  'meetingUrl': instance.meetingUrl,
  'status': instance.status,
  'colorId': instance.colorId,
  'isRecurring': instance.isRecurring,
};
