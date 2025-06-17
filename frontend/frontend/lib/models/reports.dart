

class Report {
  final int id;
  final String title;
  final String? reportString;
  final String? content;
  final DateTime? createdAt;
  final DateTime? createdAtDate;
  final DateTime? usedPoint;
  final int? projectId;

  Report({
    required this.id,
    required this.title,
    this.reportString,
    this.content,
    this.createdAt,
    this.createdAtDate,
    this.usedPoint,
    this.projectId,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      title: json['title'],
      reportString: json['reportString'],
      content: json['content'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      createdAtDate: json['created_at_date'] != null ? DateTime.parse(json['created_at_date']) : null,
      usedPoint: json['used_point'] != null ? DateTime.parse(json['used_point']) : null,
      projectId: json['report_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'reportString': reportString,
      'content': content,
      'created_at': createdAt?.toIso8601String(),
      'created_at_date': createdAtDate?.toIso8601String(),
      'used_point': usedPoint?.toIso8601String(),
      'report_id': projectId,
    };
  }

  String get createdAtFormatted {
    if (createdAt == null) return '';
    return '${createdAt!.day}.${createdAt!.month}.${createdAt!.year}';
  }
}