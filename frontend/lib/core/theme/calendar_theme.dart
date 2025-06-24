import 'package:flutter/material.dart';
import 'app_colors.dart';

class CalendarTheme {
  static ThemeData getModernCalendarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      // Calendar dialog background
      dialogBackgroundColor: Colors.white,
      
      // Color scheme for the calendar
      colorScheme: ColorScheme.light(
        // Primary color for selected date
        primary: AppColors.primary,
        onPrimary: Colors.white,
        
        // Surface colors
        surface: Colors.white,
        onSurface: AppColors.textPrimary,
        
        // Background colors
        background: Colors.white,
        onBackground: AppColors.textPrimary,
        
        // Secondary colors for navigation
        secondary: AppColors.primaryLight,
        onSecondary: Colors.white,
        
        // Outline color for borders
        outline: AppColors.border,
      ),
      
      // Dialog theme
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
      ),
      
      // Text theme for calendar
      textTheme: Theme.of(context).textTheme.copyWith(
        // Month/year header
        headlineSmall: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        // Day labels (S, M, T, W, T, F, S)
        bodySmall: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        // Date numbers
        bodyLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      
      // Button theme for navigation arrows
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      
      // Text button theme for action buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
  
  static Widget wrapDatePicker({
    required BuildContext context,
    required Widget child,
  }) {
    return Theme(
      data: getModernCalendarTheme(context),
      child: child,
    );
  }
} 