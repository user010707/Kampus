import '../data/models/user.dart';
import 'api_client.dart';
import 'session.dart';

/// Endpoints 7 to 11 of Docs/API.md.
abstract final class ProfileApi {
  static ApiClient get _api => ApiClient.instance;

  static Future<Profile> profile() async =>
      Profile.fromJson(await _api.get('/profile') as Map<String, dynamic>);

  static Future<Preferences> preferences() async => Preferences.fromJson(
    await _api.get('/profile/preferences') as Map<String, dynamic>,
  );

  /// Saves the name and (for students) the student ID. Also updates the
  /// saved user, so the rest of the app shows the new name.
  static Future<Profile> updateProfile({
    required String fullName,
    String? studentId,
  }) async {
    final profile = Profile.fromJson(
      await _api.put('/profile', {
        'full_name': fullName,
        'student_id': ?studentId,
      }) as Map<String, dynamic>,
    );
    await Session.updateUser(
      fullName: profile.fullName,
      studentId: profile.studentId,
    );
    return profile;
  }

  /// Returns the server's message ("Password updated").
  static Future<String> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final data = await _api.put('/profile/password', {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
    return (data as Map<String, dynamic>)['message'] as String;
  }

  /// Send only the keys to change, e.g. `{'event_reminders': false}`.
  static Future<Preferences> updatePreferences(
    Map<String, bool> changes,
  ) async => Preferences.fromJson(
    await _api.put('/profile/preferences', changes) as Map<String, dynamic>,
  );
}
