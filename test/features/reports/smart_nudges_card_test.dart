import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/transaction_providers.dart';
import 'package:money_tracker/features/reports/domain/spending_pattern_service.dart';
import 'package:money_tracker/features/reports/presentation/pattern_providers.dart';
import 'package:money_tracker/features/reports/presentation/widgets/smart_nudges_card.dart';

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const _locales = [Locale('en'), Locale('ar')];

void main() {
  group('SmartNudgesCard', () {
    testWidgets('renders detected nudges and navigates to filtered transactions on inspect', (
      tester,
    ) async {
      final nudges = <SmartNudge>[
        PaceAnomalyNudge(
          id: 'anomaly:tr:nov',
          categoryId: 'tr',
          categoryName: 'Transportation',
          currentSpend: Money.fromMajorUnits(1000),
          historicalAverage: Money.fromMajorUnits(500),
          percentAboveAverage: 100,
          elapsedDays: 10,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          smartNudgesProvider.overrideWith((ref) async => nudges),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('en'),
            home: const Scaffold(body: SmartNudgesCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('smart_nudges_card')), findsOneWidget);
      expect(find.textContaining('Transportation is 100% higher'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nudge_action_anomaly:tr:nov')));
      await tester.pump();

      expect(container.read(categoryFilterProvider), 'tr');
      expect(container.read(currentNavigationIndexProvider), 1);
    });

    testWidgets('masks amounts when hidden and renders Arabic copy cleanly', (
      tester,
    ) async {
      final nudges = <SmartNudge>[
        RecurringBillNudge(
          id: 'bill:we',
          title: 'WE Internet',
          estimatedAmount: Money.fromMajorUnits(450),
          categoryId: 'util',
          categoryName: 'Utilities',
          typicalDayOfMonth: 5,
          cycleCount: 3,
          nextSuggestedDueDate: DateTime(2026, 12, 5),
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            smartNudgesProvider.overrideWith((ref) async => nudges),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('ar'),
            home: const Scaffold(
              body: SmartNudgesCard(isAmountsHidden: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ملاحظات ذكية'), findsOneWidget);
      expect(find.textContaining('••••'), findsOneWidget);
      expect(find.textContaining('450'), findsNothing);
      expect(find.text('إضافة كفاتورة'), findsOneWidget);
    });
  });
}
