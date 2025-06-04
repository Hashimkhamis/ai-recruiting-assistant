

import 'package:flutter/material.dart';
import '../../models/project.dart';

class ProjectTile extends StatelessWidget {
  final Project project;
  final VoidCallback? onTap;

  const ProjectTile({Key? key, required this.project, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: ListTile(
        title: Text(project.title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
            'Von ${project.startDate.toLocal().toString().split(' ')[0]} bis ${project.endDate.toLocal().toString().split(' ')[0]}'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}