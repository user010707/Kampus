import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// An error the server sent back (`{"error": "..."}`), safe to show the user.
class ApiException implements Exception {
  const ApiException(this.message, [this.status = 0]);

  final String message;

  /// The HTTP status code, or 0 when the server could not be reached.
  final int status;

  @override
  String toString() => message;
}

/// Talks to the Flask backend. See Docs/API.md.
///
/// The base URL can be changed with
/// `flutter run --dart-define=API_URL=http://192.168.1.20:5000/api`.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? defaultBaseUrl();

  /// The one client the app uses. Tests can replace it.
  static ApiClient instance = ApiClient();

  final http.Client _client;
  final String baseUrl;

  /// Sent as `Authorization: Bearer <token>` when set.
  String? token;

  /// Called when a request that carried a token gets 401 (expired or wrong).
  VoidCallback? onUnauthorized;

  static String defaultBaseUrl() {
    const fromDefine = String.fromEnvironment('API_URL');
    if (fromDefine.isNotEmpty) return fromDefine;
    // The Android emulator reaches the PC through 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://127.0.0.1:5000/api';
  }

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _send('POST', path, body);
  Future<dynamic> put(String path, [Map<String, dynamic>? body]) =>
      _send('PUT', path, body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final sentToken = token;
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json';
    if (sentToken != null) {
      request.headers['Authorization'] = 'Bearer $sentToken';
    }
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 15)),
      );
    } catch (_) {
      throw const ApiException(
        'Can’t reach the server. Check that the backend is running.',
      );
    }

    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        data = null;
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return data;

    if (response.statusCode == 401 && sentToken != null) onUnauthorized?.call();
    final message = data is Map && data['error'] is String
        ? data['error'] as String
        : 'Something went wrong (${response.statusCode}). Please try again.';
    throw ApiException(message, response.statusCode);
  }
}
