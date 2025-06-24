import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/task.dart';
import '../core/components/status_chip.dart';

class TaskRowDisplay extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final bool isHovered;

  const TaskRowDisplay({
    super.key,
    required this.task,
    required this.onTap,
    this.isHovered = false,
  });

  @override
  Widget build(BuildContext context) {
    // Beschreibung kürzen
    String shortDescription = task.description.length > 25
        ? task.description.substring(0, 25) + '...'
        : task.description;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isHovered ? Colors.grey.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
                offset: const Offset(0, 1),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Zeile 1: Titel + Tags
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ProjectTag(title: task.project.title),
                  const SizedBox(width: 6),
                  _PriorityTag(priority: task.priority),
                  const SizedBox(width: 6),
                  StatusChip(status: task.status),
                ],
              ),
              const SizedBox(height: 4),
              // Zeile 2: Beschreibung + Owner
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
<<<<<<< HEAD
                      task.project?.title ?? 'Personal',
                      style: const TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getPriorityColor(task.priority?.toLegacyString() ?? 'LOW').withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getPriorityText(task.priority?.toLegacyString() ?? 'LOW'),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getPriorityColor(task.priority?.toLegacyString() ?? 'LOW'),
                        fontWeight: FontWeight.w600,
=======
                      shortDescription,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        overflow: TextOverflow.ellipsis,
>>>>>>> origin/lrbranch1habits
                      ),
                    ),
                  ),
                  if (task.owner != null) ...[
                    const SizedBox(width: 10),
                    Icon(Icons.person, size: 13, color: Colors.black38),
                    const SizedBox(width: 3),
                    Text(
                      task.owner!.fullName,
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ],
<<<<<<< HEAD
                  if (task.assignees.isNotEmpty) ...[
                    Icon(Icons.group, size: 16, color: Colors.black54),
                    const SizedBox(width: 4),
                    Text(
                      '${task.assignees.length} Bearbeiter',
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    'Due: ${task.dueDate?.toLocal().toString().split(' ')[0] ?? 'No due date'}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  )
=======
>>>>>>> origin/lrbranch1habits
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectTag extends StatelessWidget {
  final String title;
  const _ProjectTag({required this.title});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        title,
        style: const TextStyle(fontSize: 11, color: Colors.blue),
      ),
    );
  }
}

class _PriorityTag extends StatelessWidget {
  final String priority;
  const _PriorityTag({required this.priority});
  @override
  Widget build(BuildContext context) {
    final color = _getPriorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getPriorityText(priority),
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Color _getPriorityColor(String priority) {
  switch (priority.toUpperCase()) {
    case 'HIGH':
      return Colors.red;
    case 'MEDIUM':
      return Colors.orange;
    case 'LOW':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

String _getPriorityText(String priority) {
  switch (priority.toUpperCase()) {
    case 'HIGH':
      return 'Dringend';
    case 'MEDIUM':
      return 'Wichtig';
    case 'LOW':
      return 'Nicht dringend';
    default:
      return priority;
  }
} 