import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Connects authentication screens with the authentication service.
class AuthController {
  AuthController({AuthService? service}) : _service = service ?? AuthService();

  final AuthService _service;

  UserModel? login({required String email, required String password}) =>
      _service.login(email: email, password: password);

  UserModel? register({
    required String name,
    required String email,
    required String password,
  }) => _service.register(name: name, email: email, password: password);

  UserModel? getUserByEmail(String email) => _service.getUserByEmail(email);
}
