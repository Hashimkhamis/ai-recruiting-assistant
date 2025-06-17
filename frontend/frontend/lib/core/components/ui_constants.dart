import 'package:flutter/material.dart';

class UIConstants {
  // Farben
  static const Color primaryColor = Color(0xFF6A5AE0);
  static const Color backgroundDefault = Color(0xFFFFFFFF);
  static const Color backgroundSidebar = Color(0xFFFFFFFF);
  static const Color backgroundCard = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF9E9E9E);

  // Textfarben für AppText
  static const Color textColor = textPrimary;
  static const Color secondaryTextColor = textSecondary;

  // Radius
  static const double borderRadius = 12.0;

  // Schatten
  static const List<BoxShadow> boxShadow = [
    BoxShadow(
      color: Colors.black12,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  // Abstände
  static const double spacing = 16.0;
  static const double padding = spacing;
  static const double defaultPadding = 16.0;
}