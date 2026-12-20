import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/routes.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Splash opens onboarding after 2 seconds', (tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('campusly.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('Every route opens without errors', (tester) async {
    for (final route in appRoutes.keys) {
      if (route == Routes.splash) continue;
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(route),
          theme: appTheme,
          routes: appRoutes,
          initialRoute: route,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
    }
  });
}
