
enum UserRole { admin, student }

class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final bool isActive;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.role = UserRole.student,
    this.isActive = true,
  });

  UserModel copyWith({
    int? id,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name,
      email: email,
      password: password,
      role: role,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role.name,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] == null ? null : int.tryParse(map['id'].toString()),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      role: map['role']?.toString() == 'admin'
          ? UserRole.admin
          : UserRole.student,
      isActive: map['is_active'] == null
          ? true
          : map['is_active'].toString() == '1' ||
          map['is_active'].toString().toLowerCase() == 'true',
    );
  }
}
