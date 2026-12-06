
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Connects authentication screens with the authentication service.
class AuthController {
  AuthController({AuthService? service})
      : _service = service ?? AuthService();

  final AuthService _service;

  Future<UserModel?> login({
    required String email,
    required String password,
  }) {
    return _service.login(
      email: email,
      password: password,
    );
  }

  Future<UserModel?> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _service.register(
      name: name,
      email: email,
      password: password,
    );
  }

  Future<UserModel?> getUserByEmail(String email) {
    return _service.getUserByEmail(email);
  }
}
