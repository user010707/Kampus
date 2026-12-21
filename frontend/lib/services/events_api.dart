import '../data/models/event.dart';
import 'api_client.dart';

abstract final class EventsApi {
  static ApiClient get _api => ApiClient.instance;

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  static Future<List<String>> categories() async => {
    for (final row in await _api.get('/categories') as List)
      (row as Map<String, dynamic>)['name'] as String,
  }.toList();

  static Future<List<Event>> clubEvents(int clubId, String tab) async => [
    for (final row in await _api.get('/clubs/$clubId/events?status=$tab') as List)
      Event.fromJson(row as Map<String, dynamic>),
  ];

  static Future<Event> create(Map<String, dynamic> fields) async =>
      Event.fromJson(await _api.post('/events', fields) as Map<String, dynamic>);

  static Future<Event> update(int eventId, Map<String, dynamic> fields) async =>
      Event.fromJson(await _api.put('/events/$eventId', fields) as Map<String, dynamic>);

  static Future<String> delete(int eventId) async {
    final data = await _api.delete('/events/$eventId') as Map<String, dynamic>;
    return data['message'] as String;
  }

  // Get events for Discover with optional filters.
  static Future<List<Event>> discover({
    String? search,
    String? category,
    int? clubId,
    bool? free,
    DateTime? dateFrom,
    DateTime? dateTo,
    int limit = 50,
  }) async {
    final queryParameters = <String, String>{
      'limit': limit.toString(),
    };

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (category != null && category.trim().isNotEmpty) {
      queryParameters['category'] = category.trim();
    }

    if (clubId != null) {
      queryParameters['club_id'] = clubId.toString();
    }

    if (free != null) {
      queryParameters['free'] = free.toString();
    }

    if (dateFrom != null) {
      queryParameters['date_from'] = _formatDate(dateFrom);
    }

    if (dateTo != null) {
      queryParameters['date_to'] = _formatDate(dateTo);
    }

    final query = Uri(queryParameters: queryParameters).query;

    return [
      for (final row in await _api.get('/events?$query') as List)
        Event.fromJson(row as Map<String, dynamic>),
    ];
  }
}