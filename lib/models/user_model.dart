class UserModel {
  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  final int? id;
  final String name;
  final String email;
  final String password;
  final String role;

  factory UserModel.fromMap(Map<String, Object?> map) => UserModel(
    id: map['id'] as int?,
    name: map['name'] as String,
    email: map['email'] as String,
    password: map['password'] as String,
    role: map['role'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
    'role': role,
  };
}
