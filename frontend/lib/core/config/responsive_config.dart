import 'package:flutter/material.dart';

/// Responsive Design-Konfiguration für verschiedene Bildschirmgrößen
/// Automatische Anpassung von Abständen, Schriftgrößen und Layouts
class ResponsiveConfig {
  static const double _mobileBreakpoint = 600;
  static const double _tabletBreakpoint = 900;
  static const double _desktopBreakpoint = 1200;

  /// Prüft, ob die aktuelle Bildschirmbreite als Mobile gilt
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < _mobileBreakpoint;
  }

  /// Prüft, ob die aktuelle Bildschirmbreite als Tablet gilt
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= _mobileBreakpoint && width < _tabletBreakpoint;
  }

  /// Prüft, ob die aktuelle Bildschirmbreite als Desktop gilt
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= _desktopBreakpoint;
  }

  /// Gibt die aktuelle Bildschirmgröße-Kategorie zurück
  static String getScreenSize(BuildContext context) {
    if (isMobile(context)) return 'mobile';
    if (isTablet(context)) return 'tablet';
    return 'desktop';
  }

  /// Responsive Abstände basierend auf Bildschirmgröße
  static double getResponsivePadding(BuildContext context) {
    if (isMobile(context)) return 16.0;
    if (isTablet(context)) return 24.0;
    return 32.0;
  }

  /// Responsive Schriftgrößen
  static double getResponsiveFontSize(BuildContext context, {
    double mobile = 14.0,
    double tablet = 16.0,
    double desktop = 18.0,
  }) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }

  /// Responsive Icon-Größen
  static double getResponsiveIconSize(BuildContext context) {
    if (isMobile(context)) return 20.0;
    if (isTablet(context)) return 24.0;
    return 28.0;
  }

  /// Responsive Button-Größen
  static EdgeInsets getResponsiveButtonPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
    }
    if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0);
    }
    return const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20.0);
  }

  /// Responsive Card-Abstände
  static EdgeInsets getResponsiveCardMargin(BuildContext context) {
    if (isMobile(context)) return const EdgeInsets.all(8.0);
    if (isTablet(context)) return const EdgeInsets.all(12.0);
    return const EdgeInsets.all(16.0);
  }

  /// Responsive Grid-Spaltanzahl
  static int getResponsiveGridColumns(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }

  /// Responsive Container-Breite (für zentrierte Inhalte)
  static double getResponsiveContainerWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (isMobile(context)) return screenWidth * 0.95;
    if (isTablet(context)) return screenWidth * 0.8;
    return screenWidth * 0.6;
  }

  /// Debug-Information für die aktuelle responsive Konfiguration
  static void printResponsiveInfo(BuildContext context) {
    print('=== Responsive Configuration ===');
    print('Screen Size: ${getScreenSize(context)}');
    print('Screen Width: ${MediaQuery.of(context).size.width}');
    print('Screen Height: ${MediaQuery.of(context).size.height}');
    print('Padding: ${getResponsivePadding(context)}');
    print('Grid Columns: ${getResponsiveGridColumns(context)}');
    print('Container Width: ${getResponsiveContainerWidth(context)}');
    print('===============================');
  }
} 