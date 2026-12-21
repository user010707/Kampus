import '../data/models/club.dart';
import '../data/models/event.dart';
import 'api_client.dart';

/// Endpoints 12 to 16 of Docs/API.md, and the club filter of endpoint 22.
/// The category list is `EventsApi.categories`.
abstract final class ClubsApi {
  static ApiClient get _api => ApiClient.instance;

  /// Approved clubs, by name. Both filters are optional.
  static Future<List<Club>> clubs({String? search, String? category}) async {
    final query = Uri(
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'category': ?category,
      },
    ).query;
    final rows = await _api.get(query.isEmpty ? '/clubs' : '/clubs?$query');
    return [
      for (final row in rows as List) Club.fromJson(row as Map<String, dynamic>),
    ];
  }

  static Future<Club> club(int clubId) async =>
      Club.fromJson(await _api.get('/clubs/$clubId') as Map<String, dynamic>);

  /// Send only the keys to change: name, category, description,
  /// contact_email, social_link.
  static Future<Club> update(int clubId, Map<String, dynamic> fields) async =>
      Club.fromJson(
        await _api.put('/clubs/$clubId', fields) as Map<String, dynamic>,
      );

  /// Returns the club with the new follow state and member count.
  static Future<Club> follow(Club club) => _setFollow(club, follow: true);

  static Future<Club> unfollow(Club club) => _setFollow(club, follow: false);

  static Future<Club> _setFollow(Club club, {required bool follow}) async {
    final path = '/clubs/${club.clubId}/follow';
    final data =
        await (follow ? _api.post(path) : _api.delete(path))
            as Map<String, dynamic>;
    return club.copyWith(
      isFollowing: data['is_following'] as bool,
      memberCount: data['member_count'] as int,
    );
  }

  /// The club's next published events, earliest first.
  static Future<List<Event>> upcomingEvents(int clubId, {int limit = 3}) async {
    final rows = await _api.get('/events?club_id=$clubId&limit=$limit');
    return [
      for (final row in rows as List)
        Event.fromJson(row as Map<String, dynamic>),
    ];
  }
}
