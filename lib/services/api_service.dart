
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://find-it-backend-j4u94rbjd-albaraa5.vercel.app/api';

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // GET
  static Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http
        .get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    )
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  // POST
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

  // PUT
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

  // PATCH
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

  // DELETE
  static Future<Map<String, dynamic>> delete(
      String endpoint, [
        Map<String, dynamic>? data,
      ]) async {
    final response = await http
        .delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: data == null ? null : jsonEncode(data),
    )
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  // RESPONSE HANDLER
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
