import 'package:flutter/material.dart';
import '../../models/task.dart';
import 'package:intl/intl.dart';

class UpcomingTaskTile extends StatelessWidget {
  final Task task;

  const UpcomingTaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final dateString = DateFormat('dd.MM.yyyy').format(task.dueDate);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Projekt: ${task.project.title}'),
        trailing: Text(dateString, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }
}