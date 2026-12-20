import 'package:material_ui/material_ui.dart';

import 'routes.dart';
import 'services/api_client.dart';
import 'services/session.dart';
import 'theme/app_theme.dart';

/// Lets code outside the widget tree change screens (used on 401).
final navigatorKey = GlobalKey<NavigatorState>();

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // An expired or wrong token: forget it and go back to log in.
    ApiClient.instance.onUnauthorized = () async {
      await Session.clear();
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        Routes.login,
        (_) => false,
      );
    };
    return MaterialApp(
      title: 'Campusly',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: appTheme,
      initialRoute: Routes.splash,
      routes: appRoutes,
    );
  }
}
