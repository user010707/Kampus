import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/routes.dart';
import 'package:frontend/services/api_client.dart';
import 'package:frontend/services/session.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/common.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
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

    expect(backend.lastBody(), {
      'full_name': 'Sara Ali',
      'email': 'sara@nile.edu',
      'student_id': 'S100',
      'university_id': 1,
      'password': 'secret123',
    });
    expect(find.text('DiscoverScreen'), findsOneWidget);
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

    expect(backend.lastBody()['university_id'], 1);
    expect(backend.lastBody()['club_role'], 'President');
    expect(find.text('ClubDashboardScreen'), findsOneWidget);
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
    expect(find.text('ClubDashboardScreen'), findsOneWidget);
    expect(backend.requests.last.headers['Authorization'], isNull);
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
      expect(find.text('DiscoverScreen'), findsOneWidget);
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
      backend.addUpcomingEvent(1, 'Campus Innovation Summit', '2027-12-17T10:00:00');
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
}
