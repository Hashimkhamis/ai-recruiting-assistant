import 'package:flutter/material.dart';
import 'left_sidebar.dart';
import 'right_sidebar.dart';
import 'right_sidebar_calendar.dart';
import 'ui_constants.dart';

class MainLayout extends StatelessWidget {
  final Widget child;
  final int selectedIndex;
  final void Function(int) onItemTapped;
  final Widget? rightSidebar;
  final String currentPath; // 👈 neu hinzugefügt

  const MainLayout({
    super.key,
    required this.child,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.currentPath, // 👈 erforderlich
    this.rightSidebar,
  });

  @override
  Widget build(BuildContext context) {
    final isCalendar = currentPath.startsWith('/calendar');

    return Scaffold(
      body: Row(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: UIConstants.backgroundSidebar,
              border: Border(
                right: BorderSide(color: Color(0xFFE0E0E0)),
              ),
            ),
            child: Sidebar(
              selectedIndex: selectedIndex,
              onTap: onItemTapped,
            ),
          ),
          Expanded(
            child: Container(
              color: UIConstants.backgroundDefault,
              child: child,
            ),
          ),
          Container(
            width: 280,
            decoration: const BoxDecoration(
              color: UIConstants.backgroundSidebar,
              border: Border(
                left: BorderSide(color: Color(0xFFE0E0E0)),
              ),
            ),
            child: rightSidebar ?? (isCalendar ? const RightCalendarSidebar() : const RightSidebar()),
          ),
        ],
      ),
    );
  }
}