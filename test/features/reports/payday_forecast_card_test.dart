import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/features/reports/domain/cycle_forecast_service.dart';
import 'package:money_tracker/features/reports/presentation/forecast_providers.dart';
import 'package:money_tracker/features/reports/presentation/widgets/payday_forecast_card.dart';

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const _locales = [Locale('en'), Locale('ar')];

void main() {
  final cycle = BudgetCycle(
    id: 'c1',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 11, 30),
  );

  group('PaydayForecastCard', () {
    testWidgets('renders shortfall headline, daily cap tip, and category risk', (
      tester,
    ) async {
      final forecast = CycleForecast(
        cycle: cycle,
        elapsedDays: 10,
        totalDays: 30,
        remainingDaysAfterToday: 20,
        dailyBurnRate: Money.fromMajorUnits(200),
        projectedEndDelta: Money.fromMajorUnits(-1000),
        projectedTotalSpend: Money.fromMajorUnits(7000),
        spendingPool: Money.fromMajorUnits(6000),
        daysBeforePayday: 5,
        projectedRunOutDate: DateTime(2026, 11, 25),
        recommendedDailyCap: Money.fromMajorUnits(150),
        atRiskCategories: [
          CategoryBurnForecast(
            categoryId: 'food',
            categoryName: 'Food & Dining',
            dailyBurnRate: Money.fromMajorUnits(120),
            suggestedDailyCap: Money.fromMajorUnits(60),
            projectedOverrun: Money.fromMajorUnits(800),
            projectedRunOutDate: DateTime(2026, 11, 22),
            daysBeforePayday: 8,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          currentCycleForecastProvider.overrideWith((ref) async => forecast),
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
            home: const Scaffold(body: PaydayForecastCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('payday_forecast_card')), findsOneWidget);
      expect(find.textContaining('5 days before payday'), findsOneWidget);
      expect(find.textContaining('150'), findsOneWidget);
      expect(find.textContaining('Food & Dining may run out 8 days early'), findsOneWidget);

      // Tapping an at-risk category focuses it and navigates to Budgets tab (index 2).
      await tester.tap(find.textContaining('Food & Dining'));
      await tester.pump();
      expect(container.read(currentNavigationIndexProvider), 2);
      expect(container.read(focusedBudgetCategoryIdProvider), 'food');
    });

    testWidgets('masks amounts when privacy mode is enabled and renders Arabic RTL', (
      tester,
    ) async {
      final forecast = CycleForecast(
        cycle: cycle,
        elapsedDays: 10,
        totalDays: 30,
        remainingDaysAfterToday: 20,
        dailyBurnRate: Money.fromMajorUnits(100),
        projectedEndDelta: Money.fromMajorUnits(3000),
        projectedTotalSpend: Money.fromMajorUnits(7000),
        spendingPool: Money.fromMajorUnits(10000),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentCycleForecastProvider.overrideWith((ref) async => forecast),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('ar'),
            home: const Scaffold(
              body: PaydayForecastCard(isAmountsHidden: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('••••'), findsWidgets);
      expect(find.textContaining('3,000'), findsNothing);
      expect(find.text('توقعات آخر الشهر'), findsOneWidget);
    });
  });
}
