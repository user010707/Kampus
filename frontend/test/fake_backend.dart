import 'dart:convert';

import 'package:frontend/services/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Answers like the Flask backend (Docs/API.md) and records every request.
class FakeBackend {
  final requests = <http.Request>[];
  final users = <String, Map<String, dynamic>>{};
  bool reminders = true;
  String profileName = 'Sara Ali';
  String studentId = 'S100';
  String password = 'secret123';
  static const resetToken = 'abc123';
  bool expireTokens = false;

  Map<String, dynamic> lastBody() =>
      jsonDecode(requests.last.body) as Map<String, dynamic>;

  void install() {
    ApiClient.instance = ApiClient(
      client: MockClient(_handle),
      baseUrl: 'http://test/api',
    );
  }

  static http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  Map<String, dynamic> _session(Map<String, dynamic> user) => {
    'token': 'token-${user['user_id']}',
    'user': user,
  };

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api', '');
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final auth = request.headers['Authorization'];

    switch ('${request.method} $path') {
      case 'GET /universities':
        return _json([
          {'university_id': 1, 'name': 'Nile University'},
        ]);
      case 'POST /auth/register/student':
      case 'POST /auth/register/club':
        if (users.containsKey(body['email'])) {
          return _json({'error': 'This email is already registered'}, 409);
        }
        final club = path.endsWith('club');
        final user = {
          'user_id': users.length + 1,
          'full_name': body['full_name'],
          'email': body['email'],
          'role': club ? 'club_representative' : 'student',
          'student_id': body['student_id'],
          'university_id': body['university_id'],
          'club_id': club ? 9 : null,
          'club_status': club ? 'pending' : null,
          'password': body['password'],
        };
        users[body['email'] as String] = user;
        return _json(_session(Map.of(user)..remove('password')), 201);
      case 'POST /auth/login':
        final user = users[body['email']];
        if (user == null || user['password'] != body['password']) {
          return _json({'error': 'Wrong email or password'}, 401);
        }
        return _json(_session(Map.of(user)..remove('password')));
      case 'POST /auth/forgot-password':
        return _json({
          'message': 'If this email exists, a reset link has been sent',
        });
      case 'POST /auth/reset-password':
        if (body['token'] != resetToken) {
          return _json({'error': 'This link is invalid or has expired'}, 400);
        }
        password = body['new_password'] as String;
        return _json({'message': 'Password updated'});
    }

    if (auth == null || !auth.startsWith('Bearer ') || expireTokens) {
      return _json({
        'error': 'Your session has expired, please log in again',
      }, 401);
    }
    switch ('${request.method} $path') {
      case 'PUT /profile':
        profileName = body['full_name'] as String? ?? profileName;
        studentId = body['student_id'] as String? ?? studentId;
        continue profile;
      profile:
      case 'GET /profile':
        return _json({
          'user_id': 1,
          'full_name': profileName,
          'email': 'sara@nile.edu',
          'role': 'student',
          'student_id': studentId,
          'university_name': 'Nile University',
          'attended_count': 2,
          'upcoming_count': 1,
          'following_count': 1,
          'saved_count': 5,
        });
      case 'PUT /profile/password':
        if (body['current_password'] != password) {
          return _json({'error': 'Current password is wrong'}, 400);
        }
        password = body['new_password'] as String;
        return _json({'message': 'Password updated'});
      case 'GET /profile/preferences':
        return _json({
          'event_reminders': reminders,
          'event_updates': true,
          'club_updates': true,
        });
      case 'PUT /profile/preferences':
        reminders = body['event_reminders'] as bool? ?? reminders;
        return _json({
          'event_reminders': reminders,
          'event_updates': true,
          'club_updates': true,
        });
    }
    return _json({'error': 'Not found'}, 404);
  }
}
