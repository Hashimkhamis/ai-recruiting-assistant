import 'package:flutter/material.dart';
import '../models/project.dart';
import 'package:intl/intl.dart';
import '../core/components/ui_constants.dart';

class ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const ProjectCard({super.key, required this.project, this.onTap, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy');

    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.grey, width: 1),
        ),
        color: UIConstants.backgroundCard,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(UIConstants.padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    project.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Text(
                    'Von ${dateFormat.format(project.startDate)} bis ${dateFormat.format(project.endDate)}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            if (onEdit != null)
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  tooltip: 'Edit project',
                  onPressed: onEdit,
                ),
              ),
          ],
        ),
      ),
    );
  }
}