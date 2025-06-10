// task_model.dart
class Task {
  String name;
  final String project;
  String description;
  bool completed;
  double progress;
  DateTime dueDate;

  Task({
    required this.name,
    required this.project,
    required this.description,
    required this.completed,
    required this.progress,
    required this.dueDate,
  });
}