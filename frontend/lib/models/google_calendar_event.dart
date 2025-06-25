import 'package:json_annotation/json_annotation.dart';

part 'google_calendar_event.g.dart';

@JsonSerializable()
class GoogleCalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final bool allDay;
  final String? location;
  final String? meetingUrl;
  final String? status;
  final String? colorId;
  final bool isRecurring;

  GoogleCalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.allDay,
    this.location,
    this.meetingUrl,
    this.status,
    this.colorId,
    required this.isRecurring,
  });

  factory GoogleCalendarEvent.fromJson(Map<String, dynamic> json) =>
      _$GoogleCalendarEventFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleCalendarEventToJson(this);

  // Convert to a format that can be displayed in the calendar
  Map<String, dynamic> toCalendarEvent() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'start': startTime.toIso8601String(),
      'end': endTime.toIso8601String(),
      'allDay': allDay,
      'location': location,
      'url': meetingUrl,
      'status': status ?? 'confirmed',
      'color': colorId ?? '#4285F4', // Google Calendar blue
      'type': 'google_calendar',
      'isRecurring': isRecurring,
    };
  }
} 