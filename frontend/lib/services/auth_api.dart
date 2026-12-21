import '../data/models/user.dart';
import 'api_client.dart';
import 'session.dart';

/// Endpoints 1 to 6 of Docs/API.md.
abstract final class AuthApi {
  static ApiClient get _api => ApiClient.instance;

  static Future<List<University>> universities() async {
    final rows = await _api.get('/universities') as List<dynamic>;
    return [
      for (final row in rows) University.fromJson(row as Map<String, dynamic>),
    ];
  }

  static Future<AppUser> registerStudent({
    required String fullName,
    required String email,
    required String studentId,
    required int? universityId,
    required String password,
  }) async {
    final data = await _api.post('/auth/register/student', {
      'full_name': fullName,
      'email': email,
      'student_id': studentId,
      'university_id': universityId,
      'password': password,
    });
    return Session.start(data as Map<String, dynamic>);
  }

  static Future<AppUser> registerClub({
    required String fullName,
    required String email,
    required int? universityId,
    required String clubName,
    required String? clubRole,
    required String password,
  }) async {
    final data = await _api.post('/auth/register/club', {
      'full_name': fullName,
      'email': email,
      'university_id': universityId,
      'club_name': clubName,
      'club_role': clubRole,
      'password': password,
    });
    return Session.start(data as Map<String, dynamic>);
  }

  static Future<AppUser> login(String email, String password) async {
    final data = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    return Session.start(data as Map<String, dynamic>);
  }

  /// Returns the server's message ("If this email exists, ...").
  static Future<String> forgotPassword(String email) async {
    final data = await _api.post('/auth/forgot-password', {'email': email});
    return (data as Map<String, dynamic>)['message'] as String;
  }

  /// Sets a new password with the token from the reset link.
  static Future<String> resetPassword(String token, String newPassword) async {
    final data = await _api.post('/auth/reset-password', {
      'token': token,
      'new_password': newPassword,
    });
    return (data as Map<String, dynamic>)['message'] as String;
  }
}
