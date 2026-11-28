import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

/// Applies authentication rules before accessing the repository.
class AuthService {
  AuthService({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  UserModel? login({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) return null;
    if (!_isUniversityEmail(normalizedEmail)) return null;
    return _repository.login(normalizedEmail, password);
  }

  UserModel? register({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty ||
        password.length < 6 ||
        !_isUniversityEmail(cleanEmail)) {
      return null;
    }

    return _repository.register(
      name: cleanName,
      email: cleanEmail,
      password: password,
    );
  }

  UserModel? getUserByEmail(String email) =>
      _repository.getUserByEmail(email.trim().toLowerCase());

  bool _isUniversityEmail(String email) =>
      RegExp(r'^[^@\s]+@students\.riphah\.edu\.pk$').hasMatch(email);
}
