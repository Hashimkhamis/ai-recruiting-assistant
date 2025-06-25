import 'package:flutter/foundation.dart'; // kIsWeb
import 'dart:convert'; // für jsonDecode
import 'package:http/http.dart' as http; // für http.get
import '/models/habit.dart';
import '/core/config/api_config.dart';

class HabitService {
  final String token;
  HabitService(this.token);

  static String get baseUrl => ApiConfig.habitBaseUrl;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<List<Habit>> fetchHabits() async {
    print('Fetching habits from: $baseUrl');
    print('Headers: $_headers');
    
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: _headers,
    );

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print('Parsed ${data.length} habits');
      return data.map((json) => Habit.fromJson(json)).toList();
    } else {
      throw Exception('Fehler beim Laden der Habits: ${response.statusCode} - ${response.body}');
    }
  }

  Future<dynamic> getHabit(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$id'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Fehler beim Abrufen des Habits: ${response.statusCode}');
    }
  }

  Future<Habit> createHabit(Map<String, dynamic> habitData) async {
    print('Creating habit with data: $habitData');
    print('Sending to: $baseUrl');
    
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers,
      body: jsonEncode(habitData),
    );

    print('Create habit response status: ${response.statusCode}');
    print('Create habit response body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Habit.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create habit. Status code: ${response.statusCode}, Body: ${response.body}');
    }
  }

  Future<void> deleteHabit(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: _headers,
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete habit. Status code: ${response.statusCode}');
    }
  }

  Future<void> completeHabit(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$id/complete'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to complete habit. Status code: ${response.statusCode}');
    }
  }

  Future<void> activateHabit(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$id/activate'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to activate habit. Status code: ${response.statusCode}');
    }
  }

  Future<void> completeHabitForDate(int id, DateTime date) async {
    final dateString = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    
    final response = await http.post(
      Uri.parse('$baseUrl/$id/complete/$dateString'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to complete habit for date. Status code: ${response.statusCode}, Body: ${response.body}');
    }
  }

  Future<void> removeHabitCompletionForDate(int id, DateTime date) async {
    final dateString = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    
    final response = await http.delete(
      Uri.parse('$baseUrl/$id/complete/$dateString'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to remove habit completion for date. Status code: ${response.statusCode}, Body: ${response.body}');
    }
  }

  Future<Habit> updateHabit(int id, Map<String, dynamic> habitData) async {
    final url = '$baseUrl/$id';
    final response = await http.put(
      Uri.parse(url),
      headers: _headers,
      body: jsonEncode(habitData),
    );
    if (response.statusCode == 200) {
      return Habit.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update habit. Status code: ${response.statusCode}, Body: ${response.body}');
    }
  }
}