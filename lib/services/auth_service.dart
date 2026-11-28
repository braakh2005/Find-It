import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

/// Handles authentication and role-based login rules.
class AuthService {
  AuthService({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  UserModel? login({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty || password.isEmpty) {
      return null;
    }

    final user = _repository.login(normalizedEmail, password);

    // Account not found or incorrect password.
    if (user == null) {
      return null;
    }

    // Disabled accounts cannot log in.
    if (!user.isActive) {
      return null;
    }

    // Admin uses a predefined account.
    if (user.role == UserRole.admin) {
      return user;
    }

    // Students must use university email.
    if (user.role == UserRole.student && _isUniversityEmail(normalizedEmail)) {
      return user;
    }

    return null;
  }

  // --------------------------------------------------
  // REGISTER - STUDENTS ONLY
  // --------------------------------------------------

  UserModel? register({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty || cleanName.length < 2) {
      return null;
    }

    if (password.length < 6) {
      return null;
    }

    if (!_isUniversityEmail(cleanEmail)) {
      return null;
    }

    // The registration process creates Student accounts only.
    return _repository.register(
      name: cleanName,
      email: cleanEmail,
      password: password,
    );
  }

  // --------------------------------------------------
  // GET USER
  // --------------------------------------------------

  UserModel? getUserByEmail(String email) {
    return _repository.getUserByEmail(email.trim().toLowerCase());
  }

  // --------------------------------------------------
  // UNIVERSITY EMAIL VALIDATION
  // --------------------------------------------------

  bool _isUniversityEmail(String email) {
    return RegExp(r'^[^@\s]+@students\.riphah\.edu\.pk$').hasMatch(email);
  }
}
