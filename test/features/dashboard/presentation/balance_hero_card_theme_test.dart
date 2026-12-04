import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/daily_spending_provider.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';
import 'package:paydial/features/dashboard/presentation/widgets/balance_hero_card.dart';

void main() {
  final cycle = BudgetCycle(
    id: 'test-cycle',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 11, 30),
  );

  final summary = CycleSummary(
    cycle: cycle,
    totalIncome: const Money.fromMinorUnits(2500000), // 25,000 EGP
    totalBudgeted: const Money.fromMinorUnits(1000000), // 10,000 EGP
    totalSpent: const Money.fromMinorUnits(400000), // 4,000 EGP
    positiveUnusedTotal: const Money.fromMinorUnits(600000),
    netRemainingTotal: const Money.fromMinorUnits(600000), // 6,000 EGP remaining
    overspentCategoriesCount: 0,
    categoryBudgets: [
      const CategoryBudget(
        categoryId: 'cat-1',
        categoryName: 'Groceries',
        budgetedAmount: Money.fromMinorUnits(1000000),
        spentAmount: Money.fromMinorUnits(400000),
      ),
    ],
  );

  const daily = DailySpendingSummary(
    totalSpentToday: Money.fromMinorUnits(15000), // 150 EGP
    transactionCountToday: 2,
    dailyPace: Money.fromMinorUnits(30000), // 300 EGP
    remainingToday: Money.fromMinorUnits(15000), // 150 EGP
    daysRemainingInCycle: 15,
    isOverDailyPace: false,
    overDailyPaceAmount: Money.zero(),
  );

  Widget buildThemedCard(ThemeData theme) {
    return MaterialApp(
      theme: theme,
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: Center(
          child: BalanceHeroCard(
            cycle: cycle,
            summary: summary,
            daily: daily,
          ),
        ),
      ),
    );
  }

  for (final (mode, theme, primary, secondary, accent) in [
    (
      'Light',
      AppTheme.lightTheme,
      AppColors.heroTextPrimary,
      AppColors.heroTextSecondary,
      AppColors.heroAccent,
    ),
    (
      'Dark',
      AppTheme.darkTheme,
      AppColorsDark.heroTextPrimary,
      AppColorsDark.heroTextSecondary,
      AppColorsDark.heroAccent,
    ),
  ]) {
    testWidgets('$mode mode uses deep editorial hero ink for amounts and luminous accent for the cycle', (tester) async {
      await tester.pumpWidget(buildThemedCard(theme));
      await tester.pumpAndSettle();

      expect(find.byType(BalanceHeroCard), findsOneWidget);

      final remaining = tester.widget<Text>(find.text('+6,000.00 EGP'));
      expect(remaining.style?.color, primary);

      final header = tester.widget<Text>(find.text('REMAINING BUDGET'));
      expect(header.style?.color, secondary);

      // Days remaining in the ring uses the accent so it stands apart from
      // the currency figures.
      final days = tester.widget<Text>(find.text('15'));
      expect(days.style?.color, accent);
      expect(days.style?.color, isNot(remaining.style?.color));
    });
  }

  testWidgets('REMAINING BUDGET label is never truncated on a narrow 320px screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: BalanceHeroCard(
              cycle: cycle,
              summary: summary,
              daily: daily,
              onToggleAmountsVisibility: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final headerFinder = find.text('REMAINING BUDGET');
    expect(headerFinder, findsOneWidget);
    final headerRender = tester.renderObject<RenderBox>(headerFinder);
    // Label gets generous unobstructed horizontal space instead of colliding with the pace pill.
    expect(headerRender.size.width, greaterThan(150));
  });
}
