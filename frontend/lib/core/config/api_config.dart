import 'package:flutter/foundation.dart';

/// Zentrale API-Konfiguration für das Projekt
/// Automatische Plattform-Erkennung für verschiedene Umgebungen
class ApiConfig {
  /// Base-URL für API-Aufrufe
  /// - Web: localhost:8080
  /// - Android Emulator: 10.0.2.2:8080
  /// - Android Device: localhost:8080 (falls im gleichen Netzwerk)
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080';
    } else {
      // Android Emulator verwendet 10.0.2.2 für localhost
      return 'http://10.0.2.2:8080';
    }
  }

  /// Vollständige URL für Auth-Endpoints
  static String get authBaseUrl => '$baseUrl/api/auth';
  
  /// Vollständige URL für Habit-Endpoints
  static String get habitBaseUrl => '$baseUrl/api/habits';
  
  /// Vollständige URL für Project-Endpoints
  static String get projectBaseUrl => '$baseUrl/api/projects';
  
  /// Vollständige URL für Task-Endpoints
  static String get taskBaseUrl => '$baseUrl/api/tasks';
  
  /// Vollständige URL für Member-Endpoints
  static String get memberBaseUrl => '$baseUrl/api/members';

  /// Debug-Information für die aktuelle Konfiguration
  static void printConfig() {
    print('=== API Configuration ===');
    print('Platform: ${kIsWeb ? 'Web' : 'Mobile'}');
    print('Base URL: $baseUrl');
    print('Auth URL: $authBaseUrl');
    print('Habit URL: $habitBaseUrl');
    print('Project URL: $projectBaseUrl');
    print('Task URL: $taskBaseUrl');
    print('Member URL: $memberBaseUrl');
    print('========================');
  }
} 