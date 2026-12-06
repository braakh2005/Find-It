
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

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty || password.isEmpty) {
      return null;
    }

    final user = await _repository.login(
      normalizedEmail,
      password,
    );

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
    if (user.role == UserRole.student &&
        _isUniversityEmail(normalizedEmail)) {
      return user;
    }

    return null;
  }

  // --------------------------------------------------
  // REGISTER - STUDENTS ONLY
  // --------------------------------------------------

  Future<UserModel?> register({
    required String name,
    required String email,
    required String password,
  }) async {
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
    return await _repository.register(
      name: cleanName,
      email: cleanEmail,
      password: password,
    );
  }

  // --------------------------------------------------
  // GET USER
  // --------------------------------------------------

  Future<UserModel?> getUserByEmail(String email) async {
    return await _repository.getUserByEmail(
      email.trim().toLowerCase(),
    );
  }

  // --------------------------------------------------
  // UNIVERSITY EMAIL VALIDATION
  // --------------------------------------------------

  bool _isUniversityEmail(String email) {
    return RegExp(
      r'^[^@\s]+@students\.riphah\.edu\.pk$',
    ).hasMatch(email);
  }
}
