import '../data/models/event.dart';
import 'api_client.dart';

/// What Search results and Filter events ask `GET /events` for. Every field
/// is optional; an empty filter means all upcoming events.
class EventFilter {
  const EventFilter({
    this.search = '',
    this.category,
    this.clubId,
    this.clubName,
    this.free = false,
    this.dateFrom,
    this.dateTo,
  });

  final String search;

  /// A category name from `GET /categories`.
  final String? category;
  final int? clubId;

  /// Only for showing the chosen club on Filter events.
  final String? clubName;
  final bool free;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  EventFilter copyWith({
    String? search,
    String? Function()? category,
    int? Function()? clubId,
    String? Function()? clubName,
    bool? free,
    DateTime? Function()? dateFrom,
    DateTime? Function()? dateTo,
  }) => EventFilter(
    search: search ?? this.search,
    category: category == null ? this.category : category(),
    clubId: clubId == null ? this.clubId : clubId(),
    clubName: clubName == null ? this.clubName : clubName(),
    free: free ?? this.free,
    dateFrom: dateFrom == null ? this.dateFrom : dateFrom(),
    dateTo: dateTo == null ? this.dateTo : dateTo(),
  );

  /// The query string of endpoint 22, without the `?`.
  String toQuery({int? limit}) {
    String day(DateTime d) => toApiDate(d).substring(0, 10);
    return Uri(
      queryParameters: {
        if (search.trim().isNotEmpty) 'search': search.trim(),
        'category': ?category,
        if (clubId != null) 'club_id': '$clubId',
        if (free) 'free': 'true',
        if (dateFrom != null) 'date_from': day(dateFrom!),
        if (dateTo != null) 'date_to': day(dateTo!),
        if (limit != null) 'limit': '$limit',
      },
    ).query;
  }
}

/// Endpoints 22 to 26 of Docs/API.md: browsing events, one event, and saved
/// events. Registering is `RegistrationsApi.register`.
abstract final class DiscoveryApi {
  static ApiClient get _api => ApiClient.instance;

  /// Published events, earliest first.
  static Future<List<Event>> events(EventFilter filter, {int? limit}) async {
    final query = filter.toQuery(limit: limit);
    final rows = await _api.get(query.isEmpty ? '/events' : '/events?$query');
    return [
      for (final row in rows as List)
        Event.fromJson(row as Map<String, dynamic>),
    ];
  }

  static Future<Event> event(int eventId) async => Event.fromJson(
    await _api.get('/events/$eventId') as Map<String, dynamic>,
  );

  static Future<List<Event>> saved() async => [
    for (final row in await _api.get('/events/saved') as List)
      Event.fromJson(row as Map<String, dynamic>),
  ];

  /// Returns the new is_saved.
  static Future<bool> save(int eventId, {required bool saved}) async {
    final path = '/events/$eventId/save';
    final data = saved ? await _api.post(path) : await _api.delete(path);
    return (data as Map<String, dynamic>)['is_saved'] as bool;
  }
}
