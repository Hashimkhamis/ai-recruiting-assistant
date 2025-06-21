import 'package:flutter/foundation.dart'; // kIsWeb
import 'dart:convert'; // für jsonDecode
import 'package:http/http.dart' as http; // für http.get
import '/models/habit.dart';

class HabitService {
  final String token;
  HabitService(this.token);

  static final String baseUrl = kIsWeb
      ? 'http://localhost:8080/api/habits'
      : 'http://10.0.2.2:8080/api/habits'; // für Android Emulator oder Device

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<List<Habit>> fetchHabits() async {
    final response = await http.get(
      Uri.parse('http://localhost:8080/api/habits'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Habit.fromJson(json)).toList(); // richtig getypt
    } else {
      throw Exception('Fehler beim Laden der Habits');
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

  Future<void> createHabit(Map<String, dynamic> habitData) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers,
      body: jsonEncode(habitData),
    );

    if (response.statusCode != 201) {
      throw Exception('Fehler beim Erstellen des Habits: ${response.statusCode}');
    }
  }

  Future<void> updateHabit(int id, Map<String, dynamic> habitData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: _headers,
      body: jsonEncode(habitData),
    );

    if (response.statusCode != 200) {
      throw Exception('Fehler beim Aktualisieren des Habits: ${response.statusCode}');
    }
  }

  Future<void> deleteHabit(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Fehler beim Löschen des Habits: ${response.statusCode}');
    }
  }
}