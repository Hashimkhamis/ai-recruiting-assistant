import 'package:flutter/material.dart';
import '../../widgets/add_project_dialog.dart';
import 'left_sidebar.dart';
import 'right_sidebar.dart';
import 'right_sidebar_calendar.dart';
import 'ui_constants.dart';
import '../config/responsive_config.dart';
import '../../views/project_view.dart';
import '../../models/project.dart';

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

  // Kalender-Filter-State
  List<Project>   _projects            = [];
  Set<int>        _selectedProjectIds  = {};
  Set<String>     _allStatuses         = {'TODO', 'IN_PROGRESS', 'DONE'};
  Set<String>     _selectedStatuses    = {};
  Set<String>     _allPriorities       = {'LOW', 'MEDIUM', 'HIGH'};
  Set<String>     _selectedPriorities  = {};
  bool            _showGoogle          = false;

  @override
  void initState() {
    super.initState();
    // initial alle Status/Prioritäten ausgewählt
    _selectedStatuses   = Set.from(_allStatuses);
    _selectedPriorities = Set.from(_allPriorities);
    // TODO: Hier evtl. Projekte vom Server laden und _projects füllen
  }

  void _setShowProjectFab(bool show) {
    if (mounted) setState(() => _showProjectFab = show);
  }

  void _openAddProjectDialog() async {
    if (widget.token == null) return;
    final created = await showDialog<Project>(
      context: context,
      builder: (_) => AddProjectDialog(token: widget.token!),
    );
    if (created != null) {
      // nach Erstellen: evtl. Projekte neu laden und Filter updaten
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCalendar = widget.currentPath.startsWith('/calendar');
    final isMobile   = ResponsiveConfig.isMobile(context);

    // FAB-Callback an ProjectView injizieren
    Widget child = widget.child;
    if (widget.child is ProjectView) {
      child = ProjectView(
        token: (widget.child as ProjectView).token,
        showFab: _setShowProjectFab,
      );
    }

    // === MOBILE ===
    if (isMobile) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Projektplaner'),
          backgroundColor: UIConstants.backgroundSidebar,
          elevation: 0,
          actions: [
            Builder(builder: (c) => IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () => Scaffold.of(c).openEndDrawer(),
            )),
          ],
        ),
        floatingActionButton: _showProjectFab
            ? FloatingActionButton(
          onPressed: _openAddProjectDialog,
          child: const Icon(Icons.add),
        )
            : null,
        body: child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: widget.selectedIndex,
          onTap: widget.onItemTapped,
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Projekte'),
            BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Habits'),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Kalender'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Reports'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Einstellungen'),
          ],
        ),
        endDrawer: Drawer(
          child: isCalendar
              ? RightSidebarCalendar(
            projects: _projects,
            selectedProjectIds: _selectedProjectIds,
            onProjectFilterChanged: (ids) => setState(() => _selectedProjectIds = ids),
            allStatuses: _allStatuses,
            selectedStatuses: _selectedStatuses,
            onStatusFilterChanged: (s) => setState(() => _selectedStatuses = s),
            allPriorities: _allPriorities,
            selectedPriorities: _selectedPriorities,
            onPriorityFilterChanged: (p) => setState(() => _selectedPriorities = p),
            showGoogle: _showGoogle,
            onShowGoogleChanged: (v) => setState(() => _showGoogle = v),
          )
              : const RightSidebar(),
        ),
      );
    }

    // === DESKTOP / TABLET ===
    return Scaffold(
      body: Row(children: [
        // linke Sidebar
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

        // Hauptbereich
        Expanded(child: Container(color: UIConstants.backgroundDefault, child: child)),

        // rechte Kalender-Sidebar (immer oben ausgerichtet)
        Container(
          width: 280,
          decoration: const BoxDecoration(
            color: UIConstants.backgroundSidebar,
            border: Border(left: BorderSide(color: Color(0xFFE0E0E0))),
          ),
          alignment: Alignment.topCenter,    // zwingt Top-Alignment
          padding: const EdgeInsets.only(top: 16),
          child: isCalendar
              ? RightSidebarCalendar(
            projects: _projects,
            selectedProjectIds: _selectedProjectIds,
            onProjectFilterChanged: (ids) => setState(() => _selectedProjectIds = ids),
            allStatuses: _allStatuses,
            selectedStatuses: _selectedStatuses,
            onStatusFilterChanged: (s) => setState(() => _selectedStatuses = s),
            allPriorities: _allPriorities,
            selectedPriorities: _selectedPriorities,
            onPriorityFilterChanged: (p) => setState(() => _selectedPriorities = p),
            showGoogle: _showGoogle,
            onShowGoogleChanged: (v) => setState(() => _showGoogle = v),
          )
              : const RightSidebar(),
        ),
      ]),
    );
  }
}