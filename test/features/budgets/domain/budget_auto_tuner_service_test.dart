import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/features/budgets/domain/budget_auto_tuner_service.dart';
import 'package:money_tracker/features/budgets/domain/category_budget.dart';
import 'package:money_tracker/features/budgets/domain/cycle_summary.dart';

void main() {
  const service = BudgetAutoTunerService();

  CycleSummary makeClosedCycle(String id, List<CategoryBudget> budgets) {
    var totalBudget = const Money.zero();
    var totalSpent = const Money.zero();
    var positiveUnused = const Money.zero();
    var overspent = 0;
    for (final b in budgets) {
      totalBudget = totalBudget + b.budgetedAmount;
      totalSpent = totalSpent + b.spentAmount;
      if (b.isOverspent) {
        overspent++;
      } else {
        positiveUnused = positiveUnused + b.remainingAmount;
      }
    }
    return CycleSummary(
      cycle: BudgetCycle(
        id: id,
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 9, 30),
      ),
      totalIncome: Money.fromMajorUnits(10000),
      totalBudgeted: totalBudget,
      totalSpent: totalSpent,
      netRemainingTotal: totalBudget - totalSpent,
      positiveUnusedTotal: positiveUnused,
      overspentCategoriesCount: overspent,
      categoryBudgets: budgets,
    );
  }

  CategoryBudget cb(String id, String name, int budgetMajor, int spentMajor) {
    return CategoryBudget(
      categoryId: id,
      categoryName: name,
      budgetedAmount: Money.fromMajorUnits(budgetMajor),
      spentAmount: Money.fromMajorUnits(spentMajor),
    );
  }

  group('BudgetAutoTunerService', () {
    test('reports hasEnoughHistory=false with fewer than 2 closed cycles', () {
      final plan = service.analyze(
        currentBudgets: [cb('food', 'Food', 2000, 0)],
        closedCycleSummaries: [
          makeClosedCycle('c1', [cb('food', 'Food', 2000, 2800)]),
        ],
      );

      expect(plan.hasEnoughHistory, isFalse);
      expect(plan.hasSuggestions, isFalse);
      expect(plan.isAlreadyBalanced, isFalse);
    });

    test('pairs chronic overspender with chronic underspender as zero-sum swap', () {
      // Food budgeted 2,000, spent 2,600 / 2,600 / 2,650 -> median 2,600 (+600)
      // Shopping budgeted 2,000, spent 1,200 / 1,200 / 1,200 -> median 1,200 * 1.15 = 1,380 -> rounds to 1,400 (-600)
      // Savings must always be ignored.
      final current = [
        cb('food', 'Food', 2000, 0),
        cb('shop', 'Shopping', 2000, 0),
        cb('sav', 'Savings', 5000, 0),
      ];
      final closed = [
        makeClosedCycle('c1', [
          cb('food', 'Food', 2000, 2600),
          cb('shop', 'Shopping', 2000, 1200),
          cb('sav', 'Savings', 5000, 0),
        ]),
        makeClosedCycle('c2', [
          cb('food', 'Food', 2000, 2600),
          cb('shop', 'Shopping', 2000, 1200),
          cb('sav', 'Savings', 5000, 0),
        ]),
        makeClosedCycle('c3', [
          cb('food', 'Food', 2000, 2650),
          cb('shop', 'Shopping', 2000, 1200),
          cb('sav', 'Savings', 5000, 0),
        ]),
      ];

      final plan = service.analyze(
        currentBudgets: current,
        closedCycleSummaries: closed,
      );

      expect(plan.hasEnoughHistory, isTrue);
      expect(plan.analyzedCycleCount, 3);
      expect(plan.adjustments, hasLength(2));
      expect(plan.adjustments.any((a) => a.categoryId == 'sav'), isFalse);

      final foodAdj = plan.adjustments.firstWhere((a) => a.categoryId == 'food');
      expect(foodAdj.suggestedBudget, Money.fromMajorUnits(2600));
      expect(foodAdj.delta, Money.fromMajorUnits(600));
      expect(foodAdj.overspentCycles, 3);

      final shopAdj = plan.adjustments.firstWhere((a) => a.categoryId == 'shop');
      expect(shopAdj.suggestedBudget, Money.fromMajorUnits(1400));
      expect(shopAdj.delta, Money.fromMajorUnits(-600));
      expect(shopAdj.underusedCycles, 3);

      expect(plan.netDelta, const Money.zero());
      expect(plan.swaps, hasLength(1));
      expect(plan.swaps.first.fromCategoryId, 'shop');
      expect(plan.swaps.first.toCategoryId, 'food');
      expect(plan.swaps.first.amount, Money.fromMajorUnits(600));
    });

    test('uses median so a single outlier spike does not skew budgets', () {
      // Food budgeted 2,000, spent 1,950 / 2,000 / 4,500 (one holiday outlier) -> median 2,000 -> already balanced!
      final current = [cb('food', 'Food', 2000, 0)];
      final closed = [
        makeClosedCycle('c1', [cb('food', 'Food', 2000, 1950)]),
        makeClosedCycle('c2', [cb('food', 'Food', 2000, 2000)]),
        makeClosedCycle('c3', [cb('food', 'Food', 2000, 4500)]),
      ];

      final plan = service.analyze(
        currentBudgets: current,
        closedCycleSummaries: closed,
      );

      expect(plan.isAlreadyBalanced, isTrue);
      expect(plan.adjustments, isEmpty);
    });

    test('roundToNiceMinor rounds to clean human-friendly budget increments', () {
      expect(BudgetAutoTunerService.roundToNiceMinor(143700), 145000); // 1437 -> 1450
      expect(BudgetAutoTunerService.roundToNiceMinor(26100), 25000); // 261 -> 250
      expect(BudgetAutoTunerService.roundToNiceMinor(7300), 7000); // 73 -> 70
    });

    test('ignores empty ghost cycles, truncated cycles, and never zeroes out inactive envelopes', () {
      final truncated = CycleSummary(
        cycle: BudgetCycle(
          id: 'short',
          startDate: DateTime(2026, 10, 1),
          endDate: DateTime(2026, 10, 10), // only 10 days -> truncated
        ),
        totalIncome: Money.fromMajorUnits(5000),
        totalBudgeted: Money.fromMajorUnits(3000),
        totalSpent: Money.fromMajorUnits(500),
        netRemainingTotal: Money.fromMajorUnits(2500),
        positiveUnusedTotal: Money.fromMajorUnits(2500),
        overspentCategoriesCount: 0,
        categoryBudgets: [cb('food', 'Food', 3000, 500)],
      );
      final emptyGhost = makeClosedCycle('ghost', [
        cb('food', 'Food', 3000, 0),
        cb('medical', 'Medical', 1000, 0),
      ]);

      // Only 1 real full cycle + 1 ghost + 1 truncated -> not enough history!
      final planNotEnough = service.analyze(
        currentBudgets: [cb('food', 'Food', 3000, 0), cb('medical', 'Medical', 1000, 0)],
        closedCycleSummaries: [
          makeClosedCycle('real1', [cb('food', 'Food', 3000, 2900), cb('medical', 'Medical', 1000, 0)]),
          truncated,
          emptyGhost,
        ],
      );
      expect(planNotEnough.hasEnoughHistory, isFalse);

      // Even with 2 real full cycles where Medical had 0 spend, Medical is NEVER zeroed out.
      final planNoZero = service.analyze(
        currentBudgets: [cb('food', 'Food', 3000, 0), cb('medical', 'Medical', 1000, 0)],
        closedCycleSummaries: [
          makeClosedCycle('real1', [cb('food', 'Food', 3000, 2950), cb('medical', 'Medical', 1000, 0)]),
          makeClosedCycle('real2', [cb('food', 'Food', 3000, 3000), cb('medical', 'Medical', 1000, 0)]),
        ],
      );
      expect(planNoZero.isAlreadyBalanced, isTrue);
      expect(planNoZero.adjustments, isEmpty);
    });

    test('uses exact 2-cycle median and compares against current budget (not stale old budgets)', () {
      // 2 closed cycles: spent 1,000 and 2,500 -> exact median = 1,750 (NOT 2,500!).
      // Current budget is 2,000 -> must NOT falsely suggest increasing to 2,500.
      final plan = service.analyze(
        currentBudgets: [cb('food', 'Food', 2000, 0)],
        closedCycleSummaries: [
          makeClosedCycle('c1', [cb('food', 'Food', 1000, 1000)]),
          makeClosedCycle('c2', [cb('food', 'Food', 1000, 2500)]),
        ],
      );
      expect(plan.isAlreadyBalanced, isTrue);

      // User already lowered Shopping budget from old 5,000 -> current 2,000, and spent 1,900.
      // Must NOT suggest trimming again based on the stale 5,000 past budget!
      final alreadyFixed = service.analyze(
        currentBudgets: [cb('shop', 'Shopping', 2000, 0)],
        closedCycleSummaries: [
          makeClosedCycle('c1', [cb('shop', 'Shopping', 5000, 1900)]),
          makeClosedCycle('c2', [cb('shop', 'Shopping', 5000, 1950)]),
        ],
      );
      expect(alreadyFixed.isAlreadyBalanced, isTrue);
    });
  });
}
