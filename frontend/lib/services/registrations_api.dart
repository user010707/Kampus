import '../data/models/registration.dart';
import 'api_client.dart';

/// Endpoints 27 to 30 of Docs/API.md: registering, My events, tickets and
/// cancelling.
abstract final class RegistrationsApi {
  static ApiClient get _api => ApiClient.instance;

  /// Registers the logged-in student. Returns the new registration_id.
  /// For the Register button on Event details (page 11).
  static Future<int> register(int eventId) async {
    final data =
        await _api.post('/events/$eventId/register', const {})
            as Map<String, dynamic>;
    return data['registration_id'] as int;
  }

  /// [when] is `upcoming` (soonest first) or `past` (latest first).
  static Future<MyEvents> mine(String when) async => MyEvents.fromJson(
    await _api.get('/registrations/mine?when=$when') as Map<String, dynamic>,
  );

  static Future<Ticket> ticket(int registrationId) async => Ticket.fromJson(
    await _api.get('/registrations/$registrationId') as Map<String, dynamic>,
  );

  static Future<void> cancel(int registrationId) =>
      _api.delete('/registrations/$registrationId');
}
