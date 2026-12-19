import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/app_router.dart';
import 'package:frontend/core/widgets/app_button.dart';
import 'package:frontend/core/widgets/event_card.dart';

void main() {
  testWidgets('App opens and student navigation changes route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const App());

    expect(find.text('Home'), findsWidgets);
    await tester.tap(find.text('Events').last);
    await tester.pumpAndSettle();

    expect(find.text('Events'), findsWidgets);
    expect(find.text('Your events content will appear here.'), findsOneWidget);
  });

  testWidgets('AppButton calls its handler', (WidgetTester tester) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(label: 'Join event', onPressed: () => pressed = true),
        ),
      ),
    );

    await tester.tap(find.text('Join event'));
    expect(pressed, isTrue);
  });

  testWidgets('EventCard renders each supported variant', (
    WidgetTester tester,
  ) async {
    for (final variant in EventCardVariant.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EventCard(title: 'Campus meetup', variant: variant),
          ),
        ),
      );

      expect(find.text('Campus meetup'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  test('AppRouter exposes student and club navigation routes', () {
    expect(
      AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRouter.eventsRoute),
      ),
      isNotNull,
    );
    expect(
      AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRouter.clubScanRoute),
      ),
      isNotNull,
    );
  });
}
