
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthRepository {
  // LOGIN
  Future<UserModel?> login(String email, String password) async {
    try {
      final response = await ApiService.post(
        '/auth/login',
        {
          'email': email.trim().toLowerCase(),
          'password': password,
        },
      );

      if (response['success'] != true) {
        return null;
      }

      final userData = response['user'];

      if (userData == null || userData is! Map<String, dynamic>) {
        return null;
      }

      return UserModel.fromMap(userData);
    } catch (e) {
      debugPrint('Login API Error: $e');
      return null;
    }
  }

  // REGISTER
  Future<UserModel?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiService.post(
        '/auth/register',
        {
          'name': name.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
        },
      );

      if (response['success'] != true) {
        return null;
      }

      final userData = response['user'];

      if (userData == null || userData is! Map<String, dynamic>) {
        return null;
      }

      return UserModel.fromMap(userData);
    } catch (e) {
      debugPrint('Register API Error: $e');
      return null;
    }
  }

  // GET USER
  // This endpoint will be added to the backend later.
  Future<UserModel?> getUserByEmail(String email) async {
    return null;
  }
}
