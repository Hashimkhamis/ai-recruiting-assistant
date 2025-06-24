import 'package:flutter/material.dart';
import '../models/task.dart';
import '../core/components/status_chip.dart';
import '../core/components/ui_constants.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(UIConstants.borderRadius),
        side: const BorderSide(color: Colors.grey, width: 0.5),
      ),
      elevation: 0,
      color: UIConstants.backgroundCard,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  if (task.owner != null)
                    Row(
                      children: [
                        const Icon(Icons.person, size: 14, color: Colors.black54),
                        const SizedBox(width: 4),
                        Text('Owner: ${task.owner!.fullName}', style: TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  if (task.assignees.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.group, size: 14, color: Colors.black54),
                        const SizedBox(width: 4),
                        Text('Bearbeiter: ${task.assignees.map((a) => a.fullName).join(", ")}', style: TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      task.project?.title ?? 'No Project',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip(status: task.status),
                const SizedBox(height: 4),
                Text(
                  'Due: ${task.dueDate?.toLocal().toString().split(' ')[0] ?? 'No date'}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}