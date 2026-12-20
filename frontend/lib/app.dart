import 'package:material_ui/material_ui.dart';

import 'routes.dart';
import 'theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campusly',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: Routes.splash,
      routes: appRoutes,
    );
  }
}
