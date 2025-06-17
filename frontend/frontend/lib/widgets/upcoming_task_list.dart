import 'package:flutter/material.dart';
import '../../models/task.dart';
import 'upcoming_task_tile.dart';

class UpcomingTaskList extends StatelessWidget {
  final List<Task> tasks;

  const UpcomingTaskList({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Text('Keine anstehenden Aufgaben');
    }

    return Column(
      children: tasks.map((task) => UpcomingTaskTile(task: task)).toList(),
    );
  }
}