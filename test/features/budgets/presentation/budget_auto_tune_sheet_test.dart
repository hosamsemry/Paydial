import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/features/budgets/domain/budget_auto_tuner_service.dart';
import 'package:money_tracker/features/budgets/presentation/auto_tune_providers.dart';
import 'package:money_tracker/features/budgets/presentation/widgets/budget_auto_tune_sheet.dart';

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const _locales = [Locale('en'), Locale('ar')];

void main() {
  final cycle = BudgetCycle(
    id: 'nov',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 11, 30),
  );

  group('BudgetAutoTuneSheet', () {
    testWidgets('renders swaps, toggleable adjustments, and updates selected count', (
      tester,
    ) async {
      final plan = BudgetTunePlan(
        analyzedCycleCount: 3,
        hasEnoughHistory: true,
        adjustments: [
          BudgetAdjustment(
            categoryId: 'food',
            categoryName: 'Food',
            currentBudget: Money.fromMajorUnits(2000),
            suggestedBudget: Money.fromMajorUnits(2600),
            medianSpend: Money.fromMajorUnits(2600),
            overspentCycles: 3,
            underusedCycles: 0,
            analyzedCycles: 3,
          ),
          BudgetAdjustment(
            categoryId: 'shop',
            categoryName: 'Shopping',
            currentBudget: Money.fromMajorUnits(2000),
            suggestedBudget: Money.fromMajorUnits(1400),
            medianSpend: Money.fromMajorUnits(1250),
            overspentCycles: 0,
            underusedCycles: 3,
            analyzedCycles: 3,
          ),
        ],
        swaps: [
          BudgetSwapSuggestion(
            fromCategoryId: 'shop',
            fromCategoryName: 'Shopping',
            toCategoryId: 'food',
            toCategoryName: 'Food',
            amount: Money.fromMajorUnits(600),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            budgetAutoTunePlanProvider(cycle).overrideWith((ref) async => plan),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('en'),
            home: Scaffold(body: BudgetAutoTuneSheet(cycle: cycle)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Move'), findsOneWidget);
      expect(find.text('Net change: 0 (fully balanced)'), findsOneWidget);
      expect(find.text('Apply 2 changes'), findsOneWidget);

      // Unchecking one row updates the net delta and button count.
      await tester.tap(find.byKey(const ValueKey('auto_tune_row_shop')));
      await tester.pumpAndSettle();
      expect(find.text('Apply 1 change'), findsOneWidget);
    });

    testWidgets('shows calm Arabic empty state when fewer than 2 closed cycles exist', (
      tester,
    ) async {
      const plan = BudgetTunePlan(
        analyzedCycleCount: 1,
        hasEnoughHistory: false,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            budgetAutoTunePlanProvider(cycle).overrideWith((ref) async => plan),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('ar'),
            home: Scaffold(body: BudgetAutoTuneSheet(cycle: cycle)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تحتاج دورات أكثر'), findsOneWidget);
    });
  });
}
