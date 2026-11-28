enum UserRole { admin, student }

class UserModel {
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final bool isActive;

  const UserModel({
    required this.name,
    required this.email,
    required this.password,
    this.role = UserRole.student,
    this.isActive = true,
  });
  UserModel copyWith({bool? isActive}) {
    return UserModel(
      name: name,
      email: email,
      password: password,
      role: role,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'role': role.name,
      'isActive': isActive,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      role: map['role'] == 'admin' ? UserRole.admin : UserRole.student,
      isActive: map['isActive'] != false,
    );
  }
}
