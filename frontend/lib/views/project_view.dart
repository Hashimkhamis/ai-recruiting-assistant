import 'package:flutter/material.dart';
import '../../models/project.dart';
import '../../services/project_service.dart';
import '../../widgets/add_project_dialog.dart';
import '../../widgets/project_card.dart';
import 'package:go_router/go_router.dart';
import '../core/components/ui_constants.dart';
import '../core/config/responsive_config.dart';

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
  late Future<List<Project>> _projects;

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
    // Hide FAB when leaving the view, if the callback is provided
    if (widget.showFab != null) {
      widget.showFab!(false);
    }
    super.dispose();
  }

  void _loadProjects() {
    setState(() {
      _projects = _projectService.fetchProjects();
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

  @override
  Widget build(BuildContext context) {
    final bool isMobile = ResponsiveConfig.isMobile(context);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Projekte',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              if (!isMobile)
                ElevatedButton.icon(
                  onPressed: _openAddDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Neues Projekt'),
                )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<List<Project>>(
              future: _projects,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Fehler: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Keine Projekte vorhanden"));
                } else {
                  final projects = snapshot.data!;
                  print('Projects length: ${projects.length}'); // Debug-Ausgabe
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
    );
  }
}
