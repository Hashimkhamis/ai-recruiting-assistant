import 'package:flutter/material.dart';
import '../../models/project.dart';
import '../../services/project_service.dart';
import '../../widgets/add_project_dialog.dart';
import '../../widgets/project_card.dart';
import 'package:go_router/go_router.dart';
import '../core/components/ui_constants.dart';

class ProjectView extends StatefulWidget {
  final String token;

  const ProjectView({super.key, required this.token});

  @override
  State<ProjectView> createState() => _ProjectViewState();
}

class _ProjectViewState extends State<ProjectView> {
  late final ProjectService _projectService;
  late Future<List<Project>> _projects;

  @override
  void initState() {
    super.initState();
    _projectService = ProjectService(widget.token);
    _loadProjects();
  }

  void _loadProjects() {
    _projects = _projectService.fetchProjects();
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<Project>(
      context: context,
      builder: (_) => AddProjectDialog(token: widget.token),
    );

    if (created != null) {
      setState(() {
        _loadProjects();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UIConstants.backgroundDefault,
      appBar: AppBar(
        title: const Text('Projekte'),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Neues Projekt hinzufügen',
            onPressed: _openAddDialog,
          ),
        ],
      ),
      body: FutureBuilder<List<Project>>(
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
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: projects
                    .map(
                      (project) => ProjectCard(
                    project: project,
                    onTap: () => context.go('/projects/${project.id}'),
                  ),
                )
                    .toList(),
              ),
            );
          }
        },
      ),
    );
  }
}
