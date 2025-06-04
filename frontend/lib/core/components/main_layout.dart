import 'package:flutter/material.dart';
import 'left_sidebar.dart';
import 'right_sidebar.dart'; // Standard RightSidebar
import 'ui_constants.dart';

class MainLayout extends StatelessWidget {
  final Widget child;
  final int selectedIndex;
  final void Function(int) onItemTapped;
  final Widget? rightSidebar; // ➕ Optional für flexible Sidebar

  const MainLayout({
    super.key,
    required this.child,
    required this.selectedIndex,
    required this.onItemTapped,
    this.rightSidebar, // ➕
  });

  @override
  Widget build(BuildContext context) {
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
            child: rightSidebar ?? const RightSidebar(),
          ),
        ],
      ),
    );
  }
}