import 'package:flutter/material.dart';
import '../../models/project.dart';
import '../../services/project_service.dart';
import '../../widgets/add_project_dialog.dart';
import '../../widgets/project_card.dart';
import 'package:go_router/go_router.dart';
import '../core/components/ui_constants.dart';
import '../core/config/responsive_config.dart';
import '../widgets/edit_project_dialog.dart';

class ProjectView extends StatefulWidget {
  final String token;
  // Callback is now optional
  final void Function(bool)? showFab;
  final ProjectService? projectService;

  const ProjectView({super.key, required this.token, this.showFab, this.projectService});

  @override
  State<ProjectView> createState() => _ProjectViewState();
}

class _ProjectViewState extends State<ProjectView> {
  late final ProjectService _projectService;
  late Future<List<Project>> _projectsFuture;
  List<Project> _allProjects = [];
  List<Project> _filteredProjects = [];

  // Filter-States
  List<String> _selectedStages = [];
  // Suchleiste
  bool _searchBarVisible = false;
  String _searchText = '';
  final TextEditingController _searchController = TextEditingController();
  // Filter-UI auf-/zuklappbar
  bool _filterVisible = false;
  // Fest definierte Stages/Status
  final List<String> _allStages = [
    'Active', 'Archived', 'Completed'
  ];
  final Map<String, String> _labelToBackend = {
    'Active': 'ACTIVE',
    'Archived': 'ARCHIVED',
    'Completed': 'COMPLETED',
  };

  DateTime? _dueDateStart;
  DateTime? _dueDateEnd;

  @override
  void initState() {
    super.initState();
    _projectService = widget.projectService ?? ProjectService(widget.token);
    _loadProjects();
    // Show FAB when entering the view, if the callback is provided
    if (widget.showFab != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.showFab!(true));
    }
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    // Hide FAB when leaving the view, if the callback is provided
    if (widget.showFab != null) {
      widget.showFab!(false);
    }
    super.dispose();
  }

  void _loadProjects() {
    setState(() {
      _projectsFuture = _projectService.fetchProjects().then((projects) {
        _allProjects = projects;
        _filteredProjects = List.from(_allProjects);
        return projects;
      });
    });
  }

  void _applyFilter() {
    setState(() {
      _filteredProjects = _allProjects.where((p) {
        final stageMatch = _selectedStages.isEmpty ||
          _selectedStages.map((label) => _labelToBackend[label]).contains(p.status);
        final searchMatch = _searchText.isEmpty || p.title.toLowerCase().contains(_searchText.toLowerCase());
        final dueStartMatch = _dueDateStart == null || p.endDate.isAfter(_dueDateStart!.subtract(const Duration(days: 1)));
        final dueEndMatch = _dueDateEnd == null || p.endDate.isBefore(_dueDateEnd!.add(const Duration(days: 1)));
        return stageMatch && searchMatch && dueStartMatch && dueEndMatch;
      }).toList();
    });
  }

  void _resetFilter() {
    setState(() {
      _selectedStages.clear();
      _dueDateStart = null;
      _dueDateEnd = null;
      _searchText = '';
      _searchController.clear();
      _filteredProjects = List.from(_allProjects);
    });
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<Project>(
      context: context,
      builder: (_) => AddProjectDialog(token: widget.token),
    );

    if (created != null) {
      _loadProjects();
    }
  }

  void _openEditDialog(Project project) async {
    final updated = await showDialog<Project>(
      context: context,
      builder: (_) => EditProjectDialog(token: widget.token, project: project),
    );
    if (updated != null) {
      _loadProjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = ResponsiveConfig.isMobile(context);

    return Material(
      child: Scaffold(
        backgroundColor: UIConstants.backgroundDefault,
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Projects',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.filter_list),
                        tooltip: _filterVisible ? 'Hide filter' : 'Show filter',
                        onPressed: () {
                          setState(() {
                            _filterVisible = !_filterVisible;
                          });
                        },
                      ),
                      if (!isMobile)
                        ElevatedButton.icon(
                          onPressed: _openAddDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('New Project'),
                        ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search project',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchText = value;
                      _applyFilter();
                    });
                  },
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 200),
                crossFadeState: _filterVisible ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                firstChild: Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status-Filter als horizontale Checkbox-Liste
                        Wrap(
                          spacing: 16,
                          children: _allStages.map((stage) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _selectedStages.contains(stage),
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selectedStages.add(stage);
                                    } else {
                                      _selectedStages.remove(stage);
                                    }
                                    _applyFilter();
                                  });
                                },
                              ),
                              Text(stage),
                            ],
                          )).toList(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _dueDateStart ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _dueDateStart = picked;
                                      _applyFilter();
                                    });
                                  }
                                },
                                child: Text(_dueDateStart == null ? 'From date' : 'From: ${_dueDateStart!.toLocal().toString().split(' ')[0]}'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _dueDateEnd ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _dueDateEnd = picked;
                                      _applyFilter();
                                    });
                                  }
                                },
                                child: Text(_dueDateEnd == null ? 'To date' : 'To: ${_dueDateEnd!.toLocal().toString().split(' ')[0]}'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: _resetFilter,
                              child: const Text('Reset filter'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),
              Expanded(
                child: FutureBuilder<List<Project>>(
                  future: _projectsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text("No projects available"));
                    } else {
                      // Initialisiere Filterliste, falls noch nicht geschehen
                      if (_allProjects.isEmpty) {
                        _allProjects = snapshot.data!;
                        _filteredProjects = List.from(_allProjects);
                      }
                      final projects = _filteredProjects;
                      if (isMobile) {
                        return ListView.builder(
                          itemCount: projects.length,
                          itemBuilder: (context, index) {
                            final project = projects[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: ProjectCard(
                                project: project,
                                onTap: () => context.go('/projects/${project.id}'),
                                onEdit: () => _openEditDialog(project),
                              ),
                            );
                          },
                        );
                      } else {
                        return GridView.builder(
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 400,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.5,
                          ),
                          itemCount: projects.length,
                          itemBuilder: (context, index) {
                            final project = projects[index];
                            return ProjectCard(
                              project: project,
                              onTap: () => context.go('/projects/${project.id}'),
                              onEdit: () => _openEditDialog(project),
                            );
                          },
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
