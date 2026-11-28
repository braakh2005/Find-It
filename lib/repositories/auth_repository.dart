import '../data/mock_data.dart';
import '../models/user_model.dart';

/// Handles user data access. MockData remains the current data source.
class AuthRepository {
  UserModel? login(String email, String password) =>
      MockData.login(email, password);

  UserModel? register({
    required String name,
    required String email,
    required String password,
  }) => MockData.createAccount(
        name: name,
        email: email,
        password: password,
      );

  UserModel? getUserByEmail(String email) => MockData.getUserByEmail(email);
}
