import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';
import 'package:paydial/features/reports/presentation/widgets/report_budget_vs_actual_section.dart';
import 'package:paydial/features/reports/presentation/widgets/report_cycle_over_cycle_section.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

void main() {
  final decCycle = BudgetCycle(
    id: 'dec',
    startDate: DateTime(2026, 12, 1),
    endDate: DateTime(2026, 12, 31),
  );
  final novCycle = BudgetCycle(
    id: 'nov',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 11, 30),
  );

  final currentSummary = CycleSummary(
    cycle: decCycle,
    totalIncome: const Money.fromMinorUnits(2500000),
    totalBudgeted: const Money.fromMinorUnits(1000000),
    totalSpent: const Money.fromMinorUnits(750000),
    positiveUnusedTotal: const Money.fromMinorUnits(350000),
    netRemainingTotal: const Money.fromMinorUnits(250000),
    overspentCategoriesCount: 1,
    categoryBudgets: const [
      CategoryBudget(
        categoryId: 'cat-low',
        categoryName: 'Transport',
        budgetedAmount: Money.fromMinorUnits(400000),
        spentAmount: Money.fromMinorUnits(100000), // 25%
      ),
      CategoryBudget(
        categoryId: 'cat-over',
        categoryName: 'Food',
        budgetedAmount: Money.fromMinorUnits(300000),
        spentAmount: Money.fromMinorUnits(450000), // 150%, overspent
      ),
      CategoryBudget(
        categoryId: 'cat-mid',
        categoryName: 'Utilities',
        budgetedAmount: Money.fromMinorUnits(300000),
        spentAmount: Money.fromMinorUnits(200000), // 67%
      ),
    ],
  );

  final prevSummary = CycleSummary(
    cycle: novCycle,
    totalIncome: const Money.fromMinorUnits(2200000),
    totalBudgeted: const Money.fromMinorUnits(1000000),
    totalSpent: const Money.fromMinorUnits(600000),
    positiveUnusedTotal: const Money.fromMinorUnits(400000),
    netRemainingTotal: const Money.fromMinorUnits(400000),
    overspentCategoriesCount: 0,
    categoryBudgets: const [
      CategoryBudget(
        categoryId: 'cat-over',
        categoryName: 'Food',
        budgetedAmount: Money.fromMinorUnits(300000),
        spentAmount: Money.fromMinorUnits(300000),
      ),
      CategoryBudget(
        categoryId: 'cat-mid',
        categoryName: 'Utilities',
        budgetedAmount: Money.fromMinorUnits(300000),
        spentAmount: Money.fromMinorUnits(300000),
      ),
    ],
  );

  testWidgets(
    'ReportCycleOverCycleSection renders spaciously at 320px without overflow',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            previousCycleProvider(decCycle).overrideWith((_) async => novCycle),
            cycleSummaryProvider(novCycle).overrideWith((_) async => prevSummary),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 320,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: ReportCycleOverCycleSection(
                      activeCycle: decCycle,
                      currentSummary: currentSummary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('25,000.00 EGP'), findsOneWidget);
      expect(find.text('7,500.00 EGP'), findsOneWidget);
      expect(find.text('+2,500.00 EGP'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Utilities'), findsOneWidget);
    },
  );

  testWidgets(
    'ReportBudgetVsActualSection shows utilization bar, sorts overspent first, and opens transaction sheet on tap',
    (tester) async {
      final sampleTxs = [
        TransactionModel(
          id: 'tx-1',
          type: TransactionType.expense,
          amount: const Money.fromMinorUnits(150000),
          categoryId: 'cat-over',
          categoryName: 'Food',
          date: DateTime(2026, 12, 10),
          note: 'Family dinner',
          createdAt: DateTime(2026, 12, 10),
          updatedAt: DateTime(2026, 12, 10),
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionsForCycleProvider(
              decCycle,
            ).overrideWith((_) async => sampleTxs),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ReportBudgetVsActualSection(summary: currentSummary),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Overall utilization 75% (7,500 / 10,000)
      expect(find.text('75%'), findsOneWidget);

      // Overspent (Food) is sorted above Utilities (67%) and Transport (25%)
      final foodY = tester
          .getTopLeft(find.byKey(const ValueKey('budget_actual_card_cat-over')))
          .dy;
      final utilY = tester
          .getTopLeft(find.byKey(const ValueKey('budget_actual_card_cat-mid')))
          .dy;
      final transportY = tester
          .getTopLeft(find.byKey(const ValueKey('budget_actual_card_cat-low')))
          .dy;
      expect(foodY, lessThan(utilY));
      expect(utilY, lessThan(transportY));

      // Tapping Food opens its transactions bottom sheet
      await tester.tap(
        find.byKey(const ValueKey('budget_actual_card_cat-over')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('budget_category_sheet_cat-over')),
        findsOneWidget,
      );
      expect(find.text('Family dinner'), findsOneWidget);
    },
  );
}
