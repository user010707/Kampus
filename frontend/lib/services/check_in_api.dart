import '../data/models/check_in.dart';
import 'api_client.dart';

/// Endpoints 31 and 33 of Docs/API.md: checking a ticket in, and the list of
/// registered students. The attendance numbers are `DashboardApi.attendance`.
abstract final class CheckInApi {
  static ApiClient get _api => ApiClient.instance;

  /// All three outcomes come back as a [CheckInResult]; only real errors
  /// (not your event, not logged in) throw.
  static Future<CheckInResult> checkIn(int eventId, String ticketCode) async =>
      CheckInResult.fromJson(
        await _api.post('/check-in', {
          'ticket_code': ticketCode.trim(),
          'event_id': eventId,
        }) as Map<String, dynamic>,
      );

  /// [status] is `all`, `checked_in` or `absent`.
  static Future<StudentPage> students(
    int eventId, {
    String status = 'all',
    String search = '',
    int page = 1,
  }) async {
    final query = Uri(
      queryParameters: {
        'status': status,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        'page': '$page',
      },
    ).query;
    return StudentPage.fromJson(
      await _api.get('/events/$eventId/students?$query')
          as Map<String, dynamic>,
    );
  }
}
