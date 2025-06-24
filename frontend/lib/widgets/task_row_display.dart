import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/task.dart';
import '../core/components/status_chip.dart';
import 'task_detail_modal.dart';

class TaskRowDisplay extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final bool isHovered;
  final String? token;
  final VoidCallback? onTaskUpdated;
  final VoidCallback? onTaskDeleted;

  const TaskRowDisplay({
    super.key,
    required this.task,
    required this.onTap,
    this.isHovered = false,
    this.token,
    this.onTaskUpdated,
    this.onTaskDeleted,
  });

  void _showTaskDetail(BuildContext context) {
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Authentifizierung erforderlich')),
      );
      return;
    }

    showTaskDetailModal(
      context,
      task: task,
      token: token!,
      onTaskUpdated: onTaskUpdated,
      onTaskDeleted: onTaskDeleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _showTaskDetail(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isHovered 
                ? [Colors.blue.shade50, Colors.indigo.shade50] 
                : [Colors.white, Colors.grey.shade50],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 1,
                offset: const Offset(0, 1),
              ),
            ],
            border: Border.all(
              color: isHovered ? Colors.blue.shade200 : Colors.grey.shade100,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  StatusChip(status: task.status),
                  const SizedBox(width: 8),
                  const Icon(LucideIcons.chevronRight, size: 18, color: Colors.black54),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Project or Personal Task indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (task.project?.id == null || task.project?.id == -1) ? Colors.purple.shade50 : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          (task.project?.id == null || task.project?.id == -1) ? Icons.person : Icons.folder,
                          size: 12,
                                                      color: (task.project?.id == null || task.project?.id == -1) ? Colors.purple : Colors.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                          (task.project?.id == null || task.project?.id == -1) ? 'Personal' : task.project?.title ?? 'Unknown',
                          style: TextStyle(
                            fontSize: 12, 
                            color: (task.project?.id == null || task.project?.id == -1) ? Colors.purple : Colors.blue,
                          ),
                        ),
                      ],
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
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Comment button
                  GestureDetector(
                    onTap: () => _showTaskDetail(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.messageCircle,
                            size: 14,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${task.commentCount ?? 0}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Due: ${task.dueDate?.toLocal().toString().split(' ')[0] ?? 'No date'}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  )
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  task.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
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
        return 'Hoch';
      case 'MEDIUM':
        return 'Mittel';
      case 'LOW':
        return 'Niedrig';
      default:
        return priority;
    }
  }
} 