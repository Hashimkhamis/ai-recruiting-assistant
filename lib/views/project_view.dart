import 'package:flutter/material.dart';
import 'project_detailview.dart';

class Project {
  final String name;
  final DateTime startDate;
  final DateTime endDate;

  Project({
    required this.name,
    required this.startDate,
    required this.endDate,
  });
}

class ProjectView extends StatefulWidget {
  @override
  _ProjectViewState createState() => _ProjectViewState();
}

class _ProjectViewState extends State<ProjectView> {
  List<Project> _projects = [];

  void _addProject(Project project) {
    setState(() {
      _projects.add(project);
    });
  }

  Future<void> _showNewProjectDialog() async {
    final newProject = await showDialog<Project>(
      context: context,
      builder: (context) => NewProjectDialog(),
    );

    if (newProject != null) {
      _addProject(newProject);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Projects'),
        backgroundColor: Colors.deepPurple,
        actions: [
          TextButton.icon(
            onPressed: _showNewProjectDialog,
            icon: Icon(Icons.add, color: Colors.white),
            label: Text('New Project', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: _projects.isEmpty
          ? Center(child: Text('No projects yet.'))
          : ListView.builder(
        itemCount: _projects.length,
        itemBuilder: (context, index) {
          final project = _projects[index];
          return ListTile(
            title: Text(project.name),
            subtitle: Text(
                'Start: ${project.startDate.toLocal().toString().split(' ')[0]}  •  End: ${project.endDate.toLocal().toString().split(' ')[0]}'),
            trailing: Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ProjectDetailView(project: project),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class NewProjectDialog extends StatefulWidget {
  @override
  _NewProjectDialogState createState() => _NewProjectDialogState();
}

class _NewProjectDialogState extends State<NewProjectDialog> {
  final TextEditingController _nameController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Create New Project'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Project Name'),
              maxLength: null, // kein Limit
              maxLines: 1,
              autofocus: true,
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(_startDate == null
                      ? 'Start Date'
                      : 'Start: ${_startDate!.toLocal()}'.split(' ')[0]),
                ),
                TextButton(
                  onPressed: _pickStartDate,
                  child: Text('Select'),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(_endDate == null
                      ? 'End Date'
                      : 'End: ${_endDate!.toLocal()}'.split(' ')[0]),
                ),
                TextButton(
                  onPressed: _pickEndDate,
                  child: Text('Select'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: Text('Create'),
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isNotEmpty && _startDate != null && _endDate != null) {
              final newProject = Project(
                name: name,
                startDate: _startDate!,
                endDate: _endDate!,
              );
              Navigator.of(context).pop(newProject);
            }
          },
        ),
      ],
    );
  }
}
