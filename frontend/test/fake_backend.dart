import 'dart:convert';

import 'package:frontend/services/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Answers like the Flask backend (Docs/API.md) and records every request.
class FakeBackend {
  final requests = <http.Request>[];
  final users = <String, Map<String, dynamic>>{};

  /// Clubs, in the shape of the contract's `club` object.
  final clubs = <Map<String, dynamic>>[];

  /// Upcoming published events, for `GET /events?club_id=`.
  final upcomingEvents = <Map<String, dynamic>>[];

  Map<String, dynamic> addClub(
    String name, {
    String? category = 'Technology',
    int members = 0,
    String? description,
    String? contactEmail,
    String? socialLink,
    int? foundedYear,
  }) {
    final club = <String, dynamic>{
      'club_id': clubs.length + 1,
      'name': name,
      'category_id': category == null ? null : 1,
      'category': category,
      'description': description,
      'contact_email': contactEmail,
      'social_link': socialLink,
      'member_count': members,
      'event_count': 0,
      'founded_year': foundedYear,
      'is_following': false,
    };
    clubs.add(club);
    return club;
  }

  void addUpcomingEvent(int clubId, String title, String eventDate) {
    final club = clubs.firstWhere((c) => c['club_id'] == clubId);
    upcomingEvents.add({
      'event_id': upcomingEvents.length + 1,
      'club_id': clubId,
      'club_name': club['name'],
      'category_id': 1,
      'category': 'Technology',
      'title': title,
      'description': null,
      'event_date': eventDate,
      'end_date': null,
      'location': null,
      'capacity': null,
      'registered_count': 0,
      'spots_left': null,
      'price': 0,
      'is_free': true,
      'status': 'published',
      'is_saved': false,
      'is_registered': false,
      'registration_id': null,
    });
  }

  /// Endpoints 12 to 16, 21, and the club filter of 22. Null when [path] is
  /// not one of them.
  http.Response? _clubs(
    String method,
    String path,
    Map<String, String> query,
    Map<String, dynamic> body,
  ) {
    if (method == 'GET' && path == '/categories') {
      return _json([
        for (final (i, name) in ['Technology', 'Arts', 'Social'].indexed)
          {'category_id': i + 1, 'name': name},
      ]);
    }
    if (method == 'GET' && path == '/clubs') {
      final search = (query['search'] ?? '').toLowerCase();
      return _json([
        for (final club in clubs)
          if ((club['name'] as String).toLowerCase().contains(search) &&
              (query['category'] == null ||
                  club['category'] == query['category']))
            club,
      ]);
    }
    if (method == 'GET' && path == '/events' && query['club_id'] != null) {
      final clubId = int.parse(query['club_id']!);
      return _json([
        for (final event in upcomingEvents)
          if (event['club_id'] == clubId) event,
      ]);
    }
    final match = RegExp(r'^/clubs/(\d+)(/follow)?$').firstMatch(path);
    if (match == null) return null;
    final id = int.parse(match.group(1)!);
    final club = clubs.where((c) => c['club_id'] == id).firstOrNull;
    if (club == null) return _json({'error': 'Club not found'}, 404);
    if (match.group(2) == null) {
      if (method == 'GET') return _json(club);
      if (method == 'PUT') {
        if ((body['name'] as String? ?? 'x').isEmpty) {
          return _json({'error': 'Club name is required'}, 400);
        }
        club.addAll(body);
        return _json(club);
      }
      return null;
    }
    final follow = method == 'POST';
    if (follow != club['is_following']) {
      club['member_count'] = (club['member_count'] as int) + (follow ? 1 : -1);
    }
    club['is_following'] = follow;
    return _json({
      'is_following': club['is_following'],
      'member_count': club['member_count'],
    });
  }

  bool reminders = true;
  String profileName = 'Sara Ali';
  String studentId = 'S100';
  String password = 'secret123';
  static const resetToken = 'abc123';
  bool expireTokens = false;

  /// Events of club 2, in the shape of the contract's `event` object.
  final events = <Map<String, dynamic>>[];

  Map<String, dynamic> addEvent(
    String title, {
    String status = 'published',
    int registered = 0,
    int? capacity,
    String eventDate = '2027-01-10T10:00:00',
    String? endDate = '2027-01-10T16:00:00',
    String? category = 'Technology',
    String? location,
    String? description,
  }) {
    final event = <String, dynamic>{
      'event_id': events.length + 1,
      'club_id': 2,
      'club_name': 'Innovation Society',
      'category_id': category == null ? null : 1,
      'category': category,
      'title': title,
      'description': description,
      'event_date': eventDate,
      'end_date': endDate,
      'location': location,
      'capacity': capacity,
      'registered_count': registered,
      'spots_left': capacity == null ? null : capacity - registered,
      'price': 0,
      'is_free': true,
      'status': status,
      'is_saved': false,
      'is_registered': false,
      'registration_id': null,
    };
    events.add(event);
    return event;
  }

  Map<String, dynamic>? _findEvent(String id) {
    for (final event in events) {
      if (event['event_id'] == int.parse(id)) return event;
    }
    return null;
  }

  /// Endpoints 17 to 21. Null when [path] is not one of them.
  http.Response? _events(
    String method,
    String path,
    Map<String, String> query,
    Map<String, dynamic> body,
  ) {
    if (method == 'GET' && path == '/categories') {
      return _json([
        for (final (i, name) in ['Technology', 'Arts', 'Social'].indexed)
          {'category_id': i + 1, 'name': name},
      ]);
    }
    if (method == 'GET' && RegExp(r'^/clubs/2/events$').hasMatch(path)) {
      final wanted = switch (query['status'] ?? 'published') {
        'past' => 'completed',
        final other => other,
      };
      return _json(events.where((e) => e['status'] == wanted).toList());
    }
    if (method == 'POST' && path == '/events') {
      if ((body['title'] as String? ?? '').isEmpty) {
        return _json({'error': 'Title is required'}, 400);
      }
      final event = addEvent(
        body['title'] as String,
        status: body['status'] as String? ?? 'draft',
        capacity: body['capacity'] as int?,
        eventDate: body['event_date'] as String,
        endDate: body['end_date'] as String?,
        category: body['category'] as String?,
        location: body['location'] as String?,
        description: body['description'] as String?,
      );
      return _json(event, 201);
    }
    final id = RegExp(r'^/events/(\d+)$').firstMatch(path)?.group(1);
    final event = id == null ? null : _findEvent(id);
    if (id != null && event == null) {
      return _json({'error': 'Event not found'}, 404);
    }
    if (method == 'PUT' && event != null) {
      event.addAll(body);
      return _json(event);
    }
    if (method == 'DELETE' && event != null) {
      event['status'] = 'cancelled';
      return _json({
        'message': 'Event deleted',
        'students_notified': event['registered_count'],
      });
    }
    return null;
  }

  Map<String, dynamic> lastBody() =>
      jsonDecode(requests.last.body) as Map<String, dynamic>;

  void install() {
    ApiClient.instance = ApiClient(
      client: MockClient(_handle),
      baseUrl: 'http://test/api',
    );
  }

  static http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  Map<String, dynamic> _session(Map<String, dynamic> user) => {
    'token': 'token-${user['user_id']}',
    'user': user,
  };

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api', '');
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final auth = request.headers['Authorization'];

    switch ('${request.method} $path') {
      case 'GET /universities':
        return _json([
          {'university_id': 1, 'name': 'Nile University'},
        ]);
      case 'POST /auth/register/student':
      case 'POST /auth/register/club':
        if (users.containsKey(body['email'])) {
          return _json({'error': 'This email is already registered'}, 409);
        }
        final club = path.endsWith('club');
        final user = {
          'user_id': users.length + 1,
          'full_name': body['full_name'],
          'email': body['email'],
          'role': club ? 'club_representative' : 'student',
          'student_id': body['student_id'],
          'university_id': body['university_id'],
          'club_id': club ? 9 : null,
          'club_status': club ? 'pending' : null,
          'password': body['password'],
        };
        users[body['email'] as String] = user;
        return _json(_session(Map.of(user)..remove('password')), 201);
      case 'POST /auth/login':
        final user = users[body['email']];
        if (user == null || user['password'] != body['password']) {
          return _json({'error': 'Wrong email or password'}, 401);
        }
        return _json(_session(Map.of(user)..remove('password')));
      case 'POST /auth/forgot-password':
        return _json({
          'message': 'If this email exists, a reset link has been sent',
        });
      case 'POST /auth/reset-password':
        if (body['token'] != resetToken) {
          return _json({'error': 'This link is invalid or has expired'}, 400);
        }
        password = body['new_password'] as String;
        return _json({'message': 'Password updated'});
    }

    if (auth == null || !auth.startsWith('Bearer ') || expireTokens) {
      return _json({
        'error': 'Your session has expired, please log in again',
      }, 401);
    }
    final clubAnswer = _clubs(
      request.method,
      path,
      request.url.queryParameters,
      body,
    );
    if (clubAnswer != null) return clubAnswer;
    switch ('${request.method} $path') {
      case 'PUT /profile':
        profileName = body['full_name'] as String? ?? profileName;
        studentId = body['student_id'] as String? ?? studentId;
        continue profile;
      profile:
      case 'GET /profile':
        return _json({
          'user_id': 1,
          'full_name': profileName,
          'email': 'sara@nile.edu',
          'role': 'student',
          'student_id': studentId,
          'university_name': 'Nile University',
          'attended_count': 2,
          'upcoming_count': 1,
          'following_count': 1,
          'saved_count': 5,
        });
      case 'PUT /profile/password':
        if (body['current_password'] != password) {
          return _json({'error': 'Current password is wrong'}, 400);
        }
        password = body['new_password'] as String;
        return _json({'message': 'Password updated'});
      case 'GET /profile/preferences':
        return _json({
          'event_reminders': reminders,
          'event_updates': true,
          'club_updates': true,
        });
      case 'PUT /profile/preferences':
        reminders = body['event_reminders'] as bool? ?? reminders;
        return _json({
          'event_reminders': reminders,
          'event_updates': true,
          'club_updates': true,
        });
    }
    final eventAnswer = _events(
      request.method,
      path,
      request.url.queryParameters,
      body,
    );
    if (eventAnswer != null) return eventAnswer;
    final discoveryAnswer = _discovery(
      request.method,
      path,
      request.url.queryParameters,
    );
    if (discoveryAnswer != null) return discoveryAnswer;
    final registrationAnswer = _registrations(
      request.method,
      path,
      request.url.queryParameters,
    );
    if (registrationAnswer != null) return registrationAnswer;
    final checkInAnswer = _checkIn(
      request.method,
      path,
      request.url.queryParameters,
      body,
    );
    if (checkInAnswer != null) return checkInAnswer;
    final dashboardAnswer = _dashboard(request.method, path, request.url.query);
    if (dashboardAnswer != null) return dashboardAnswer;
    return _json({'error': 'Not found'}, 404);
  }

  // --- Discovery (endpoints 22 to 27) ---

  /// The filters of endpoint 22 over [events]: published only, earliest first.
  List<Map<String, dynamic>> _browse(Map<String, String> query) {
    String day(Object? date) => (date as String).substring(0, 10);
    final search = (query['search'] ?? '').toLowerCase();
    final from = query['date_from'];
    final to = query['date_to'];
    final found =
        [
          for (final e in events)
            if (e['status'] == 'published' &&
                (search.isEmpty ||
                    '${e['title']} ${e['club_name']}'.toLowerCase().contains(
                      search,
                    )) &&
                (query['category'] == null ||
                    e['category'] == query['category']) &&
                (query['club_id'] == null ||
                    '${e['club_id']}' == query['club_id']) &&
                (query['free'] != 'true' || e['is_free'] == true) &&
                (from == null || day(e['event_date']).compareTo(from) >= 0) &&
                (to == null || day(e['event_date']).compareTo(to) <= 0))
              e,
        ]..sort(
          (a, b) =>
              (a['event_date'] as String).compareTo(b['event_date'] as String),
        );
    final limit = int.tryParse(query['limit'] ?? '');
    return limit == null ? found : found.take(limit).toList();
  }

  http.Response? _discovery(
    String method,
    String path,
    Map<String, String> query,
  ) {
    if (method == 'GET' && path == '/events') return _json(_browse(query));
    if (method == 'GET' && path == '/events/saved') {
      return _json(events.where((e) => e['is_saved'] == true).toList());
    }
    final match = RegExp(r'^/events/(\d+)(/save|/register)?$').firstMatch(path);
    final event = match == null ? null : _findEvent(match.group(1)!);
    if (event == null) return null;
    switch ((method, match!.group(2))) {
      case ('GET', null):
        return _json(event);
      case ('POST', '/save'):
      case ('DELETE', '/save'):
        event['is_saved'] = method == 'POST';
        return _json({'is_saved': event['is_saved']});
      case ('POST', '/register'):
        if (event['is_registered'] == true) {
          return _json({'error': 'You are already registered'}, 409);
        }
        final capacity = event['capacity'] as int?;
        if (capacity != null && event['registered_count'] >= capacity) {
          return _json({'error': 'This event is full'}, 409);
        }
        final id = registrations.length + 41;
        event
          ..['registered_count'] = (event['registered_count'] as int) + 1
          ..['is_registered'] = true
          ..['registration_id'] = id
          ..['spots_left'] = capacity == null
              ? null
              : capacity - (event['registered_count'] as int);
        registrations.add({
          'registration_id': id,
          'ticket_code': 'TKT-2026-${id.toString().padLeft(6, '0')}',
          'status': 'confirmed',
          'attended': false,
          'event': event,
          'past': false,
        });
        return _json({
          'registration_id': id,
          'ticket_code': 'TKT-2026-${id.toString().padLeft(6, '0')}',
          'status': 'confirmed',
          'event_id': event['event_id'],
          'registered_count': event['registered_count'],
          'spots_left': capacity == null
              ? null
              : capacity - (event['registered_count'] as int),
        }, 201);
    }
    return null;
  }

  // --- Club dashboard and attendance (endpoints 32 and 34) ---

  /// `GET /clubs/<club_id>/dashboard` for any club, per period.
  final dashboards = <String, Map<String, dynamic>>{};

  /// `GET /events/<event_id>/attendance`, by event id.
  final attendance = <int, Map<String, dynamic>>{};

  http.Response? _dashboard(String method, String path, String query) {
    if (method != 'GET') return null;
    if (RegExp(r'^/clubs/\d+/dashboard$').hasMatch(path)) {
      final period = Uri.splitQueryString(query)['period'] ?? 'semester';
      final answer = dashboards[period];
      return answer == null ? null : _json(answer);
    }
    final id = RegExp(r'^/events/(\d+)/attendance$').firstMatch(path)?.group(1);
    if (id != null) {
      final answer = attendance[int.parse(id)];
      return answer == null
          ? _json({'error': 'Event not found'}, 404)
          : _json(answer);
    }
    return null;
  }

  // --- Registration and tickets (endpoints 27 to 30) ---

  /// The student's registrations, in the shape of endpoint 28's items.
  final registrations = <Map<String, dynamic>>[];
  int eventsAttended = 0;
  int clubsExplored = 0;

  /// [past] puts it in the Past tab. Uses the club 2 event shape of [addEvent].
  Map<String, dynamic> addRegistration(
    String title, {
    String eventDate = '2026-12-17T10:00:00',
    String? location = 'Main Auditorium',
    bool past = false,
    bool attended = false,
  }) {
    final id = registrations.length + 41;
    final event = addEvent(
      title,
      eventDate: eventDate,
      endDate: null,
      location: location,
    )..addAll({'is_registered': true, 'registration_id': id});
    final registration = <String, dynamic>{
      'registration_id': id,
      'ticket_code': 'TKT-2026-${id.toString().padLeft(6, '0')}',
      'status': 'confirmed',
      'attended': attended,
      'event': event,
      'past': past,
    };
    registrations.add(registration);
    return registration;
  }

  Map<String, dynamic>? _findRegistration(String id) {
    for (final registration in registrations) {
      if (registration['registration_id'] == int.parse(id)) return registration;
    }
    return null;
  }

  http.Response? _registrations(
    String method,
    String path,
    Map<String, String> query,
  ) {
    final ticket = RegExp(r'^/registrations/(\d+)$').firstMatch(path);
    if (method == 'GET' && path == '/registrations/mine') {
      final past = query['when'] == 'past';
      return _json({
        'stats': {
          'events_attended': eventsAttended,
          'clubs_explored': clubsExplored,
        },
        'items': [
          for (final r in registrations)
            if (r['past'] == past && r['status'] == 'confirmed')
              Map.of(r)..remove('past'),
        ],
      });
    }
    if (ticket != null) {
      final registration = _findRegistration(ticket.group(1)!);
      if (registration == null) {
        return _json({'error': 'Registration not found'}, 404);
      }
      if (method == 'GET') {
        return _json({
          'registration_id': registration['registration_id'],
          'ticket_code': registration['ticket_code'],
          'qr_data': registration['ticket_code'],
          'status': registration['status'],
          'checked_in': registration['attended'],
          'student': {'full_name': 'Alex Morgan', 'student_id': '202601248'},
          'university': 'Northbridge University',
          'event': registration['event'],
        });
      }
      if (method == 'DELETE') {
        if (registration['past'] == true) {
          return _json({'error': 'This event has already started'}, 400);
        }
        registration['status'] = 'cancelled';
        return _json({
          'registration_id': registration['registration_id'],
          'status': 'cancelled',
          'message': 'Registration cancelled',
        });
      }
    }
    return null;
  }

  // --- Check-in (endpoints 31 and 33) ---

  /// Registered students per event id: endpoint 33's item fields plus
  /// `check_in_time`, null while the student is absent.
  final attendees = <int, List<Map<String, dynamic>>>{};

  /// Endpoint 33's `limit`, small in tests so "Load more" can be tried.
  int studentPageSize = 20;

  Map<String, dynamic> addAttendee(
    int eventId,
    String name, {
    String? studentId,
    String? checkedInAt,
  }) {
    final list = attendees.putIfAbsent(eventId, () => []);
    final attendee = <String, dynamic>{
      'user_id': 100 + list.length,
      'full_name': name,
      'student_id': studentId,
      'ticket_code': 'TKT-$eventId-${list.length + 1}',
      'check_in_time': checkedInAt,
    };
    list.add(attendee);
    return attendee;
  }

  /// Endpoints 31 and 33, and endpoint 32's counts for events with
  /// [attendees]. Null when [path] is not one of them.
  http.Response? _checkIn(
    String method,
    String path,
    Map<String, String> query,
    Map<String, dynamic> body,
  ) {
    if (method == 'POST' && path == '/check-in') {
      final eventId = body['event_id'] as int;
      final code = body['ticket_code'] as String;
      final event = _findEvent('$eventId');
      Map<String, dynamic>? attendee;
      for (final a in attendees[eventId] ?? const <Map<String, dynamic>>[]) {
        if (a['ticket_code'] == code) attendee = a;
      }
      if (attendee == null) {
        return _json({
          'result': 'invalid',
          'message': "This QR code isn't valid for this event.",
        });
      }
      final details = {
        'student': {
          'full_name': attendee['full_name'],
          'student_id': attendee['student_id'],
        },
        'ticket_code': code,
        'event_title': event?['title'],
      };
      if (attendee['check_in_time'] != null) {
        return _json({
          'result': 'already_checked_in',
          'message': 'This ticket has already been used.',
          ...details,
          'first_check_in_time': attendee['check_in_time'],
        });
      }
      attendee['check_in_time'] = '2026-12-17T09:41:00';
      final (registered, checkedIn) = _attendanceCounts(eventId);
      return _json({
        'result': 'checked_in',
        'message': "You're checked in!",
        ...details,
        'check_in_time': attendee['check_in_time'],
        'checked_in_count': checkedIn,
        'registered_count': registered,
      });
    }
    final match = RegExp(r'^/events/(\d+)/(students|attendance)$')
        .firstMatch(path);
    final eventId = match == null ? null : int.parse(match.group(1)!);
    if (method != 'GET' || eventId == null) return null;
    if (!attendees.containsKey(eventId)) return null;
    final (registered, checkedIn) = _attendanceCounts(eventId);
    if (match!.group(2) == 'attendance') {
      return _json({
        'event_id': eventId,
        'registered': registered,
        'attended': checkedIn,
        'absent': registered - checkedIn,
        'attendance_rate': registered == 0
            ? 0
            : (checkedIn * 1000 / registered).round() / 10,
        'most_checked_in_by': null,
      });
    }
    final status = query['status'] ?? 'all';
    final search = (query['search'] ?? '').toLowerCase();
    final page = int.parse(query['page'] ?? '1');
    final found = [
      for (final a in attendees[eventId]!)
        if ((status == 'all' ||
                (status == 'checked_in') == (a['check_in_time'] != null)) &&
            (search.isEmpty ||
                '${a['full_name']} ${a['student_id'] ?? ''}'
                    .toLowerCase()
                    .contains(search)))
          a,
    ]..sort((a, b) => (a['full_name'] as String).compareTo(b['full_name']));
    final start = (page - 1) * studentPageSize;
    return _json({
      'registered': registered,
      'checked_in': checkedIn,
      'absent': registered - checkedIn,
      'page': page,
      'has_more': found.length > start + studentPageSize,
      'items': [
        for (final a in found.skip(start).take(studentPageSize))
          {
            'user_id': a['user_id'],
            'full_name': a['full_name'],
            'student_id': a['student_id'],
            'ticket_code': a['ticket_code'],
            'status': a['check_in_time'] == null ? 'absent' : 'checked_in',
          },
      ],
    });
  }

  (int, int) _attendanceCounts(int eventId) {
    final list = attendees[eventId] ?? const <Map<String, dynamic>>[];
    return (list.length, list.where((a) => a['check_in_time'] != null).length);
  }
}
