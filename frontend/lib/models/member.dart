class Member {
  final int? id;
  final int userId;
  final int projectId;
  final String vorname;
  final String nachname;  
  final String email;
  final String role; // "OWNER" or "MEMBER"

  Member({
    this.id,
    required this.userId,
    required this.projectId,
    required this.vorname,
    required this.nachname,
    required this.email,
    required this.role,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'],
      userId: json['userId'],
      projectId: json['projectId'],
      vorname: json['vorname'] ?? '',
      nachname: json['nachname'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'MEMBER',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'projectId': projectId,
      'vorname': vorname,
      'nachname': nachname,
      'email': email,
      'role': role,
    };
  }

  String get fullName => '$vorname $nachname';
  bool get isOwner => role == 'OWNER';
  bool get isMember => role == 'MEMBER';
} 