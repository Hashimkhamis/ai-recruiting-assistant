import 'package:flutter/material.dart';
import '../../models/task.dart';
import 'priority_task_card.dart';

class PriorityTaskList extends StatelessWidget {
  final List<Task> tasks;

  const PriorityTaskList({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Text('Keine wichtigen Aufgaben');
    }

    return GridView.builder(
      itemCount: tasks.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 Karten nebeneinander
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
      ),
      itemBuilder: (context, index) {
        return PriorityTaskCard(task: tasks[index]);
      },
    );
  }
}