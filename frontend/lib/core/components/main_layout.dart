import 'package:flutter/material.dart';
import '../../widgets/add_project_dialog.dart';
import '../../views/calendar_view.dart';
import 'left_sidebar.dart';
import 'right_sidebar.dart';
import 'package:frontend/core/components/right_sidebar_calendar.dart';
import 'ui_constants.dart';
import '../config/responsive_config.dart';
import '../../views/project_view.dart';
import '../../models/project.dart';
import '../../services/project_service.dart';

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

    // Projekte laden wenn Token vorhanden
    if (widget.token != null) {
      _loadProjects();
    }
  }

  Future<void> _loadProjects() async {
    try {
      final projects = await ProjectService(widget.token!).fetchProjects();
      if (mounted) {
        setState(() {
          _projects = projects;
          // Initial alle Projekte auswählen (nur nicht-null IDs)
          _selectedProjectIds = projects
              .where((p) => p.id != null)
              .map((p) => p.id!)
              .toSet();
        });
      }
    } catch (e) {
      debugPrint('Fehler beim Laden der Projekte: $e');
    }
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
      // Nach Erstellen: Projekte neu laden
      await _loadProjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCalendar = widget.currentPath.startsWith('/calendar');
    final isMobile   = ResponsiveConfig.isMobile(context);

    // FAB-Callback an ProjectView injizieren ODER Filter an CalendarScreen
    Widget child = widget.child;
    if (widget.child is ProjectView) {
      child = ProjectView(
        token: (widget.child as ProjectView).token,
        showFab: _setShowProjectFab,
      );
    } else if (widget.child is CalendarScreen) {
      // CalendarScreen mit Filtern versorgen
      child = CalendarScreen(
        token: widget.token!,
        selectedProjectIds: _selectedProjectIds,
        selectedStatuses: _selectedStatuses,
        selectedPriorities: _selectedPriorities,
        showGoogle: _showGoogle,
        projects: _projects,
        onShowGoogleChanged: (value) => setState(() => _showGoogle = value),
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
          backgroundColor: Theme.of(context).primaryColor,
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
        // Linke Sidebar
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
        Expanded(
          child: Stack(
            children: [
              Container(
                color: UIConstants.backgroundDefault,
                child: child,
              ),
              // FAB für Desktop
              if (_showProjectFab)
                Positioned(
                  right: 24,
                  bottom: 24,
                  child: FloatingActionButton.extended(
                    onPressed: _openAddProjectDialog,
                    backgroundColor: Theme.of(context).primaryColor,
                    icon: const Icon(Icons.add),
                    label: const Text('Neues Projekt'),
                  ),
                ),
            ],
          ),
        ),

        // Rechte Sidebar
        Container(
          width: 280,
          decoration: const BoxDecoration(
            color: UIConstants.backgroundSidebar,
            border: Border(left: BorderSide(color: Color(0xFFE0E0E0))),
          ),
          child: Column(
            children: [
              // Header mit etwas Abstand
              if (isCalendar)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.filter_list,
                        size: 20,
                        color: Colors.grey[700],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Kalender Filter',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
              // Scrollbarer Inhalt
              Expanded(
                child: SingleChildScrollView(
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
              ),
            ],
          ),
        ),
      ]),
    );
  }
}