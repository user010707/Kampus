import '../data/models/event.dart';
import 'api_client.dart';

/// Endpoints 17 to 21 of Docs/API.md: a club managing its events, and the
/// category list.
abstract final class EventsApi {
  static ApiClient get _api => ApiClient.instance;

  /// Category names, for the category dropdown. A name the database has
  /// twice is listed once (the backend picks the first one with that name).
  static Future<List<String>> categories() async => {
    for (final row in await _api.get('/categories') as List)
      (row as Map<String, dynamic>)['name'] as String,
  }.toList();

  /// [tab] is `published`, `draft` or `past`. Newest date first.
  static Future<List<Event>> clubEvents(int clubId, String tab) async => [
    for (final row in await _api.get('/clubs/$clubId/events?status=$tab') as List)
      Event.fromJson(row as Map<String, dynamic>),
  ];

  /// [fields] uses the keys of endpoint 18, with `status` `draft` or
  /// `published`.
  static Future<Event> create(Map<String, dynamic> fields) async =>
      Event.fromJson(await _api.post('/events', fields) as Map<String, dynamic>);

  /// Send only what should change. `{'status': 'published'}` publishes a draft.
  static Future<Event> update(int eventId, Map<String, dynamic> fields) async =>
      Event.fromJson(
        await _api.put('/events/$eventId', fields) as Map<String, dynamic>,
      );

  /// Cancels the event and its tickets. Returns the server's message.
  static Future<String> delete(int eventId) async {
    final data = await _api.delete('/events/$eventId') as Map<String, dynamic>;
    return data['message'] as String;
  }
}
