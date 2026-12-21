import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:5000/api';

  static String? token;
  static Map<String, dynamic>? currentUser;

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        token = data['token'];
        currentUser = Map<String, dynamic>.from(data['user']);

        return {
          'success': true,
          'user': currentUser,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Login failed.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Cannot connect to the server. Check that Flask is running.',
      };
    }
  }
}
