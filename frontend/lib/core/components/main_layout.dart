import 'package:flutter/material.dart';
import '../../models/project.dart';
import '../../views/project_view.dart';
import '../../widgets/add_project_dialog.dart';
import 'left_sidebar.dart';
import 'right_sidebar.dart';
import 'right_sidebar_calendar.dart';
import 'ui_constants.dart';
import '../config/responsive_config.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  final int selectedIndex;
  final void Function(int) onItemTapped;
  final String currentPath;
  final String? token;

  const MainLayout({
    super.key,
    required this.child,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.currentPath,
    required this.token,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _showProjectFab = false;

  void _setShowProjectFab(bool show) {
    if (mounted) {
      setState(() {
        _showProjectFab = show;
      });
    }
  }

  void _openAddProjectDialog() async {
    if (widget.token == null) return;
    // Now we can open the dialog with the token
    final created = await showDialog<Project>(
      context: context,
      builder: (_) => AddProjectDialog(token: widget.token!),
    );
    // After dialog closes, we need to tell ProjectView to reload.
    // This communication is tricky without a proper state management.
    // The current setup with setState in ProjectView will handle it if it's visible.
  }

  @override
  Widget build(BuildContext context) {
    final isCalendar = widget.currentPath.startsWith('/calendar');
    final isMobile = ResponsiveConfig.isMobile(context);
    const userName = 'Ananda Faris'; // Hardcodierter Benutzername

    // This is a way to inject the callback into the child.
    // It's not the cleanest way, but avoids a big refactor.
    Widget child = widget.child;
    if (widget.child is ProjectView) {
      child = ProjectView(
        token: (widget.child as ProjectView).token,
        showFab: _setShowProjectFab,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Mobile Ansicht
        if (isMobile) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(userName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              backgroundColor: UIConstants.backgroundSidebar,
              elevation: 0,
              iconTheme: const IconThemeData(color: UIConstants.textPrimary), // Stellt sicher, dass das Drawer-Icon sichtbar ist
              actions: [
                // Button zum Öffnen der rechten Seitenleiste (EndDrawer)
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  ),
                ),
              ],
            ),
            // Show FAB only if the callback has set it to true
            floatingActionButton: _showProjectFab ? FloatingActionButton(
              onPressed: _openAddProjectDialog,
              tooltip: 'Neues Projekt hinzufügen',
              child: const Icon(Icons.add),
            ) : null,
            body: child,
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: widget.selectedIndex,
              onTap: widget.onItemTapped,
              selectedItemColor: Colors.deepPurple,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Projects'),
                BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
                BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Habits'),
                BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendar'),
                BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Reports'),
                BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
              ],
            ),
            endDrawer: Drawer(
              child: isCalendar ? const RightCalendarSidebar() : const RightSidebar(),
            ),
          );
        }
        // Desktop/Tablet Ansicht
        else {
          return Scaffold(
            body: Row(
              children: [
                Container(
                  width: 250,
                  decoration: const BoxDecoration(
                    color: UIConstants.backgroundSidebar,
                    border: Border(right: BorderSide(color: Color(0xFFE0E0E0))),
                  ),
                  child: Sidebar(
                    selectedIndex: widget.selectedIndex,
                    onTap: widget.onItemTapped,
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
                    border: Border(left: BorderSide(color: Color(0xFFE0E0E0))),
                  ),
                  child: isCalendar ? const RightCalendarSidebar() : const RightSidebar(),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}