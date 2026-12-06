
enum UserRole { admin, student }

class UserModel {
  final int? id;
  final String name;
  final String email;
  final UserRole role;
  final bool isActive;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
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
      role: role,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final activeValue = map['is_active'];

    return UserModel(
      id: map['id'] == null
          ? null
          : int.tryParse(map['id'].toString()),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      role: map['role']?.toString() == 'admin'
          ? UserRole.admin
          : UserRole.student,
      isActive: activeValue == null
          ? true
          : activeValue == 1 ||
          activeValue == true ||
          activeValue.toString() == '1' ||
          activeValue.toString().toLowerCase() == 'true',
    );
  }
}
