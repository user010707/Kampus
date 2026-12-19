import 'package:material_ui/material_ui.dart';

import 'core/widgets/club_bottom_nav.dart';
import 'core/widgets/empty_state_widget.dart';
import 'core/widgets/error_widget.dart';
import 'core/widgets/student_bottom_nav.dart';

abstract final class AppRouter {
  static const homeRoute = '/home';
  static const discoverRoute = '/discover';
  static const eventsRoute = '/events';
  static const ticketsRoute = '/tickets';
  static const studentProfileRoute = '/profile';

  static const clubDashboardRoute = '/club/dashboard';
  static const clubEventsRoute = '/club/events';
  static const clubScanRoute = '/club/scan';
  static const clubMembersRoute = '/club/members';
  static const clubProfileRoute = '/club/profile';

  static const List<String> _studentRoutes = [
    homeRoute,
    discoverRoute,
    eventsRoute,
    ticketsRoute,
    studentProfileRoute,
  ];

  static const List<String> _clubRoutes = [
    clubDashboardRoute,
    clubEventsRoute,
    clubScanRoute,
    clubMembersRoute,
    clubProfileRoute,
  ];

  static const Map<String, (String, bool, int)> _routeDetails = {
    homeRoute: ('Home', false, 0),
    discoverRoute: ('Discover', false, 1),
    eventsRoute: ('Events', false, 2),
    ticketsRoute: ('Tickets', false, 3),
    studentProfileRoute: ('Profile', false, 4),
    clubDashboardRoute: ('Dashboard', true, 0),
    clubEventsRoute: ('Events', true, 1),
    clubScanRoute: ('Scan tickets', true, 2),
    clubMembersRoute: ('Members', true, 3),
    clubProfileRoute: ('Club profile', true, 4),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final details = _routeDetails[settings.name];
    if (details == null) {
      return null;
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => _AppShellPage(
        title: details.$1,
        isClub: details.$2,
        selectedIndex: details.$3,
      ),
    );
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Page not found')),
        body: const AppErrorWidget(
          title: 'Page not found',
          message: 'The page you requested is not available.',
        ),
      ),
    );
  }

  static Widget get home =>
      const _AppShellPage(title: 'Home', isClub: false, selectedIndex: 0);
}

class _AppShellPage extends StatelessWidget {
  const _AppShellPage({
    required this.title,
    required this.isClub,
    required this.selectedIndex,
  });

  final String title;
  final bool isClub;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final routes = isClub ? AppRouter._clubRoutes : AppRouter._studentRoutes;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyStateWidget(
        title: title,
        message: 'Your ${title.toLowerCase()} content will appear here.',
        icon: isClub ? Icons.groups_outlined : Icons.school_outlined,
      ),
      bottomNavigationBar: isClub
          ? ClubBottomNav(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                Navigator.of(context)
                    .pushReplacementNamed<void, void>(routes[index]);
              },
            )
          : StudentBottomNav(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                Navigator.of(context)
                    .pushReplacementNamed<void, void>(routes[index]);
              },
            ),
    );
  }
}
