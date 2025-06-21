class User {
  final int? id;
  final String vorname;
  final String nachname;
  final String email;

  User({
    this.id,
    required this.vorname,
    required this.nachname,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      vorname: json['vorname'] ?? '',
      nachname: json['nachname'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'vorname': vorname,
      'nachname': nachname,
      'email': email,
    };
  }

  String get fullName => '$vorname $nachname';
} 