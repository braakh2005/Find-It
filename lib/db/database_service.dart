import 'package:mysql_client/mysql_client.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  static Future<MySQLConnection> getConnection() async {
    final conn = await MySQLConnection.createConnection(
      host: '10.0.2.2',
      port: 3306,
      userName: 'app_user',
      password: 'FindIt123!',
      databaseName: 'find_it_db',
      secure: false,
    );

    await conn.connect();

    debugPrint('Find It Database Connected Successfully');

    return conn;
  }
}
