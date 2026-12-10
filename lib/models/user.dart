class User {
  final int? id;
  final String name;
  final String email;
  final String role;
  final String createdAt;

  const User({
    this.id,
    required this.name,
    required this.email,
    this.role = 'user',
    required this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'created_at': createdAt,
    };
  }

  bool get isAdmin => role == 'admin';
}
