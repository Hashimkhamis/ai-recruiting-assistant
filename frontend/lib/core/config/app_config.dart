import 'package:flutter/material.dart';
import 'api_config.dart';
import 'responsive_config.dart';

/// Zentrale App-Konfiguration
/// Initialisiert alle Konfigurationen beim App-Start
class AppConfig {
  static bool _initialized = false;

  /// Initialisiert die App-Konfiguration
  /// Sollte beim App-Start aufgerufen werden
  static void initialize(BuildContext context) {
    if (_initialized) return;
    
    // Debug-Informationen ausgeben
    ApiConfig.printConfig();
    ResponsiveConfig.printResponsiveInfo(context);
    
    _initialized = true;
    print('✅ App configuration initialized successfully');
  }

  /// Prüft, ob die Konfiguration bereits initialisiert wurde
  static bool get isInitialized => _initialized;

  /// Gibt die aktuelle Plattform zurück
  static String get currentPlatform {
    // Diese Information wird von ApiConfig bereitgestellt
    return 'Flutter App';
  }

  /// Debug-Informationen für die gesamte App-Konfiguration
  static void printFullConfig(BuildContext context) {
    print('=== Full App Configuration ===');
    print('Platform: ${currentPlatform}');
    print('Initialized: $_initialized');
    ApiConfig.printConfig();
    ResponsiveConfig.printResponsiveInfo(context);
    print('=============================');
  }
} 