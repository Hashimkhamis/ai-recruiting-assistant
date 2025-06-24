import 'package:flutter/material.dart';
import '../../models/task.dart';
import 'package:intl/intl.dart';
import '../core/components/ui_constants.dart';

class UpcomingTaskTile extends StatelessWidget {
  final Task task;

  const UpcomingTaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final dateString = DateFormat('dd.MM.yyyy').format(task.dueDate ?? DateTime.now());

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: UIConstants.backgroundCard,
        borderRadius: BorderRadius.circular(UIConstants.borderRadius),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        title: Text(
          task.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('Projekt: ${task.project?.title ?? 'Personal'}'),
        trailing: Text(
          dateString,
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}