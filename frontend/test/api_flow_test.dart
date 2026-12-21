import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/data/models/event.dart';
import 'package:frontend/routes.dart';
import 'package:frontend/screens/check_in/check_in_invalid_screen.dart';
import 'package:frontend/screens/check_in/check_in_success_screen.dart';
import 'package:frontend/screens/check_in/check_in_used_screen.dart';
import 'package:frontend/screens/check_in/registered_students_screen.dart';
import 'package:frontend/screens/check_in/scanner_screen.dart';
import 'package:frontend/screens/dashboard/club_dashboard_screen.dart';
import 'package:frontend/screens/discovery/discover_screen.dart';
import 'package:frontend/screens/discovery/event_details_screen.dart';
import 'package:frontend/screens/discovery/search_results_screen.dart';
import 'package:frontend/screens/registration/my_events_screen.dart';
import 'package:frontend/services/api_client.dart';
import 'package:frontend/services/discovery_api.dart';
import 'package:frontend/services/session.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/common.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_backend.dart';

late FakeBackend backend;

Future<void> openAt(WidgetTester tester, String route) async {
  tester.view.physicalSize = const Size(393, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      theme: appTheme,
      routes: appRoutes,
      initialRoute: route,
    ),
  );
  await tester.pumpAndSettle();
}

Finder field(String hint) =>
    find.ancestor(of: find.text(hint), matching: find.byType(TextField));

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> pick(WidgetTester tester, String hint, String option) async {
  await tapText(tester, hint);
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Session.clear();
    backend = FakeBackend()..install();
    ApiClient.instance.onUnauthorized = () async {
      await Session.clear();
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        Routes.login,
        (_) => false,
      );
    };
  });

  testWidgets('student sign-up sends the form and opens Discover', (t) async {
    await openAt(t, Routes.studentSignup);
    await t.enterText(field('e.g. Alex Morgan'), 'Sara Ali');
    await t.enterText(field('you@university.edu'), 'sara@nile.edu');
    await t.enterText(field('e.g. 202601248'), 'S100');
    await pick(t, 'Select your university', 'Nile University');
    await t.enterText(field('Create a strong password'), 'secret123');
    await tapText(t, 'Create student account');

    // Discover loads its data after sign-up, so pick the sign-up request.
    expect(
      jsonDecode(
        backend.requests
            .singleWhere((r) => r.url.path == '/api/auth/register/student')
            .body,
      ),
      {
        'full_name': 'Sara Ali',
        'email': 'sara@nile.edu',
        'student_id': 'S100',
        'university_id': 1,
        'password': 'secret123',
      },
    );
    expect(find.byType(DiscoverScreen), findsOneWidget);
    expect(Session.user.value?.fullName, 'Sara Ali');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), 'token-1');
  });

  testWidgets('club sign-up uses the only university and opens the club side', (
    t,
  ) async {
    await openAt(t, Routes.clubSignup);
    expect(find.text('University'), findsNothing); // one university: no field
    await t.enterText(field('e.g. Alex Morgan'), 'Omar');
    await t.enterText(field('you@university.edu'), 'omar@nile.edu');
    await t.enterText(field('e.g. Innovation Society'), 'Robotics');
    await pick(t, 'Select your role', 'President');
    await t.enterText(field('Create a strong password'), 'secret123');
    await tapText(t, 'Request club account');

    // The dashboard loads its data after sign-up, so pick the sign-up request.
    final signUp = jsonDecode(
      backend.requests
          .singleWhere((r) => r.url.path == '/api/auth/register/club')
          .body,
    ) as Map<String, dynamic>;
    expect(signUp['university_id'], 1);
    expect(signUp['club_role'], 'President');
    expect(find.byType(ClubDashboardScreen), findsOneWidget);
  });

  testWidgets('wrong password shows the server message and stays', (t) async {
    await openAt(t, Routes.login);
    await t.enterText(field('you@university.edu'), 'nobody@nile.edu');
    await t.enterText(field('Enter your password'), 'bad');
    await tapText(t, 'Log in');
    expect(find.text('Wrong email or password'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(Session.isLoggedIn, isFalse);
  });

  testWidgets('log in as a representative opens the club side', (t) async {
    backend.users['rep@nile.edu'] = {
      'user_id': 5,
      'full_name': 'Rep',
      'email': 'rep@nile.edu',
      'role': 'club_representative',
      'student_id': null,
      'university_id': 1,
      'club_id': 2,
      'club_status': 'approved',
      'password': 'secret123',
    };
    await openAt(t, Routes.login);
    await t.enterText(field('you@university.edu'), 'rep@nile.edu');
    await t.enterText(field('Enter your password'), 'secret123');
    await tapText(t, 'Log in');
    expect(find.byType(ClubDashboardScreen), findsOneWidget);
    final logIn = backend.requests.singleWhere(
      (r) => r.url.path == '/api/auth/login',
    );
    expect(logIn.headers['Authorization'], isNull);
  });

  testWidgets('forgot password shows the server confirmation', (t) async {
    await openAt(t, Routes.forgotPassword);
    await t.enterText(field('you@university.edu'), 'sara@nile.edu');
    await tapText(t, 'Send reset link');
    expect(backend.lastBody(), {'email': 'sara@nile.edu'});
    expect(
      find.text('If this email exists, a reset link has been sent'),
      findsOneWidget,
    );
  });

  testWidgets('server down shows a clear message', (t) async {
    ApiClient.instance = ApiClient(
      client: MockClient((_) => throw http.ClientException('refused')),
    );
    await openAt(t, Routes.login);
    await t.enterText(field('you@university.edu'), 'a@b.edu');
    await t.enterText(field('Enter your password'), 'x');
    await tapText(t, 'Log in');
    expect(find.textContaining('Can’t reach the server'), findsOneWidget);
  });

  testWidgets('reset password takes the token out of the pasted link', (
    t,
  ) async {
    await openAt(t, Routes.forgotPassword);
    await tapText(t, 'I already have a reset link');
    await t.enterText(
      field('kampus://reset-password?token=...'),
      '  kampus://reset-password?token=${FakeBackend.resetToken}  ',
    );
    await t.enterText(
      field('At least 8 characters, with a number'),
      'fresh123',
    );
    await t.enterText(field('Type it again'), 'fresh123');
    await tapText(t, 'Update password');

    expect(backend.lastBody(), {
      'token': FakeBackend.resetToken,
      'new_password': 'fresh123',
    });
    expect(find.text('Welcome back'), findsOneWidget);
  });

  group('logged in', () {
    setUp(() async {
      await Session.start({
        'token': 'token-1',
        'user': {
          'user_id': 1,
          'full_name': 'Sara Ali',
          'email': 'sara@nile.edu',
          'role': 'student',
          'student_id': 'S100',
          'university_id': 1,
          'club_id': null,
          'club_status': null,
        },
      });
    });

    testWidgets('profile shows the real data', (t) async {
      await openAt(t, Routes.profile);
      expect(backend.requests.last.headers['Authorization'], 'Bearer token-1');
      for (final text in [
        'Sara Ali',
        'sara@nile.edu',
        'Nile University',
        'Student',
        '2',
        '1 upcoming',
        '5 saved',
        '1 club',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('settings saves the reminders switch and logs out', (t) async {
      backend.reminders = false;
      await openAt(t, Routes.settings);
      final toggle = find.byWidgetPredicate(
        (w) => w is Container && w.constraints?.maxWidth == 38,
      );
      await t.tap(toggle);
      await t.pumpAndSettle();
      expect(backend.requests.last.method, 'PUT');
      expect(backend.lastBody(), {'event_reminders': true});
      expect(backend.reminders, isTrue);

      await tapText(t, 'Log out');
      expect(find.text('Welcome back'), findsOneWidget);
      expect(Session.isLoggedIn, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), isNull);
    });

    testWidgets('an expired token sends the user back to log in', (t) async {
      backend.expireTokens = true;
      await openAt(t, Routes.profile);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(Session.isLoggedIn, isFalse);
    });

    testWidgets('edit profile saves and the profile page reloads', (t) async {
      await openAt(t, Routes.profile);
      await tapText(t, 'Edit');
      await t.enterText(field('e.g. Alex Morgan'), 'Sara M. Ali');
      await t.enterText(field('e.g. 202601248'), 'S200');
      await tapText(t, 'Save changes');

      expect(backend.requests.last.method, 'GET'); // the profile reloaded
      final put = backend.requests.lastWhere((r) => r.method == 'PUT');
      expect(put.url.path, '/api/profile');
      expect(put.body, '{"full_name":"Sara M. Ali","student_id":"S200"}');
      expect(find.text('Sara M. Ali'), findsOneWidget);
      expect(Session.user.value?.fullName, 'Sara M. Ali');
      expect(Session.user.value?.studentId, 'S200');
    });

    testWidgets('change password checks the match and keeps a wrong '
        'current password from logging out', (t) async {
      await openAt(t, Routes.settings);
      await tapText(t, 'Password & security');

      await t.enterText(field('Your password now'), 'secret123');
      await t.enterText(
        field('At least 8 characters, with a number'),
        'newpass12',
      );
      await t.enterText(field('Type it again'), 'different1');
      final before = backend.requests.length;
      await tapText(t, 'Update password');
      expect(backend.requests.length, before); // nothing sent
      expect(find.text('The new passwords don’t match'), findsOneWidget);

      await t.enterText(field('Your password now'), 'wrong-one');
      await t.enterText(field('Type it again'), 'newpass12');
      await tapText(t, 'Update password');
      expect(find.text('Current password is wrong'), findsOneWidget);
      expect(Session.isLoggedIn, isTrue);

      await t.enterText(field('Your password now'), 'secret123');
      await tapText(t, 'Update password');
      expect(backend.password, 'newpass12');
      expect(find.text('Settings'), findsWidgets); // back on Settings
    });

    testWidgets('a saved login skips onboarding', (t) async {
      await t.pumpWidget(const App());
      await t.pump(const Duration(seconds: 3));
      await t.pumpAndSettle();
      expect(find.byType(DiscoverScreen), findsOneWidget);
    });
  });

  group('clubs', () {
    Future<void> logIn({required bool rep}) => Session.start({
      'token': 'token-1',
      'user': {
        'user_id': 1,
        'full_name': 'Sara Ali',
        'email': 'sara@nile.edu',
        'role': rep ? 'club_representative' : 'student',
        'student_id': rep ? null : 'S100',
        'university_id': 1,
        'club_id': rep ? 1 : null,
        'club_status': rep ? 'approved' : null,
      },
    });

    Iterable<http.Request> sent(String method) =>
        backend.requests.where((r) => r.method == method);

    testWidgets('the list shows server clubs, filters and searches', (t) async {
      await logIn(rep: false);
      backend
        ..addClub('Innovation Society', members: 642)
        ..addClub('Design Collective', category: 'Arts', members: 1)
        ..addClub('Chess Club', category: null, members: 3);
      await openAt(t, Routes.clubs);

      for (final text in [
        'All clubs', 'Technology', 'Arts', 'Social', // chips from /categories
        '3 clubs',
        'Technology · 642 members',
        'Arts · 1 member',
        '3 members',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }

      await tapText(t, 'Arts');
      expect(backend.requests.last.url.query, 'category=Arts');
      expect(find.text('1 club'), findsOneWidget);
      expect(find.text('Innovation Society'), findsNothing);

      await tapText(t, 'All clubs');
      await t.enterText(find.byType(TextField).first, 'chess');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(backend.requests.last.url.query, 'search=chess');
      expect(find.text('Chess Club'), findsOneWidget);
      expect(find.text('Design Collective'), findsNothing);
    });

    testWidgets('club details shows the club, its events, and follows it', (
      t,
    ) async {
      await logIn(rep: false);
      backend.addClub(
        'Innovation Society',
        members: 642,
        description: 'We bring together thinkers.',
        foundedYear: 2021,
      );
      backend.addUpcomingEvent(
        1,
        'Campus Innovation Summit',
        '2027-12-17T10:00:00',
      );
      await openAt(t, Routes.clubs);
      await tapText(t, 'Innovation Society');

      expect(backend.requests.any((r) => r.url.path == '/api/clubs/1'), isTrue);
      expect(
        backend.requests.any((r) => r.url.query == 'club_id=1&limit=3'),
        isTrue,
      );
      for (final text in [
        'Innovation Society',
        'Technology',
        '642',
        '2021',
        'We bring together thinkers.',
        'DEC 17 · 10:00 AM',
        'Campus Innovation Summit',
        'Innovation Society · Free',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }

      await tapText(t, 'Follow club');
      expect(sent('POST').single.url.path, '/api/clubs/1/follow');
      expect(find.text('643'), findsOneWidget);
      expect(find.text('Following'), findsOneWidget);

      await tapText(t, 'Following');
      expect(sent('DELETE').single.url.path, '/api/clubs/1/follow');
      expect(find.text('642'), findsOneWidget);
      expect(find.text('Follow club'), findsOneWidget);
    });

    testWidgets('club details hides empty sections', (t) async {
      await logIn(rep: false);
      backend.addClub('Quiet Club');
      await openAt(t, Routes.clubs);
      await tapText(t, 'Quiet Club');
      expect(find.text('–'), findsOneWidget); // no founding year
      expect(find.text('Built for the curious'), findsNothing);
      expect(find.text('Upcoming events'), findsNothing);
    });

    testWidgets('club profile loads the club and saves changes', (t) async {
      await logIn(rep: true);
      backend.addClub(
        'Innovation Society',
        description: 'We bring together thinkers.',
        contactEmail: 'innovation@nile.edu',
        socialLink: '@nile.innovation',
      );
      await openAt(t, Routes.clubProfile);
      for (final text in [
        'Innovation Society',
        'Technology',
        'We bring together thinkers.',
        'innovation@nile.edu',
        '@nile.innovation',
        'Your club profile is visible to all students at Nile University.',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }

      await t.enterText(field('Your club’s name'), 'Innovation Hub');
      await pick(t, 'Technology', 'Social');
      await tapText(t, 'Save changes');

      final put = sent('PUT').single;
      expect(put.url.path, '/api/clubs/1');
      expect(jsonDecode(put.body), {
        'name': 'Innovation Hub',
        'category': 'Social',
        'description': 'We bring together thinkers.',
        'contact_email': 'innovation@nile.edu',
        'social_link': '@nile.innovation',
      });
      expect(find.text('Club profile saved'), findsOneWidget);
    });

    testWidgets('club profile shows server errors', (t) async {
      await logIn(rep: true);
      backend.addClub('Innovation Society');
      await openAt(t, Routes.clubProfile);
      await t.enterText(field('Your club’s name'), '');
      await tapText(t, 'Save changes');
      expect(find.text('Club name is required'), findsOneWidget);
    });

    testWidgets('preview opens the representative’s own club', (t) async {
      await logIn(rep: true);
      backend.addClub('Innovation Society', members: 7);
      await openAt(t, Routes.clubProfile);
      await tapText(t, 'Preview');
      expect(find.text('Club details'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
    });
  });

  group('club events', () {
    setUp(() async {
      await Session.start({
        'token': 'token-5',
        'user': {
          'user_id': 5,
          'full_name': 'Rep',
          'email': 'rep@nile.edu',
          'role': 'club_representative',
          'student_id': null,
          'university_id': 1,
          'club_id': 2,
          'club_status': 'approved',
        },
      });
    });

    final trash = find.byWidgetPredicate(
      (w) => w is AppIcon && w.name == 'trash',
    );
    String day(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    testWidgets('manage events shows each tab from the server', (t) async {
      backend
        ..addEvent('Campus Innovation Summit', registered: 248, capacity: 300)
        ..addEvent('Open Mic', status: 'draft');
      await openAt(t, Routes.manageEvents);
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/clubs/2/events?status=published',
      );
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
      expect(find.text('248 / 300 registered'), findsOneWidget);
      expect(find.text('JAN 10 · 10:00 AM'), findsOneWidget);
      expect(find.text('Open Mic'), findsNothing);

      await tapText(t, 'Drafts');
      expect(backend.requests.last.url.query, 'status=draft');
      expect(find.text('Open Mic'), findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('0 registered'), findsOneWidget);
    });

    testWidgets('create event sends the form and the list reloads', (t) async {
      await openAt(t, Routes.manageEvents);
      await tapText(t, '+  Create event');
      await t.enterText(field('Give your event a great name'), 'Hack Night');
      await pick(t, 'Choose a category', 'Arts');
      await tapText(t, 'Select date');
      await tapText(t, 'OK');
      await tapText(t, 'Start – end');
      await tapText(t, 'OK'); // start: 10:00
      await tapText(t, 'OK'); // end: also 10:00
      await t.enterText(field('Number of spots'), '50');
      await tapText(t, 'Publish event');

      final today = day(DateTime.now());
      final post = backend.requests.firstWhere((r) => r.method == 'POST');
      expect(jsonDecode(post.body), {
        'title': 'Hack Night',
        'description': '',
        'category': 'Arts',
        'event_date': '${today}T10:00:00',
        'end_date': '${today}T10:00:00',
        'location': '',
        'capacity': 50,
        'price': 0,
        'status': 'published',
      });
      expect(find.text('Manage events'), findsOneWidget);
      expect(find.text('Hack Night'), findsOneWidget);
      expect(find.text('0 / 50 registered'), findsOneWidget);
    });

    testWidgets('save draft sends status draft', (t) async {
      await openAt(t, Routes.manageEvents);
      await tapText(t, '+  Create event');
      await t.enterText(field('Give your event a great name'), 'Later');
      await tapText(t, 'Select date');
      await tapText(t, 'OK');
      await tapText(t, 'Start – end');
      await tapText(t, 'OK');
      await tapText(t, 'OK');
      await tapText(t, 'Save draft');
      expect(backend.events.single['status'], 'draft');
      expect(find.text('Manage events'), findsOneWidget);
    });

    testWidgets(
      'create event checks the date first, then shows server errors',
      (t) async {
        await openAt(t, Routes.manageEvents);
        await tapText(t, '+  Create event');
        await tapText(t, 'Publish event');
        expect(find.text('Choose a date for the event'), findsOneWidget);
        expect(backend.requests.where((r) => r.method == 'POST'), isEmpty);

        await tapText(t, 'Select date');
        await tapText(t, 'OK');
        await tapText(t, 'Publish event');
        expect(find.text('Choose a start and end time'), findsOneWidget);

        await tapText(t, 'Start – end');
        await tapText(t, 'OK');
        await tapText(t, 'OK');
        await tapText(t, 'Publish event');
        expect(find.text('Title is required'), findsOneWidget);
        expect(find.text('Create an event'), findsOneWidget);
      },
    );

    testWidgets('edit event is pre-filled and sends the changes', (t) async {
      backend.addEvent(
        'Campus Innovation Summit',
        registered: 248,
        capacity: 300,
        location: 'Main Auditorium',
      );
      await openAt(t, Routes.manageEvents);
      await tapText(t, 'Edit event');
      for (final text in [
        'Campus Innovation Summit',
        'Technology',
        'Jan 10, 2027',
        '10 AM – 4 PM',
        'Main Auditorium',
        '300 students',
        '248 students will be notified of important changes.',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      await t.enterText(find.byType(TextField).first, 'Innovation Summit');
      await tapText(t, 'Save changes');

      final put = backend.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.url.path, '/api/events/1');
      expect(jsonDecode(put.body), {
        'title': 'Innovation Summit',
        'description': '',
        'category': 'Technology',
        'event_date': '2027-01-10T10:00:00',
        'end_date': '2027-01-10T16:00:00',
        'location': 'Main Auditorium',
        'capacity': 300,
        'price': 0,
      });
      expect(find.text('Manage events'), findsOneWidget);
      expect(find.text('Innovation Summit'), findsOneWidget);
    });

    testWidgets('a draft is published from edit event', (t) async {
      backend.addEvent('Open Mic', status: 'draft');
      await openAt(t, Routes.manageEvents);
      await tapText(t, 'Drafts');
      await tapText(t, 'Edit event');
      await tapText(t, 'Publish event');
      final put = backend.requests.singleWhere((r) => r.method == 'PUT');
      expect(jsonDecode(put.body)['status'], 'published');
      expect(find.text('Open Mic'), findsNothing); // not a draft any more
    });

    testWidgets('delete event cancels it and goes back to the list', (t) async {
      backend.addEvent('Campus Innovation Summit', registered: 248);
      await openAt(t, Routes.manageEvents);
      await t.tap(trash);
      await t.pumpAndSettle();
      expect(
        find.text(
          'This will permanently remove the event and invalidate all 248 '
          'registered students’ tickets.',
        ),
        findsOneWidget,
      );
      await tapText(t, 'Delete event');

      expect(backend.requests.last.method, 'GET'); // the list reloaded
      expect(
        backend.requests.where((r) => r.method == 'DELETE').single.url.path,
        '/api/events/1',
      );
      expect(find.text('Manage events'), findsOneWidget);
      expect(find.text('Event deleted'), findsOneWidget);
      expect(find.text('Campus Innovation Summit'), findsNothing);
    });

    testWidgets('keep event goes back without deleting', (t) async {
      backend.addEvent('Campus Innovation Summit');
      await openAt(t, Routes.manageEvents);
      await t.tap(trash);
      await t.pumpAndSettle();
      await tapText(t, 'Keep event');
      expect(backend.requests.where((r) => r.method == 'DELETE'), isEmpty);
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
    });
  });

  group('my events', () {
    setUp(() async {
      await Session.start({
        'token': 'token-1',
        'user': {
          'user_id': 1,
          'full_name': 'Alex Morgan',
          'email': 'alex@nile.edu',
          'role': 'student',
          'student_id': '202601248',
          'university_id': 1,
          'club_id': null,
          'club_status': null,
        },
      });
    });

    void addDesignedEvents() {
      backend
        ..addRegistration('Campus Innovation Summit')
        ..addRegistration(
          'Design Jam ’26',
          eventDate: '2026-12-19T14:00:00',
          location: 'Studio B',
        )
        ..addRegistration(
          'Creative Futures Talk',
          eventDate: '2026-11-28T15:00:00',
          past: true,
          attended: true,
        )
        ..addRegistration(
          'Open Studio Workshop',
          eventDate: '2026-11-12T14:00:00',
          past: true,
        )
        ..eventsAttended = 8
        ..clubsExplored = 4;
    }

    Iterable<http.Request> sent(String method) =>
        backend.requests.where((r) => r.method == method);

    testWidgets('upcoming shows the next event, then the others', (t) async {
      addDesignedEvents();
      await openAt(t, Routes.myEvents);
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/registrations/mine?when=upcoming',
      );
      expect(
        find.text('Your next campus moment is December 17.'),
        findsOneWidget,
      );
      expect(find.text('CONFIRMED  ·  DEC 17, 10:00 AM'), findsOneWidget);
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
      expect(find.text('Main Auditorium · Innovation Society'), findsOneWidget);
      expect(find.text('DEC 19 · 2:00 PM'), findsOneWidget);
      expect(find.text('Design Jam ’26'), findsOneWidget);
      expect(find.text('Confirmed · Studio B'), findsOneWidget);
      expect(find.text('Creative Futures Talk'), findsNothing);
    });

    testWidgets('past shows attended and missed events and the numbers', (
      t,
    ) async {
      addDesignedEvents();
      await openAt(t, Routes.myEvents);
      await tapText(t, 'Past');
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/registrations/mine?when=past',
      );
      expect(find.text('Good times, kept here.'), findsOneWidget);
      expect(find.text('NOV 28 · 3:00 PM'), findsOneWidget);
      expect(find.text('Attended · Innovation Society'), findsOneWidget);
      expect(find.text('Missed · Innovation Society'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Campus Innovation Summit'), findsNothing);
    });

    testWidgets('no upcoming events shows no banner', (t) async {
      await openAt(t, Routes.myEvents);
      expect(find.text('You’re on the list.'), findsNothing);
      expect(find.text('Upcoming'), findsOneWidget);
    });

    testWidgets('view QR ticket shows the server ticket', (t) async {
      addDesignedEvents();
      await openAt(t, Routes.myEvents);
      await tapText(t, 'View QR ticket');
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/registrations/41',
      );
      expect(find.text('You’re registered'), findsOneWidget);
      expect(find.text('THU, DEC 17 · 10:00 AM'), findsOneWidget);
      expect(
        find.text('Main Auditorium · Northbridge University'),
        findsOneWidget,
      );
      expect(find.text('Alex Morgan'), findsOneWidget);
      expect(find.text('Student ID 202601248'), findsOneWidget);
      expect(find.text('TKT-2026-000041'), findsOneWidget);
      // The QR is keyed by the text it draws.
      expect(
        t.widget<QrImageView>(find.byType(QrImageView)).key,
        const ValueKey('TKT-2026-000041'),
      );

      await tapText(t, 'View event details');
      expect(find.byType(EventDetailsScreen), findsOneWidget);
      expect(
        ModalRoute.of(t.element(find.byType(EventDetailsScreen)))!
            .settings
            .arguments,
        backend.registrations.first['event']['event_id'],
      );
    });

    testWidgets('the second card opens its own ticket', (t) async {
      addDesignedEvents();
      await openAt(t, Routes.myEvents);
      await tapText(t, 'Design Jam ’26');
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/registrations/42',
      );
      expect(find.text('SAT, DEC 19 · 2:00 PM'), findsOneWidget);
    });

    testWidgets('cancelling sends DELETE and the list reloads', (t) async {
      addDesignedEvents();
      await openAt(t, Routes.myEvents);
      await tapText(t, 'Cancel registration');
      expect(
        find.text('Cancel your registration for Campus Innovation Summit?'),
        findsOneWidget,
      );
      expect(find.text('Thursday, December 17'), findsOneWidget);
      expect(find.text('10:00 AM · Main Auditorium'), findsOneWidget);

      await tapText(t, 'Yes, cancel registration');
      expect(sent('DELETE').single.url.path, '/api/registrations/41');
      expect(find.byType(MyEventsScreen), findsOneWidget);
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/registrations/mine?when=upcoming',
      );
      expect(find.text('Campus Innovation Summit'), findsNothing);
      // Design Jam is now the next event.
      expect(
        find.text('Your next campus moment is December 19.'),
        findsOneWidget,
      );
      expect(find.text('CONFIRMED  ·  DEC 19, 2:00 PM'), findsOneWidget);
    });

    testWidgets('keep my ticket goes back without cancelling', (t) async {
      addDesignedEvents();
      await openAt(t, Routes.myEvents);
      await tapText(t, 'Cancel registration');
      await tapText(t, 'Keep my ticket');
      expect(sent('DELETE'), isEmpty);
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
    });

    testWidgets('a refused cancel shows the server message and stays', (
      t,
    ) async {
      addDesignedEvents();
      await openAt(t, Routes.myEvents);
      await tapText(t, 'Cancel registration');
      backend.registrations.first['past'] = true; // the event has started
      await tapText(t, 'Yes, cancel registration');
      expect(find.text('This event has already started'), findsOneWidget);
      expect(find.text('Can’t make it?'), findsOneWidget);
    });
  });

  group('club dashboard', () {
    setUp(() async {
      await Session.start({
        'token': 'token-5',
        'user': {
          'user_id': 5,
          'full_name': 'Rep',
          'email': 'rep@nile.edu',
          'role': 'club_representative',
          'student_id': null,
          'university_id': 1,
          'club_id': 2,
          'club_status': 'approved',
        },
      });
      backend
        ..addClub('Robotics')
        ..addClub('Innovation Society');
    });

    Map<String, dynamic> designedDashboard({Object? nextEvent}) => {
      'registrations': 1248,
      'registrations_change_percent': 18,
      'attendance_rate': 84.0,
      'attendance_change_points': 6,
      'events_hosted': 12,
      'followers': 642,
      'week_registrations': [12, 20, 15, 34, 28, 41, 25],
      'next_event': nextEvent,
    };

    testWidgets('the dashboard shows the server numbers', (t) async {
      final summit = backend.addEvent(
        'Campus Innovation Summit',
        registered: 248,
        capacity: 300,
        eventDate: '2026-12-17T10:00:00',
      );
      backend.dashboards['semester'] = designedDashboard(nextEvent: summit);
      await openAt(t, Routes.clubOverview);
      expect(
        backend.requests.map((r) => r.url.path),
        containsAll(['/api/clubs/2/dashboard', '/api/clubs/2']),
      );
      expect(find.text('Innovation Society'), findsOneWidget);
      expect(find.text('1,248'), findsOneWidget);
      expect(find.text('↑ 18% this semester'), findsOneWidget);
      expect(find.text('84%'), findsOneWidget);
      expect(find.text('↑ 6 points'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('642'), findsOneWidget);
      expect(find.text('+18%'), findsOneWidget);
      expect(find.text('DEC 17 · 248 / 300 registered'), findsOneWidget);

      // The busiest day (Saturday, 41) is the tallest bar.
      final bars = t
          .widgetList<Container>(
            find.byWidgetPredicate(
              (w) => w is Container && w.constraints?.maxWidth == 22,
            ),
          )
          .map((c) => c.constraints!.maxHeight)
          .toList();
      expect(bars.length, 7);
      expect(bars[5], 86);
      expect(bars[0], closeTo(12 * 86 / 41, 0.01));

      await tapText(t, 'Open QR scanner');
      expect(find.byType(ScannerScreen), findsOneWidget);
      expect(
        ModalRoute.of(t.element(find.byType(ScannerScreen)))!
            .settings
            .arguments,
        isA<Event>().having(
          (e) => e.title,
          'title',
          'Campus Innovation Summit',
        ),
      );
    });

    testWidgets('the period row switches to this month', (t) async {
      backend
        ..dashboards['semester'] = designedDashboard()
        ..dashboards['month'] = {
          ...designedDashboard(),
          'registrations': 90,
          'registrations_change_percent': -5,
          'attendance_change_points': null,
        };
      await openAt(t, Routes.clubOverview);
      await tapText(t, 'This semester');
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/clubs/2/dashboard?period=month',
      );
      expect(find.text('This month'), findsOneWidget);
      expect(find.text('90'), findsOneWidget);
      expect(find.text('↓ 5% this month'), findsOneWidget);
      expect(find.text('−5%'), findsOneWidget);
      expect(find.textContaining('points'), findsNothing);
    });

    testWidgets('no next event hides its card', (t) async {
      backend.dashboards['semester'] = designedDashboard();
      await openAt(t, Routes.clubOverview);
      expect(find.text('Happening next'), findsOneWidget);
      expect(find.text('Open QR scanner'), findsNothing);
    });

    testWidgets('the report shows the latest event that has started', (
      t,
    ) async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      backend
        ..addEvent(
          'Old Talk',
          status: 'completed',
          eventDate: '2026-01-10T10:00:00',
        )
        ..addEvent(
          'Campus Innovation Summit',
          status: 'completed',
          eventDate: toApiDate(yesterday),
          location: 'Main Auditorium',
        )
        ..addEvent('Next Year Fair', eventDate: '2030-01-10T10:00:00');
      backend.attendance[2] = {
        'event_id': 2,
        'title': 'Campus Innovation Summit',
        'registered': 248,
        'attended': 198,
        'absent': 50,
        'attendance_rate': 79.8,
        'most_checked_in_by': '2026-12-17T10:15:00',
      };
      await openAt(t, Routes.reports);
      expect(backend.requests.last.url.path, '/api/events/2/attendance');
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
      expect(
        find.text('${formatEventDay(yesterday)} · Main Auditorium'),
        findsOneWidget,
      );
      expect(find.text('248'), findsOneWidget);
      expect(find.text('198'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);
      expect(find.text('79.8%'), findsOneWidget);
      expect(
        find.text('198 of 248 registered students checked in'),
        findsOneWidget,
      );
      expect(find.text('● Attended  198'), findsOneWidget);
      expect(find.text('○ Absent  50'), findsOneWidget);
      expect(find.text('A strong turnout.'), findsOneWidget);
      expect(
        find.text(
          'Almost 4 in 5 registered students attended. '
          'Most check-ins happened before 10:15 AM.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the report with nobody checked in yet', (t) async {
      backend.addEvent(
        'Quiet Evening',
        status: 'completed',
        eventDate: '2026-01-10T18:00:00',
      );
      backend.attendance[1] = {
        'event_id': 1,
        'title': 'Quiet Evening',
        'registered': 0,
        'attended': 0,
        'absent': 0,
        'attendance_rate': 0,
        'most_checked_in_by': null,
      };
      await openAt(t, Routes.reports);
      expect(find.text('0.0%'), findsOneWidget);
      expect(find.text('A quieter turnout.'), findsOneWidget);
      expect(
        find.text('No registered students checked in yet.'),
        findsOneWidget,
      );
    });

    testWidgets('the report with no events asks for nothing', (t) async {
      await openAt(t, Routes.reports);
      expect(
        backend.requests.where((r) => r.url.path.endsWith('/attendance')),
        isEmpty,
      );
      expect(find.text('Attendance report'), findsOneWidget);
    });
  });

  group('discovery', () {
    setUp(() async {
      await Session.start({
        'token': 'token-1',
        'user': {
          'user_id': 1,
          'full_name': 'Sara Ali',
          'email': 'sara@nile.edu',
          'role': 'student',
          'student_id': '202601248',
          'university_id': 1,
          'club_id': null,
          'club_status': null,
        },
      });
      backend
        ..addClub('Robotics')
        ..addClub('Innovation Society');
      backend.addEvent(
        'Campus Innovation Summit',
        eventDate: '2026-12-17T10:00:00',
        endDate: '2026-12-17T16:00:00',
        location: 'Main Auditorium',
        description: 'Meet student founders.',
        registered: 248,
        capacity: 300,
      );
      backend.addEvent(
        'Design Jam ’26',
        eventDate: '2026-12-19T14:00:00',
        category: 'Arts',
      );
      backend
          .addEvent(
            'Gaming Night',
            eventDate: '2026-12-22T18:00:00',
            category: 'Social',
          )
          .addAll({
            'club_id': 1,
            'club_name': 'Robotics',
            'price': 50,
            'is_free': false,
          });
      backend.addEvent('Hidden Draft', status: 'draft');
    });

    String today() => toApiDate(DateTime.now()).substring(0, 10);
    Uri lastEventsCall() =>
        backend.requests.lastWhere((r) => r.url.path == '/api/events').url;
    final filterIcon = find.byWidgetPredicate(
      (w) => w is AppIcon && w.name == 'filter',
    );

    testWidgets('discover shows the server events and filters by category', (
      t,
    ) async {
      await openAt(t, Routes.discover);
      expect(find.text('NILE UNIVERSITY'), findsOneWidget);
      expect(find.text('Hey Sara, find your next.'), findsOneWidget);
      for (final chip in ['For you', 'Technology', 'Arts', 'Social']) {
        expect(find.text(chip), findsOneWidget);
      }
      expect(lastEventsCall().query, 'limit=4');
      // The first event is the spotlight, the others are coming up.
      expect(find.text('THU, DEC 17 · 10:00 AM'), findsOneWidget);
      expect(find.text('Main Auditorium  ·  Free entry'), findsOneWidget);
      expect(find.text('Design Jam ’26'), findsOneWidget);
      expect(find.text('Innovation Society · Free'), findsOneWidget);
      expect(find.text('Robotics · Paid'), findsOneWidget);
      expect(find.text('Hidden Draft'), findsNothing);

      await tapText(t, 'Arts');
      expect(lastEventsCall().queryParameters, {
        'category': 'Arts',
        'limit': '4',
      });
      expect(find.text('Design Jam ’26'), findsOneWidget);
      expect(find.text('Campus Innovation Summit'), findsNothing);
    });

    testWidgets('search types, uses the chips and counts the results', (
      t,
    ) async {
      await openAt(t, Routes.search);
      expect(find.text('Upcoming events'), findsOneWidget);
      expect(find.text('3 events'), findsOneWidget);

      await t.enterText(find.byType(TextField), 'gaming');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(lastEventsCall().queryParameters, {'search': 'gaming'});
      expect(find.text('Results for “gaming”'), findsOneWidget);
      expect(find.text('1 event'), findsOneWidget);

      await tapText(t, 'Free');
      expect(lastEventsCall().queryParameters, {
        'search': 'gaming',
        'free': 'true',
      });
      expect(find.text('0 events'), findsOneWidget);

      await tapText(t, 'This month');
      final now = DateTime.now();
      final end = DateTime(now.year, now.month + 1, 0);
      expect(lastEventsCall().queryParameters, {
        'search': 'gaming',
        'date_from': today(),
        'date_to': toApiDate(end).substring(0, 10),
      });
    });

    testWidgets('filter events counts as you choose and applies on show', (
      t,
    ) async {
      await openAt(t, Routes.search);
      await t.tap(filterIcon);
      await t.pumpAndSettle();
      expect(find.text('Show 3 events'), findsOneWidget);
      expect(find.text('Any date'), findsOneWidget);
      // Chips and clubs come from the server.
      expect(find.text('Technology'), findsOneWidget);
      expect(find.text('Robotics'), findsOneWidget);

      await tapText(t, 'Social');
      expect(find.text('Show 1 event'), findsOneWidget);
      await tapText(t, 'Robotics');
      await tapText(t, 'Today');
      expect(find.text('Show 0 events'), findsOneWidget);

      await tapText(t, 'Reset');
      expect(find.text('Show 3 events'), findsOneWidget);
      await tapText(t, 'Arts');
      await tapText(t, 'Show 1 event');

      expect(find.byType(EventDetailsScreen), findsNothing);
      expect(lastEventsCall().queryParameters, {'category': 'Arts'});
      expect(find.text('Design Jam ’26'), findsOneWidget);
      expect(find.text('1 event'), findsOneWidget);

      // Opening the filter again shows what was chosen.
      await t.tap(filterIcon);
      await t.pumpAndSettle();
      expect(find.text('Show 1 event'), findsOneWidget);
    });

    testWidgets('event details shows the event and registers', (t) async {
      await openAt(t, Routes.discover);
      await tapText(t, 'Campus Innovation Summit');
      expect(backend.requests.last.url.path, '/api/events/1');
      expect(find.text('Technology'), findsOneWidget);
      expect(find.text('Free entry'), findsOneWidget);
      expect(find.text('Thu, Dec 17 · 10:00 AM – 4:00 PM'), findsOneWidget);
      expect(find.text('Main Auditorium'), findsOneWidget);
      expect(find.text('About this event'), findsOneWidget);
      expect(find.text('Meet student founders.'), findsOneWidget);
      expect(find.text('248 going · 52 spots left'), findsOneWidget);

      await tapText(t, 'Register for free');
      expect(
        backend.requests.where((r) => r.method == 'POST').single.url.path,
        '/api/events/1/register',
      );
      // The new ticket opens.
      expect(find.text('You’re registered'), findsOneWidget);
      expect(find.text('TKT-2026-000041'), findsOneWidget);

      await t.tap(
        find.byWidgetPredicate((w) => w is AppIcon && w.name == 'chevron_left'),
      );
      await t.pumpAndSettle();
      expect(find.text('249 going · 51 spots left'), findsOneWidget);
      await tapText(t, 'View my ticket');
      expect(backend.requests.where((r) => r.method == 'POST'), hasLength(1));
      expect(find.text('TKT-2026-000041'), findsOneWidget);
    });

    testWidgets('a full event shows the server message', (t) async {
      backend.events.first
        ..['registered_count'] = 300
        ..['spots_left'] = 0;
      await openAt(t, Routes.discover);
      await tapText(t, 'Campus Innovation Summit');
      expect(find.text('300 going · 0 spots left'), findsOneWidget);
      await tapText(t, 'Register for free');
      expect(find.text('This event is full'), findsOneWidget);
      expect(find.byType(EventDetailsScreen), findsOneWidget);
    });

    testWidgets('the club card opens the club', (t) async {
      await openAt(t, Routes.discover);
      await tapText(t, 'Campus Innovation Summit');
      await tapText(t, 'Innovation Society');
      expect(
        backend.requests.last.url.path,
        anyOf('/api/clubs/2', '/api/events'),
      );
      expect(find.text('Follow club'), findsOneWidget);
    });

    test('saving and the saved list', () async {
      expect(await DiscoveryApi.save(1, saved: true), isTrue);
      expect((await DiscoveryApi.saved()).map((e) => e.title), [
        'Campus Innovation Summit',
      ]);
      expect(await DiscoveryApi.save(1, saved: false), isFalse);
      expect(await DiscoveryApi.saved(), isEmpty);
    });
  });

  group('check-in', () {
    setUp(() async {
      await Session.start({
        'token': 'token-5',
        'user': {
          'user_id': 5,
          'full_name': 'Rep',
          'email': 'rep@nile.edu',
          'role': 'club_representative',
          'student_id': null,
          'university_id': 1,
          'club_id': 2,
          'club_status': 'approved',
        },
      });
      backend
        ..addEvent('Later Workshop', eventDate: '2027-03-01T10:00:00')
        ..addEvent(
          'Campus Innovation Summit',
          eventDate: '2026-12-17T10:00:00',
          location: 'Main Auditorium',
        )
        ..addAttendee(2, 'Sara Ali', studentId: '202601248')
        ..addAttendee(
          2,
          'Omar Khaled',
          studentId: '202601100',
          checkedInAt: '2026-12-17T09:38:00',
        )
        ..addAttendee(2, 'Lina Farouk');
    });

    Future<void> enterTicket(WidgetTester t, String code) async {
      await tapText(t, 'Enter ticket ID manually');
      await t.enterText(field('e.g. TKT-2026-A8F3K2'), code);
      await tapText(t, 'Check in');
    }

    Future<void> tapChip(WidgetTester t, String label) async {
      await t.tap(
        find.descendant(of: find.byType(AppChip), matching: find.text(label)),
      );
      await t.pumpAndSettle();
    }

    testWidgets('the scanner shows the next event and its counts', (t) async {
      await openAt(t, Routes.scanner);
      expect(
        backend.requests.map((r) => r.url.toString()),
        containsAll([
          'http://test/api/clubs/2/events?status=published',
          'http://test/api/events/2/attendance',
        ]),
      );
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
      expect(find.text('Dec 17 · Main Auditorium'), findsOneWidget);
      expect(find.text('1 checked in'), findsOneWidget);
      expect(find.text('3 registered'), findsOneWidget);
    });

    testWidgets('a valid ticket opens the success page', (t) async {
      await openAt(t, Routes.scanner);
      await enterTicket(t, '  TKT-2-1 ');
      final sent = backend.requests.singleWhere(
        (r) => r.url.path == '/api/check-in',
      );
      expect(jsonDecode(sent.body), {'ticket_code': 'TKT-2-1', 'event_id': 2});
      expect(find.byType(CheckInSuccessScreen), findsOneWidget);
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.text('Student ID 202601248'), findsOneWidget);
      expect(find.text('Ticket TKT-2-1'), findsOneWidget);
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
      expect(find.text('Checked in Dec 17 at 9:41 AM'), findsOneWidget);

      // Back on the scanner, the counts are asked for again.
      await tapText(t, 'Scan next ticket');
      expect(find.byType(ScannerScreen), findsOneWidget);
      expect(find.text('2 checked in'), findsOneWidget);
    });

    testWidgets('a used ticket opens the already checked in page', (t) async {
      await openAt(t, Routes.scanner);
      await enterTicket(t, 'TKT-2-2');
      expect(find.byType(CheckInUsedScreen), findsOneWidget);
      expect(find.text('Omar Khaled'), findsOneWidget);
      expect(find.text('First check-in: Dec 17 at 9:38 AM'), findsOneWidget);
    });

    testWidgets('an unknown ticket opens the invalid page', (t) async {
      await openAt(t, Routes.scanner);
      await enterTicket(t, 'TKT-9-9');
      expect(find.byType(CheckInInvalidScreen), findsOneWidget);
      expect(
        find.text("This QR code isn't valid for this event."),
        findsOneWidget,
      );
      await tapText(t, 'Try another ticket');
      expect(find.byType(ScannerScreen), findsOneWidget);
    });

    testWidgets('an empty ticket ID sends nothing', (t) async {
      await openAt(t, Routes.scanner);
      await enterTicket(t, '   ');
      expect(
        backend.requests.where((r) => r.url.path == '/api/check-in'),
        isEmpty,
      );
      expect(find.byType(ScannerScreen), findsOneWidget);
    });

    testWidgets('registered students: chips, search and check-in', (t) async {
      await openAt(t, Routes.scanner);
      await enterTicket(t, 'TKT-9-9');
      await tapText(t, 'Find student manually');
      expect(find.byType(RegisteredStudentsScreen), findsOneWidget);
      expect(
        backend.requests.last.url.toString(),
        'http://test/api/events/2/students?status=all&page=1',
      );
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
      expect(find.text('Showing 3 of 3'), findsOneWidget);
      // Sorted by name, like the server.
      final names = ['Lina Farouk', 'Omar Khaled', 'Sara Ali'];
      final ys = [for (final n in names) t.getTopLeft(find.text(n)).dy];
      expect(ys, orderedEquals([...ys]..sort()));
      expect(find.text('ID 202601248'), findsOneWidget);

      await tapChip(t, 'Absent');
      expect(backend.requests.last.url.queryParameters['status'], 'absent');
      expect(find.text('Showing 2 of 2'), findsOneWidget);
      expect(find.text('Omar Khaled'), findsNothing);

      await tapChip(t, 'All students');
      await t.enterText(find.byType(TextField), 'sara');
      await t.pump(const Duration(milliseconds: 350));
      await t.pumpAndSettle();
      expect(backend.requests.last.url.queryParameters['search'], 'sara');
      expect(find.text('Lina Farouk'), findsNothing);

      // Tapping an absent student checks them in, then the list reloads.
      await t.tap(find.text('Sara Ali'));
      await t.pumpAndSettle();
      expect(find.byType(CheckInSuccessScreen), findsOneWidget);
      navigatorKey.currentState!.pop();
      await t.pumpAndSettle();
      expect(find.byType(RegisteredStudentsScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Container),
          matching: find.text('Checked in'),
        ),
        findsWidgets,
      );
      expect(find.text('2'), findsOneWidget); // checked in
      expect(find.text('1'), findsOneWidget); // absent
    });

    testWidgets('load more asks for the next page', (t) async {
      backend.studentPageSize = 2;
      await openAt(t, Routes.scanner);
      await enterTicket(t, 'TKT-2-1');
      await tapText(t, 'View attendance list');
      expect(find.text('Showing 2 of 3'), findsOneWidget);
      await tapText(t, 'Load more students');
      expect(backend.requests.last.url.queryParameters['page'], '2');
      expect(find.text('Showing 3 of 3'), findsOneWidget);
      expect(find.text('Load more students'), findsNothing);
    });
  });

  group('links between screens', () {
    Future<void> logIn({bool rep = false}) => Session.start({
      'token': 'token-1',
      'user': {
        'user_id': 1,
        'full_name': 'Alex Morgan',
        'email': 'alex@nile.edu',
        'role': rep ? 'club_representative' : 'student',
        'student_id': rep ? null : '202601248',
        'university_id': 1,
        'club_id': rep ? 2 : null,
        'club_status': rep ? 'approved' : null,
      },
    });

    setUp(() {
      backend
        ..addClub('Robotics')
        ..addClub('Innovation Society', members: 642);
      backend.addUpcomingEvent(
        2,
        'Campus Innovation Summit',
        '2027-01-10T10:00:00',
      );
      backend.addEvent('Campus Innovation Summit', location: 'Main Auditorium');
    });

    testWidgets('the heart saves the event and Saved events lists it', (
      t,
    ) async {
      await logIn();
      await openAt(t, Routes.profile);
      await tapText(t, 'Saved events');
      expect(find.byType(SearchResultsScreen), findsOneWidget);
      expect(backend.requests.last.url.path, '/api/events/saved');
      expect(find.text('Nothing saved yet.'), findsOneWidget);

      navigatorKey.currentState!.pushNamed(Routes.event, arguments: 1);
      await t.pumpAndSettle();
      final heart = find.byWidgetPredicate(
        (w) => w is AppIcon && w.name == 'heart_small',
      );
      await t.tap(heart);
      await t.pumpAndSettle();
      expect(backend.requests.last.method, 'POST');
      expect(backend.requests.last.url.path, '/api/events/1/save');
      expect(heart, findsNothing);
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      navigatorKey.currentState!.pop();
      await t.pumpAndSettle();
      navigatorKey.currentState!.pushNamed(Routes.savedEvents);
      await t.pumpAndSettle();
      expect(find.text('Campus Innovation Summit'), findsOneWidget);
      expect(find.text('1 event'), findsOneWidget);

      // Unsaving from the details page.
      navigatorKey.currentState!.pushNamed(Routes.event, arguments: 1);
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.favorite));
      await t.pumpAndSettle();
      expect(backend.requests.last.method, 'DELETE');
      expect(backend.events.first['is_saved'], isFalse);
    });

    testWidgets('See all on a club opens its events for students', (t) async {
      await logIn();
      await openAt(t, Routes.clubs);
      await tapText(t, 'Innovation Society');
      await tapText(t, 'See all');
      expect(find.byType(SearchResultsScreen), findsOneWidget);
      final call = backend.requests
          .lastWhere((r) => r.url.path == '/api/events')
          .url;
      expect(call.queryParameters['club_id'], '2');
    });

    testWidgets('See all on their own club opens Manage events for reps', (
      t,
    ) async {
      await logIn(rep: true);
      await openAt(t, Routes.club);
      await tapText(t, 'See all');
      expect(find.text('Manage events'), findsWidgets);
    });

    testWidgets('the report event row switches events', (t) async {
      await logIn(rep: true);
      backend.events.clear();
      backend
        ..addEvent(
          'Old Talk',
          status: 'completed',
          eventDate: '2026-01-10T10:00:00',
        )
        ..addEvent(
          'Spring Fair',
          status: 'completed',
          eventDate: '2026-03-10T10:00:00',
        );
      for (final id in [1, 2]) {
        backend.attendance[id] = {
          'event_id': id,
          'registered': id * 10,
          'attended': id * 5,
          'absent': id * 5,
          'attendance_rate': 50.0,
          'most_checked_in_by': null,
        };
      }
      await openAt(t, Routes.reports);
      expect(find.text('Spring Fair'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      await t.tap(find.text('Spring Fair'));
      await t.pumpAndSettle();
      await t.tap(find.text('Old Talk'));
      await t.pumpAndSettle();
      expect(backend.requests.last.url.path, '/api/events/1/attendance');
      expect(find.text('Old Talk'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
    });
  });
}
