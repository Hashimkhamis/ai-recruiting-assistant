import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/project.dart';
import '/core/config/api_config.dart';

class ProjectService {
  static String get _baseUrl => ApiConfig.projectBaseUrl;

  final String token;

  ProjectService(this.token);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<List<Project>> fetchProjects() async {
    print('[DEBUG] Fetching projects with token: $token');
    print('[DEBUG] Headers: $_headers');

    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: _headers,
    );

    print('[DEBUG] Response Status: ${response.statusCode}');
    print('[DEBUG] Response Body: ${response.body}');

    if (response.statusCode == 200) {
      List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => Project.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load projects: ${response.statusCode} - ${response.body}');
    }
  }

  Future<Project> createProject(Project project) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: _headers,
      body: jsonEncode(project.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Project.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create project: ${response.statusCode} - ${response.body}');
    }
  }

  Future<Project> updateProject(Project project) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${project.id}'),
      headers: _headers,
      body: jsonEncode(project.toJson()),
    );

    if (response.statusCode == 200) {
      return Project.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update project: ${response.statusCode} - ${response.body}');
    }
  }

  Future<void> deleteProject(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete project: ${response.statusCode} - ${response.body}');
    }
  }

  Future<Project> getProjectById(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$id'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return Project.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch project with ID $id: ${response.statusCode} - ${response.body}');
    }
  }

  // Alias method for getAllProjects - uses the same implementation as fetchProjects
  Future<List<Project>> getAllProjects() async {
    return fetchProjects();
  }
}
