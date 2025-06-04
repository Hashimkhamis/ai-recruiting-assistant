class Habit {
  final int id;
  final String title;
  final String description;
  final int xp;
  final int streak;

  Habit({required this.id, required this.title, required this.description, required this.xp, required this.streak});

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      xp: json['xp'],
      streak: json['streak'],
    );
  }
}