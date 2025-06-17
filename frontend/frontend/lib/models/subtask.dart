class Subtask {
  final int? id;
  String title;
  String description;
  String status;

  Subtask({
    this.id,
    required this.title,
    required this.description,
    required this.status,
  });

  factory Subtask.fromJson(Map<String, dynamic> json) {
    return Subtask(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'TODO',
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'title': title,
      'description': description,
      'status': status,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  Subtask copyWith({
    int? id,
    String? title,
    String? description,
    String? status,
  }) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }
}