import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/task.dart';
import '../core/components/ui_constants.dart';

class PriorityTaskCard extends StatelessWidget {
  final Task task;

  const PriorityTaskCard({super.key, required this.task});

  Color getPriorityColor(String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return Colors.redAccent;
      case 'MEDIUM':
        return Colors.amber;
      case 'LOW':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = getPriorityColor(task.priority?.toLegacyString() ?? 'LOW');
    final formattedDate = DateFormat.yMMMMd('de_DE').format(task.dueDate ?? DateTime.now());

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(UIConstants.borderRadius),
        side: const BorderSide(color: Colors.grey, width: 0.5),
      ),
      elevation: 0,
      color: UIConstants.backgroundCard,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: priorityColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${task.priority?.displayName ?? 'Low'} Priority',
                    style: TextStyle(
                      color: priorityColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Projekt: ${task.project?.title ?? 'Personal'}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: task.status == 'DONE'
                  ? 1.0
                  : task.status == 'IN_PROGRESS'
                  ? 0.5
                  : 0.0,
              color: Colors.green,
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 4),
            Text(
              task.status == 'DONE'
                  ? '100% abgeschlossen'
                  : task.status == 'IN_PROGRESS'
                  ? '50% abgeschlossen'
                  : 'Noch nicht gestartet',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Fällig: $formattedDate',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    backgroundColor: Colors.grey.shade200,
                  ),
                  child: const Text(
                    'Research',
                    style: TextStyle(color: Colors.black),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}