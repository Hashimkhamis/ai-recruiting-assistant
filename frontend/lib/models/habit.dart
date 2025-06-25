class Habit {
  final int id;
  final String title;
  final String description;
  final int xp;
  final int streak;
  final String frequency; // "daily" or "weekly"
  final List<DateTime> completionDates;
  final bool active;

  Habit({
    required this.id, 
    required this.title, 
    required this.description, 
    required this.xp, 
    required this.streak,
    required this.frequency,
    required this.completionDates,
    required this.active,
  });

  factory Habit.fromJson(Map<String, dynamic> json) {
    List<DateTime> dates = [];
    if (json['completionDates'] != null) {
      dates = (json['completionDates'] as List)
          .map((dateStr) => DateTime.parse(dateStr))
          .toList();
    }

    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      xp: json['xp'] ?? 0,
      streak: json['streak'] ?? 0,
      frequency: json['frequency'] ?? 'daily',
      completionDates: dates,
      active: json['active'] ?? true,
    );
  }
}