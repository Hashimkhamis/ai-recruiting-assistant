import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'task_model.dart';
import 'task_detailview.dart';


class TaskView extends StatefulWidget {
  @override
  _TaskViewState createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  final List<Task> _tasks = [
    Task(
      name: 'Design Landing Page',
      project: 'Website Redesign',
      description: 'Create a modern landing page layout.',
      completed: false,
      progress: 0.5,
      dueDate: DateTime.now().add(Duration(days: 3)),
    ),
    Task(
      name: 'Finalize Report',
      project: 'Q2 Analysis',
      description: 'Create a modern analysis page layout.',
      completed: true,
      progress: 1.0,
      dueDate: DateTime.now().subtract(Duration(days: 1)),
    ),
    Task(
      name: 'Create Demo Video',
      project: 'Marketing',
      description: 'Create a modern marketing page layout.',
      completed: false,
      progress: 0.25,
      dueDate: DateTime.now().add(Duration(days: 7)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tasks')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          final statusText = task.completed ? 'Completed' : 'In Progress';
          final statusColor = task.completed ? Colors.green : Colors.orange;
          final formattedDate = DateFormat('dd.MM.yyyy').format(task.dueDate);

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TaskDetailView(task: task),
                ),
              );
            },
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(task.project, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          statusText,
                          style: TextStyle(color: statusColor, fontWeight: FontWeight.w500),
                        ),
                        Text('${(task.progress * 100).toStringAsFixed(0)}%'),
                      ],
                    ),
                    SizedBox(height: 6),
                    LinearProgressIndicator(value: task.progress, color: statusColor, backgroundColor: Colors.grey[200]),
                    SizedBox(height: 8),
                    Text('Due: $formattedDate', style: TextStyle(color: Colors.grey[700])),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
