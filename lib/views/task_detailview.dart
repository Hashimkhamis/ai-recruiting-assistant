import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'task_model.dart';

class TaskDetailView extends StatefulWidget {
  final Task task;

  const TaskDetailView({Key? key, required this.task}) : super(key: key);

  @override
  State<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends State<TaskDetailView> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late bool _isEditing;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.task.name);
    _descriptionController = TextEditingController(text: widget.task.description);
    _isEditing = false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveChanges() {
    setState(() {
      widget.task.name = _nameController.text;
      widget.task.description = _descriptionController.text;
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd.MM.yyyy').format(widget.task.dueDate);

    return Scaffold(
      appBar: AppBar(title: Text('Task Details')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Projekt: ${widget.task.project}", style: TextStyle(fontSize: 16)),
                IconButton(
                  icon: Icon(_isEditing ? Icons.save : Icons.edit),
                  onPressed: _isEditing ? _saveChanges : _toggleEditing,
                )
              ],
            ),
            SizedBox(height: 8),
            _isEditing
                ? TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Task Name'),
            )
                : Text(
              widget.task.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 8),
            _isEditing
                ? TextField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: 'Description'),
              maxLines: 3,
            )
                : Text(
              widget.task.description,
              style: TextStyle(color: Colors.grey[700]),
            ),
            SizedBox(height: 24),
            Row(
              children: [
                Text("Progress: ${(widget.task.progress * 100).round()}%"),
                SizedBox(width: 12),
                Expanded(
                  child: LinearProgressIndicator(
                    value: widget.task.progress,
                    backgroundColor: Colors.grey[300],
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: widget.task.completed,
                  onChanged: (val) {
                    setState(() {
                      widget.task.completed = val ?? false;
                    });
                  },
                ),
                Text("Completed"),
              ],
            ),
            SizedBox(height: 16),
            Text("Due: $formattedDate", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
