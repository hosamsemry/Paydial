import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/features/budgets/domain/category_budget.dart';
import 'package:money_tracker/features/budgets/domain/cycle_summary.dart';
import 'package:money_tracker/features/reports/domain/cycle_forecast_service.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

void main() {
  const service = CycleForecastService();

  // 30-day cycle: Nov 1 -> Nov 30, 2026
  final cycle = BudgetCycle(
    id: 'c1',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 11, 30),
  );

  TransactionModel makeExpense({
    required String id,
    required int major,
    required DateTime date,
    String? categoryId = 'food',
    String? categoryName = 'Food & Dining',
  }) {
    return TransactionModel(
      id: id,
      type: TransactionType.expense,
      amount: Money.fromMajorUnits(major),
      categoryId: categoryId,
      categoryName: categoryName,
      date: date,
      createdAt: date,
      updatedAt: date,
    );
  }

  CycleSummary makeSummary({
    required List<CategoryBudget> budgets,
    int incomeMajor = 0,
  }) {
    var totalBudget = const Money.zero();
    var totalSpent = const Money.zero();
    var positiveUnused = const Money.zero();
    var overspentCount = 0;
    for (final b in budgets) {
      totalBudget = totalBudget + b.budgetedAmount;
      totalSpent = totalSpent + b.spentAmount;
      if (b.isOverspent) {
        overspentCount++;
      } else {
        positiveUnused = positiveUnused + b.remainingAmount;
      }
    }
    return CycleSummary(
      cycle: cycle,
      totalIncome: Money.fromMajorUnits(incomeMajor),
      totalBudgeted: totalBudget,
      totalSpent: totalSpent,
      netRemainingTotal: totalBudget - totalSpent,
      positiveUnusedTotal: positiveUnused,
      overspentCategoriesCount: overspentCount,
      categoryBudgets: budgets,
    );
  }

  group('CycleForecastService', () {
    test('returns null on Day 1 or outside cycle range', () {
      final summary = makeSummary(
        budgets: [
          CategoryBudget(
            categoryId: 'food',
            categoryName: 'Food & Dining',
            budgetedAmount: Money.fromMajorUnits(3000),
            spentAmount: Money.fromMajorUnits(100),
          ),
        ],
      );
      final txs = [
        makeExpense(id: 't1', major: 100, date: DateTime(2026, 11, 1)),
      ];

      // Day 1 -> suppressed to avoid noisy extrapolation
      expect(
        service.compute(
          cycle: cycle,
          summary: summary,
          cycleTransactions: txs,
          billPaymentTransactionIds: const {},
          committedBills: const Money.zero(),
          today: DateTime(2026, 11, 1),
        ),
        isNull,
      );

      // Outside cycle
      expect(
        service.compute(
          cycle: cycle,
          summary: summary,
          cycleTransactions: txs,
          billPaymentTransactionIds: const {},
          committedBills: const Money.zero(),
          today: DateTime(2026, 12, 1),
        ),
        isNull,
      );
    });

    test('projects on-track surplus and excludes paid bills & Savings from daily burn', () {
      // Day 10 of 30 (20 days left).
      // Pool = 10,000 (Rent 4,000 + Food 6,000); Savings 2,000 excluded.
      // Paid rent bill of 4,000 on Day 2 (should NOT be multiplied across 20 remaining days!).
      // Day-to-day Food spend = 1,000 over 10 days => 100/day => 2,000 more projected.
      // Projected total = 5,000 spent + 2,000 projected = 7,000 => +3,000 surplus!
      final summary = makeSummary(
        incomeMajor: 12000,
        budgets: [
          CategoryBudget(
            categoryId: 'rent',
            categoryName: 'Rent',
            budgetedAmount: Money.fromMajorUnits(4000),
            spentAmount: Money.fromMajorUnits(4000),
          ),
          CategoryBudget(
            categoryId: 'food',
            categoryName: 'Food & Dining',
            budgetedAmount: Money.fromMajorUnits(6000),
            spentAmount: Money.fromMajorUnits(1000),
          ),
          CategoryBudget(
            categoryId: 'sav',
            categoryName: 'Savings',
            budgetedAmount: Money.fromMajorUnits(2000),
            spentAmount: Money.fromMajorUnits(2000),
          ),
        ],
      );

      final txs = [
        makeExpense(
          id: 'bill_rent',
          major: 4000,
          date: DateTime(2026, 11, 2),
          categoryId: 'rent',
          categoryName: 'Rent',
        ),
        makeExpense(
          id: 't_food',
          major: 1000,
          date: DateTime(2026, 11, 5),
          categoryId: 'food',
          categoryName: 'Food & Dining',
        ),
        makeExpense(
          id: 't_sav',
          major: 2000,
          date: DateTime(2026, 11, 3),
          categoryId: 'sav',
          categoryName: 'Savings',
        ),
      ];

      final forecast = service.compute(
        cycle: cycle,
        summary: summary,
        cycleTransactions: txs,
        billPaymentTransactionIds: {'bill_rent'},
        committedBills: const Money.zero(),
        today: DateTime(2026, 11, 10),
      )!;

      expect(forecast.isOnTrack, isTrue);
      expect(forecast.elapsedDays, 10);
      expect(forecast.remainingDaysAfterToday, 20);
      expect(forecast.dailyBurnRate, Money.fromMajorUnits(100));
      expect(forecast.projectedTotalSpend, Money.fromMajorUnits(7000));
      expect(forecast.projectedSurplus, Money.fromMajorUnits(3000));
      expect(forecast.atRiskCategories, isEmpty);
    });

    test('projects shortfall with committed bills, runway days, and daily cap', () {
      // Day 10 of 30 (20 days left).
      // Pool = 6,000. Spent day-to-day = 2,000 => burn = 200/day => 4,000 more projected.
      // Plus 1,000 committed unpaid bill => projected total = 7,000 => 1,000 shortfall.
      // Free remaining = 6,000 - 2,000 - 1,000 = 3,000.
      // At 200/day => 15 days until zero => runs out Nov 25 => 5 days before Nov 30.
      // Recommended daily cap = 3,000 / 20 = 150/day.
      final summary = makeSummary(
        budgets: [
          CategoryBudget(
            categoryId: 'food',
            categoryName: 'Food & Dining',
            budgetedAmount: Money.fromMajorUnits(6000),
            spentAmount: Money.fromMajorUnits(2000),
          ),
        ],
      );
      final txs = [
        makeExpense(id: 't1', major: 1000, date: DateTime(2026, 11, 4)),
        makeExpense(id: 't2', major: 1000, date: DateTime(2026, 11, 8)),
      ];

      final forecast = service.compute(
        cycle: cycle,
        summary: summary,
        cycleTransactions: txs,
        billPaymentTransactionIds: const {},
        committedBills: Money.fromMajorUnits(1000),
        today: DateTime(2026, 11, 10),
      )!;

      expect(forecast.isProjectedShortfall, isTrue);
      expect(forecast.projectedShortfall, Money.fromMajorUnits(1000));
      expect(forecast.daysBeforePayday, 5);
      expect(forecast.projectedRunOutDate, DateTime(2026, 11, 25));
      expect(forecast.recommendedDailyCap, Money.fromMajorUnits(150));
    });

    test('detects early category burn-rate risk well before 80% threshold', () {
      // Day 5 of 30 (25 days left).
      // Overall pool = 10,000 (on track overall).
      // Food budget = 2,000, spent = 1,000 (only 50% — NearLimit doesn't fire yet!).
      // Burn = 200/day => remaining 1,000 lasts 5 days => runs out Nov 10 (20 days early!).
      // Suggested cap = 1,000 / 25 = 40/day.
      final summary = makeSummary(
        budgets: [
          CategoryBudget(
            categoryId: 'food',
            categoryName: 'Food & Dining',
            budgetedAmount: Money.fromMajorUnits(2000),
            spentAmount: Money.fromMajorUnits(1000),
          ),
          CategoryBudget(
            categoryId: 'other',
            categoryName: 'Shopping',
            budgetedAmount: Money.fromMajorUnits(8000),
            spentAmount: const Money.zero(),
          ),
        ],
      );
      final txs = [
        makeExpense(id: 't1', major: 600, date: DateTime(2026, 11, 2)),
        makeExpense(id: 't2', major: 400, date: DateTime(2026, 11, 4)),
      ];

      final forecast = service.compute(
        cycle: cycle,
        summary: summary,
        cycleTransactions: txs,
        billPaymentTransactionIds: const {},
        committedBills: const Money.zero(),
        today: DateTime(2026, 11, 5),
      )!;

      expect(forecast.isOnTrack, isTrue);
      expect(forecast.atRiskCategories, hasLength(1));
      final foodRisk = forecast.atRiskCategories.first;
      expect(foodRisk.categoryId, 'food');
      expect(foodRisk.daysBeforePayday, 20);
      expect(foodRisk.suggestedDailyCap, Money.fromMajorUnits(40));
    });

    test('treats a manual one-off Rent payment as fixed (not daily burn)', () {
      // Day 3 of 30 (27 days left).
      // User paid Rent = 4,000 (1 tx, 80% of 5,000 Rent budget) manually (NOT via Bills),
      // plus 2 small Food expenses totaling 300 (100/day).
      // Rent must NOT appear in atRiskCategories and must NOT inflate dailyBurnRate!
      final summary = makeSummary(
        budgets: [
          CategoryBudget(
            categoryId: 'rent',
            categoryName: 'Rent',
            budgetedAmount: Money.fromMajorUnits(5000),
            spentAmount: Money.fromMajorUnits(4000),
          ),
          CategoryBudget(
            categoryId: 'food',
            categoryName: 'Food & Dining',
            budgetedAmount: Money.fromMajorUnits(5000),
            spentAmount: Money.fromMajorUnits(300),
          ),
        ],
      );
      final txs = [
        makeExpense(
          id: 'rent_manual',
          major: 4000,
          date: DateTime(2026, 11, 2),
          categoryId: 'rent',
          categoryName: 'Rent',
        ),
        makeExpense(id: 'f1', major: 150, date: DateTime(2026, 11, 1)),
        makeExpense(id: 'f2', major: 150, date: DateTime(2026, 11, 3)),
      ];

      final forecast = service.compute(
        cycle: cycle,
        summary: summary,
        cycleTransactions: txs,
        billPaymentTransactionIds: const {},
        committedBills: const Money.zero(),
        today: DateTime(2026, 11, 3),
      )!;

      expect(forecast.dailyBurnRate, Money.fromMajorUnits(100));
      // Projected total = 4,300 already spent + 100 * 27 = 7,000 vs 10,000 pool => +3,000 surplus
      expect(forecast.isOnTrack, isTrue);
      expect(forecast.projectedSurplus, Money.fromMajorUnits(3000));
      expect(forecast.atRiskCategories, isEmpty);
    });

    test('detectFixedCategories identifies once-per-cycle categories from history', () {
      final priorCycle1 = [
        makeExpense(
          id: 'p1_rent',
          major: 4000,
          date: DateTime(2026, 10, 2),
          categoryId: 'rent',
          categoryName: 'Rent',
        ),
        makeExpense(id: 'p1_f1', major: 100, date: DateTime(2026, 10, 2)),
        makeExpense(id: 'p1_f2', major: 120, date: DateTime(2026, 10, 5)),
      ];
      final priorCycle2 = [
        makeExpense(
          id: 'p2_rent',
          major: 4000,
          date: DateTime(2026, 9, 3),
          categoryId: 'rent',
          categoryName: 'Rent',
        ),
      ];

      final fixed = CycleForecastService.detectFixedCategories(
        priorCycleTransactions: [priorCycle1, priorCycle2],
        recurringBillCategoryIds: {'internet'},
      );

      expect(fixed, contains('rent'));
      expect(fixed, contains('internet'));
      expect(fixed, isNot(contains('food')));

      // A category appearing once in only a single prior cycle must NOT be branded fixed.
      final singleCycleOnly = CycleForecastService.detectFixedCategories(
        priorCycleTransactions: [
          [makeExpense(id: 'only1', major: 100, date: DateTime(2026, 10, 29), categoryId: 'coffee', categoryName: 'Coffee')],
        ],
      );
      expect(singleCycleOnly, isNot(contains('coffee')));
    });

    test('never flags Rent, Arabic إيجار, or Subscriptions even with multiple payments', () {
      final summary = makeSummary(
        budgets: [
          CategoryBudget(
            categoryId: 'rent',
            categoryName: 'Rent',
            budgetedAmount: Money.fromMajorUnits(5000),
            spentAmount: Money.fromMajorUnits(3500),
          ),
          CategoryBudget(
            categoryId: 'sub',
            categoryName: 'AI Subscription',
            budgetedAmount: Money.fromMajorUnits(1000),
            spentAmount: Money.fromMajorUnits(700),
          ),
          CategoryBudget(
            categoryId: 'food',
            categoryName: 'Food',
            budgetedAmount: Money.fromMajorUnits(4000),
            spentAmount: Money.fromMajorUnits(300),
          ),
        ],
      );
      final txs = [
        // Two Rent payments on different days (e.g., partial rent + maintenance)
        makeExpense(
          id: 'r1',
          major: 2500,
          date: DateTime(2026, 11, 2),
          categoryId: 'rent',
          categoryName: 'Rent',
        ),
        makeExpense(
          id: 'r2',
          major: 1000,
          date: DateTime(2026, 11, 4),
          categoryId: 'rent',
          categoryName: 'Rent',
        ),
        // Two AI Subscription payments on different days
        makeExpense(
          id: 's1',
          major: 400,
          date: DateTime(2026, 11, 1),
          categoryId: 'sub',
          categoryName: 'AI Subscription',
        ),
        makeExpense(
          id: 's2',
          major: 300,
          date: DateTime(2026, 11, 3),
          categoryId: 'sub',
          categoryName: 'AI Subscription',
        ),
        makeExpense(id: 'f1', major: 150, date: DateTime(2026, 11, 2)),
        makeExpense(id: 'f2', major: 150, date: DateTime(2026, 11, 4)),
      ];

      final forecast = service.compute(
        cycle: cycle,
        summary: summary,
        cycleTransactions: txs,
        billPaymentTransactionIds: const {},
        committedBills: const Money.zero(),
        today: DateTime(2026, 11, 5),
      )!;

      // Only Food (300 / 5 days = 60/day) counts as daily burn.
      expect(forecast.dailyBurnRate, Money.fromMajorUnits(60));
      expect(forecast.atRiskCategories, isEmpty);
      expect(CycleForecastService.isFixedExpenseCategoryName('إيجار'), isTrue);
      expect(CycleForecastService.isFixedExpenseCategoryName('اشتراكات ذكاء اصطناعي'), isTrue);
      expect(CycleForecastService.isFixedExpenseCategoryName('Food'), isFalse);
    });

    test('requires spending on at least 2 distinct days before flagging a category', () {
      final summary = makeSummary(
        budgets: [
          CategoryBudget(
            categoryId: 'shop',
            categoryName: 'Shopping',
            budgetedAmount: Money.fromMajorUnits(2000),
            spentAmount: Money.fromMajorUnits(1200),
          ),
          CategoryBudget(
            categoryId: 'food',
            categoryName: 'Food',
            budgetedAmount: Money.fromMajorUnits(8000),
            spentAmount: Money.fromMajorUnits(200),
          ),
        ],
      );
      // Both Shopping transactions happened on the same single day (Nov 2).
      final txs = [
        makeExpense(
          id: 'sh1',
          major: 600,
          date: DateTime(2026, 11, 2),
          categoryId: 'shop',
          categoryName: 'Shopping',
        ),
        makeExpense(
          id: 'sh2',
          major: 600,
          date: DateTime(2026, 11, 2),
          categoryId: 'shop',
          categoryName: 'Shopping',
        ),
        makeExpense(id: 'f1', major: 200, date: DateTime(2026, 11, 3)),
      ];

      final forecast = service.compute(
        cycle: cycle,
        summary: summary,
        cycleTransactions: txs,
        billPaymentTransactionIds: const {},
        committedBills: const Money.zero(),
        today: DateTime(2026, 11, 4),
      )!;

      expect(forecast.atRiskCategories, isEmpty);
    });
  });
}
