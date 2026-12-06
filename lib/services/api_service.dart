
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
  };

  static Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http
        .get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    )
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> post(
      String endpoint,
      Map<String, dynamic> data,
      ) async {
    final response = await http
        .post(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(data),
    )
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> put(
      String endpoint,
      Map<String, dynamic> data,
      ) async {
    final response = await http
        .put(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(data),
    )
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> patch(
      String endpoint,
      Map<String, dynamic> data,
      ) async {
    final response = await http
        .patch(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(data),
    )
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }


  static Future<Map<String, dynamic>> delete(
      String endpoint, [
        Map<String, dynamic>? data,
      ]) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: data == null ? null : jsonEncode(data),
    );

    return _handleResponse(response);
  }


  static Map<String, dynamic> _handleResponse(
      http.Response response,
      ) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response');
    }

    return {
      ...decoded,
      'statusCode': response.statusCode,
    };
  }
}
