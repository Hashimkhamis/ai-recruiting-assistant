import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import '/core/config/api_config.dart';

class TaskService {
  static String get _baseUrl => ApiConfig.taskBaseUrl;
  final String token;

  TaskService(this.token);

  Future<List<Task>> fetchTasks() async {
    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Task.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tasks');
    }
  }

  Future<Task> fetchTaskById(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return Task.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to load task');
    }
  }

  // #48 Projects und Tasks verfeinern: createTask gibt jetzt den erstellten Task zurück.
  // Dies ist wichtig, damit das Frontend die vom Backend generierte ID für den Task erhält.
  Future<Task> createTask(Task task) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      // #48: Den erstellten Task aus der Antwort deserialisieren und zurückgeben.
      return Task.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to create task: ${response.body}'); // #48: Detailliertere Fehlermeldung
    }
  }

  // #48 Projects und Tasks verfeinern: updateTask gibt den aktualisierten Task zurück.
  // Dies ist wichtig, damit das Frontend Änderungen, einschliesslich persistierter Subtasks mit IDs, erhält.
  Future<Task> updateTask(Task task) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${task.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 200) {
      // #48: Den aktualisierten Task aus der Antwort deserialisieren und zurückgeben.
      return Task.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to update task: ${response.body}'); // #48: Detailliertere Fehlermeldung
    }
  }

  Future<void> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Fehler beim Löschen: ${response.body}');
    }
  }

  Future<List<Task>> fetchHighPriorityTasks() async {
    final allTasks = await fetchTasks();
    return allTasks.where((task) => task.priority?.toLegacyString().toLowerCase() == 'high').toList();
  }
}
