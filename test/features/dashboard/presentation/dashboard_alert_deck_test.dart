import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/features/dashboard/presentation/widgets/dashboard_alert_deck.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
  );

  testWidgets('0 alerts renders nothing, 1 alert renders directly without pager', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const DashboardAlertDeck(alerts: [])));
    expect(find.byKey(const ValueKey('dashboard_alert_deck')), findsNothing);

    await tester.pumpWidget(
      wrap(const DashboardAlertDeck(alerts: [Text('Single alert')])),
    );
    expect(find.text('Single alert'), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_alert_deck')), findsNothing);
    expect(find.byKey(const ValueKey('alert_deck_next')), findsNothing);
  });

  testWidgets('2+ alerts renders priority deck with stepper and safe clamping', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const DashboardAlertDeck(
          alerts: [Text('Overspent alert'), Text('Due bill alert')],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('dashboard_alert_deck')), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Overspent alert'), findsOneWidget);
    expect(find.text('Due bill alert'), findsNothing);

    // Step forward to second alert
    await tester.tap(find.byKey(const ValueKey('alert_deck_next')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Due bill alert'), findsOneWidget);

    // Step backward returns to first alert
    await tester.tap(find.byKey(const ValueKey('alert_deck_prev')));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Overspent alert'), findsOneWidget);
  });
}
