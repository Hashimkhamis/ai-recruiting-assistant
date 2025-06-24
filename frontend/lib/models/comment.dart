class Comment {
  final int? id;
  final String content;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int taskId;
  final String? taskTitle;
  final int authorId;
  final String authorName;
  final String? authorEmail;
  final bool isEdited;
  final bool canEdit;
  final bool canDelete;
  final bool isRecent;

  Comment({
    this.id,
    required this.content,
    this.createdAt,
    this.updatedAt,
    required this.taskId,
    this.taskTitle,
    required this.authorId,
    required this.authorName,
    this.authorEmail,
    this.isEdited = false,
    this.canEdit = false,
    this.canDelete = false,
    this.isRecent = false,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
      taskId: json['taskId'] ?? 0,
      taskTitle: json['taskTitle'],
      authorId: json['authorId'] ?? 0,
      authorName: json['authorName'] ?? 'Unknown',
      authorEmail: json['authorEmail'],
      isEdited: json['isEdited'] ?? false,
      canEdit: json['canEdit'] ?? false,
      canDelete: json['canDelete'] ?? false,
      isRecent: json['isRecent'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'taskId': taskId,
      'taskTitle': taskTitle,
      'authorId': authorId,
      'authorName': authorName,
      'authorEmail': authorEmail,
      'isEdited': isEdited,
      'canEdit': canEdit,
      'canDelete': canDelete,
      'isRecent': isRecent,
    };
  }

  // Helper method to get formatted creation time
  String getFormattedCreatedAt() {
    if (createdAt == null) return '';
    final now = DateTime.now();
    final difference = now.difference(createdAt!);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
    }
  }

  // Copy method for updates
  Comment copyWith({
    int? id,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? taskId,
    String? taskTitle,
    int? authorId,
    String? authorName,
    String? authorEmail,
    bool? isEdited,
    bool? canEdit,
    bool? canDelete,
    bool? isRecent,
  }) {
    return Comment(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      taskId: taskId ?? this.taskId,
      taskTitle: taskTitle ?? this.taskTitle,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorEmail: authorEmail ?? this.authorEmail,
      isEdited: isEdited ?? this.isEdited,
      canEdit: canEdit ?? this.canEdit,
      canDelete: canDelete ?? this.canDelete,
      isRecent: isRecent ?? this.isRecent,
    );
  }
} 