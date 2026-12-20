import '../data/models/user.dart';
import 'api_client.dart';

/// Endpoints 7 to 11 of Docs/API.md.
abstract final class ProfileApi {
  static ApiClient get _api => ApiClient.instance;

  static Future<Profile> profile() async =>
      Profile.fromJson(await _api.get('/profile') as Map<String, dynamic>);

  static Future<Preferences> preferences() async => Preferences.fromJson(
    await _api.get('/profile/preferences') as Map<String, dynamic>,
  );

  /// Send only the keys to change, e.g. `{'event_reminders': false}`.
  static Future<Preferences> updatePreferences(
    Map<String, bool> changes,
  ) async => Preferences.fromJson(
    await _api.put('/profile/preferences', changes) as Map<String, dynamic>,
  );
}
