import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models/habit.dart';
import '/core/config/api_config.dart';

Future<List<Habit>> fetchHabits() async {
  final response = await http.get(Uri.parse(ApiConfig.habitBaseUrl));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Habit.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load habits');
  }
}