import 'package:flutter/foundation.dart';
import 'package:mysql_client/mysql_client.dart';
import '../db/database_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  // تسجيل الدخول باستخدام بيانات قاعدة البيانات
  Future<UserModel?> login(String email, String password) async {
    MySQLConnection? conn;

    try {
      conn = await DatabaseService.getConnection();

      final result = await conn.execute(
        '''
        SELECT *
        FROM users
        WHERE email = :email
        LIMIT 1
        ''',
        {'email': email.trim()},
      );

      if (result.rows.isEmpty) {
        return null;
      }

      final userData = Map<String, dynamic>.from(
        result.rows.first.assoc(),
      );

      final user = UserModel.fromMap(userData);

      // التحقق من كلمة المرور وحالة الحساب
      if (user.password != password || !user.isActive) {
        return null;
      }

      return user;
    } catch (e) {
      debugPrint('Login Error: $e');
      return null;
    } finally {
      await conn?.close();
    }
  }

  // إنشاء حساب جديد في قاعدة البيانات
  Future<UserModel?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    MySQLConnection? conn;

    try {
      conn = await DatabaseService.getConnection();

      // التأكد من عدم وجود البريد الإلكتروني مسبقًا
      final existingUser = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE email = :email
        LIMIT 1
        ''',
        {'email': email.trim()},
      );

      if (existingUser.rows.isNotEmpty) {
        return null;
      }

      // إضافة المستخدم الجديد
      await conn.execute(
        '''
        INSERT INTO users (name, email, password, role, is_active)
        VALUES (:name, :email, :password, 'student', 1)
        ''',
        {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
        },
      );

      // إرجاع بيانات المستخدم بعد التسجيل
      final result = await conn.execute(
        '''
        SELECT *
        FROM users
        WHERE email = :email
        LIMIT 1
        ''',
        {'email': email.trim()},
      );

      if (result.rows.isEmpty) {
        return null;
      }

      final userData = Map<String, dynamic>.from(
        result.rows.first.assoc(),
      );

      return UserModel.fromMap(userData);
    } catch (e) {
      debugPrint('Register Error: $e');
      return null;
    } finally {
      await conn?.close();
    }
  }

  // البحث عن مستخدم باستخدام البريد الإلكتروني
  Future<UserModel?> getUserByEmail(String email) async {
    MySQLConnection? conn;

    try {
      conn = await DatabaseService.getConnection();

      final result = await conn.execute(
        '''
        SELECT *
        FROM users
        WHERE email = :email
        LIMIT 1
        ''',
        {'email': email.trim()},
      );

      if (result.rows.isEmpty) {
        return null;
      }

      final userData = Map<String, dynamic>.from(
        result.rows.first.assoc(),
      );

      return UserModel.fromMap(userData);
    } catch (e) {
      debugPrint('Get User Error: $e');
      return null;
    } finally {
      await conn?.close();
    }
  }
}
