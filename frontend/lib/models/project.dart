class Project {
  final int? id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;

  Project({
    this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      title: json['title'] ?? 'Ohne Titel',
      description: json['description'] ?? '',
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime(2000),
      endDate: DateTime.tryParse(json['endDate'] ?? '') ?? DateTime(2000),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }
}
