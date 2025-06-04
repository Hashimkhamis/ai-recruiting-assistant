import 'package:flutter/material.dart';
import '../../models/project.dart';

class ProjectDetailView extends StatelessWidget {
  final Project project;

  const ProjectDetailView({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Beschreibung:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(project.description),
            const SizedBox(height: 16),
            Text('Zeitraum: ${project.startDate.toLocal()} – ${project.endDate.toLocal()}'),
            // TODO: Hier können Task-Widgets etc. ergänzt werden
          ],
        ),
      ),
    );
  }
}