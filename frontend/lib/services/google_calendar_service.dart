import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config/api_config.dart';

class GoogleCalendarService {
  final String token;
  final String baseUrl = ApiConfig.baseUrl;

  GoogleCalendarService(this.token);

  Future<List<Map<String, dynamic>>> getEvents(DateTime start, DateTime end) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/calendar/events'
            '?start=${start.toIso8601String()}'
            '&end=${end.toIso8601String()}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> events = json.decode(response.body);
        return events.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load Google Calendar events: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load Google Calendar events: $e');
    }
  }

  Future<void> syncEvent(Map<String, dynamic> event) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/calendar/sync'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(event),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to sync event: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to sync event: $e');
    }
  }

  Future<void> unsyncEvent(String eventId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/calendar/sync/$eventId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to unsync event: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to unsync event: $e');
    }
  }

  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> event) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/calendar/events'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(event),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to create event');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> updateEvent(String eventId, Map<String, dynamic> event) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/calendar/events/$eventId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(event),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to update event');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> deleteEvent(String eventId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/calendar/events/$eventId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete event');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
} 