import '../data/models/dashboard.dart';
import 'api_client.dart';

/// Endpoints 32 and 34 of Docs/API.md: the club dashboard and an event's
/// attendance numbers.
abstract final class DashboardApi {
  static ApiClient get _api => ApiClient.instance;

  /// [period] is `semester` or `month`.
  static Future<Dashboard> dashboard(int clubId, String period) async =>
      Dashboard.fromJson(
        await _api.get('/clubs/$clubId/dashboard?period=$period')
            as Map<String, dynamic>,
      );

  static Future<Attendance> attendance(int eventId) async =>
      Attendance.fromJson(
        await _api.get('/events/$eventId/attendance') as Map<String, dynamic>,
      );
}
