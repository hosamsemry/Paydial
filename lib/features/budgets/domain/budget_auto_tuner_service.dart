import 'package:money_tracker/core/date/budget_cycle_calculator.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/features/budgets/domain/category_budget.dart';
import 'package:money_tracker/features/budgets/domain/cycle_summary.dart';
import 'package:money_tracker/features/categories/domain/category.dart';

/// A single envelope adjustment recommended by [BudgetAutoTunerService].
class BudgetAdjustment {
  final String categoryId;
  final String categoryName;
  final Money currentBudget;
  final Money suggestedBudget;
  final Money medianSpend;
  final int overspentCycles;
  final int underusedCycles;
  final int analyzedCycles;

  const BudgetAdjustment({
    required this.categoryId,
    required this.categoryName,
    required this.currentBudget,
    required this.suggestedBudget,
    required this.medianSpend,
    required this.overspentCycles,
    required this.underusedCycles,
    required this.analyzedCycles,
  });

  /// Signed change: positive = increase budget, negative = trim budget.
  Money get delta => suggestedBudget - currentBudget;
  bool get isIncrease => delta.inMinorUnits > 0;
  bool get isDecrease => delta.inMinorUnits < 0;
}

/// A human-friendly zero-sum transfer pairing a chronic underspender with
/// a chronic overspender (e.g. "Move 600 EGP from Shopping → Food").
class BudgetSwapSuggestion {
  final String fromCategoryId;
  final String fromCategoryName;
  final String toCategoryId;
  final String toCategoryName;
  final Money amount;

  const BudgetSwapSuggestion({
    required this.fromCategoryId,
    required this.fromCategoryName,
    required this.toCategoryId,
    required this.toCategoryName,
    required this.amount,
  });
}

/// Full output of [BudgetAutoTunerService.analyze].
class BudgetTunePlan {
  final int analyzedCycleCount;
  final bool hasEnoughHistory;
  final List<BudgetAdjustment> adjustments;
  final List<BudgetSwapSuggestion> swaps;

  const BudgetTunePlan({
    required this.analyzedCycleCount,
    required this.hasEnoughHistory,
    this.adjustments = const [],
    this.swaps = const [],
  });

  bool get hasSuggestions => adjustments.isNotEmpty;
  bool get isAlreadyBalanced => hasEnoughHistory && adjustments.isEmpty;

  /// Sum of all suggested deltas (0 when swaps fully offset increases).
  Money get netDelta {
    var sum = 0;
    for (final a in adjustments) {
      sum += a.delta.inMinorUnits;
    }
    return Money.fromMinorUnits(sum);
  }
}

/// Pure, deterministic budget auto-tuner that compares recent closed cycles'
/// actual median spending against current envelope allocations.
class BudgetAutoTunerService {
  const BudgetAutoTunerService();

  /// Minimum number of valid closed cycles required before suggesting edits.
  static const int minClosedCycles = 2;

  /// Minimum cycle length (days) to count as a full cycle (skips cycles
  /// truncated by a payday start-day change).
  static const int minCycleDays = 25;

  /// Minimum change (50.00 major units) to avoid noisy micro-adjustments.
  static const int _minDeltaMinor = 5000;

  /// Trim suggestions keep a 15% safety cushion above median spending.
  static const int _trimBufferPercent = 115;

  /// Minimum percentage gap between current budget and suggested increase.
  static const int _minIncreaseGapPercent = 10;

  /// Minimum percentage gap between current budget and suggested trim.
  static const int _minTrimGapPercent = 15;

  BudgetTunePlan analyze({
    required List<CategoryBudget> currentBudgets,
    required List<CycleSummary> closedCycleSummaries,
  }) {
    // Only consider full-length closed cycles that actually had spending
    // (ignores empty ghost cycles and short truncated cycles).
    final validClosed = closedCycleSummaries.where((s) {
      final days = BudgetCycleCalculator.calendarDaysBetween(
            s.cycle.startDate,
            s.cycle.endDate,
          ) +
          1;
      return days >= minCycleDays && s.totalSpent.inMinorUnits > 0;
    }).toList();

    final closedCount = validClosed.length;
    if (closedCount < minClosedCycles) {
      return BudgetTunePlan(
        analyzedCycleCount: closedCount,
        hasEnoughHistory: false,
      );
    }

    // Collect actual spending per category across valid closed cycles.
    final spentByCat = <String, List<int>>{};
    for (final summary in validClosed) {
      final cycleMap = <String, int>{};
      for (final b in summary.categoryBudgets) {
        if (isSavingsCategoryName(b.categoryName)) continue;
        cycleMap[b.categoryId] = b.spentAmount.inMinorUnits;
      }
      for (final current in currentBudgets) {
        if (isSavingsCategoryName(current.categoryName)) continue;
        spentByCat
            .putIfAbsent(current.categoryId, () => [])
            .add(cycleMap[current.categoryId] ?? 0);
      }
    }

    final adjustments = <BudgetAdjustment>[];
    final increases = <BudgetAdjustment>[];
    final decreases = <BudgetAdjustment>[];

    for (final current in currentBudgets) {
      if (isSavingsCategoryName(current.categoryName)) continue;
      final samples = spentByCat[current.categoryId];
      if (samples == null || samples.length < minClosedCycles) continue;

      final currentMinor = current.budgetedAmount.inMinorUnits;
      final medianMinor = _exactMedian(samples);
      final nonZeroCount = samples.where((v) => v > 0).length;

      // Compare historical actuals against the CURRENT budget so already-fixed
      // envelopes are never re-suggested based on stale past budgets.
      final overVsCurrent = currentMinor > 0
          ? samples.where((v) => v > currentMinor).length
          : 0;
      final underVsCurrent = currentMinor > 0
          ? samples.where((v) => v > 0 && v * 100 <= currentMinor * 80).length
          : 0;

      // Case 1: Chronic overspender vs current budget, OR unbudgeted active
      // category spent in every analyzed cycle.
      final isChronicOverspender = currentMinor > 0 &&
          overVsCurrent >= minClosedCycles &&
          medianMinor > currentMinor &&
          (medianMinor - currentMinor) * 100 >=
              currentMinor * _minIncreaseGapPercent;

      final isUnbudgetedRegular = currentMinor == 0 &&
          nonZeroCount == samples.length &&
          medianMinor >= _minDeltaMinor;

      if (isChronicOverspender || isUnbudgetedRegular) {
        final targetMinor = roundToNiceMinor(medianMinor);
        final deltaMinor = targetMinor - currentMinor;
        if (deltaMinor >= _minDeltaMinor) {
          final adj = BudgetAdjustment(
            categoryId: current.categoryId,
            categoryName: current.categoryName,
            currentBudget: current.budgetedAmount,
            suggestedBudget: Money.fromMinorUnits(targetMinor),
            medianSpend: Money.fromMinorUnits(medianMinor),
            overspentCycles: overVsCurrent,
            underusedCycles: underVsCurrent,
            analyzedCycles: samples.length,
          );
          adjustments.add(adj);
          increases.add(adj);
          continue;
        }
      }

      // Case 2: Chronic underspender (actually spent > 0 with >= 20% unused
      // across at least 2 closed cycles). Never zero out an inactive/irregular
      // envelope, and never trim more than 50% in a single rebalance.
      if (currentMinor > 0 &&
          medianMinor > 0 &&
          underVsCurrent >= minClosedCycles) {
        final bufferedMinor =
            (medianMinor * _trimBufferPercent + 50) ~/ 100;
        final minFloorMinor = currentMinor ~/ 2;
        final clampedTarget = bufferedMinor < minFloorMinor
            ? minFloorMinor
            : bufferedMinor;
        final targetMinor = roundToNiceMinor(clampedTarget);
        final deltaMinor = currentMinor - targetMinor;
        if (targetMinor > 0 &&
            targetMinor < currentMinor &&
            deltaMinor >= _minDeltaMinor &&
            deltaMinor * 100 >= currentMinor * _minTrimGapPercent) {
          final adj = BudgetAdjustment(
            categoryId: current.categoryId,
            categoryName: current.categoryName,
            currentBudget: current.budgetedAmount,
            suggestedBudget: Money.fromMinorUnits(targetMinor),
            medianSpend: Money.fromMinorUnits(medianMinor),
            overspentCycles: overVsCurrent,
            underusedCycles: underVsCurrent,
            analyzedCycles: samples.length,
          );
          adjustments.add(adj);
          decreases.add(adj);
        }
      }
    }

    // Sort: increases first (largest need first), then decreases (largest trim first).
    increases.sort((a, b) => b.delta.compareTo(a.delta));
    decreases.sort((a, b) => a.delta.compareTo(b.delta)); // most negative first

    final orderedAdjustments = [...increases, ...decreases];

    // Pair chronic underspenders with chronic overspenders into clean zero-sum swaps.
    final swaps = _buildZeroSumSwaps(
      increases: increases,
      decreases: decreases,
    );

    return BudgetTunePlan(
      analyzedCycleCount: closedCount,
      hasEnoughHistory: true,
      adjustments: orderedAdjustments,
      swaps: swaps,
    );
  }

  /// Exact integer median: middle value for odd counts, average of middle two
  /// for even counts.
  static int _exactMedian(List<int> values) {
    final sorted = List<int>.from(values)..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return (sorted[mid - 1] + sorted[mid]) ~/ 2;
  }

  /// Rounds a non-negative minor-unit amount to a human-friendly increment:
  /// - >= 500 major -> nearest 50 major
  /// - 100..499 major -> nearest 25 major
  /// - < 100 major -> nearest 10 major
  static int roundToNiceMinor(int minorUnits) {
    if (minorUnits <= 0) return 0;
    final int step;
    if (minorUnits >= 50000) {
      step = 5000; // 50.00
    } else if (minorUnits >= 10000) {
      step = 2500; // 25.00
    } else {
      step = 1000; // 10.00
    }
    return ((minorUnits + (step ~/ 2)) ~/ step) * step;
  }

  static List<BudgetSwapSuggestion> _buildZeroSumSwaps({
    required List<BudgetAdjustment> increases,
    required List<BudgetAdjustment> decreases,
  }) {
    if (increases.isEmpty || decreases.isEmpty) return const [];

    final remainingNeed = <String, int>{
      for (final inc in increases) inc.categoryId: inc.delta.inMinorUnits,
    };
    final remainingTrim = <String, int>{
      for (final dec in decreases) dec.categoryId: -dec.delta.inMinorUnits,
    };

    final swaps = <BudgetSwapSuggestion>[];
    for (final inc in increases) {
      var need = remainingNeed[inc.categoryId] ?? 0;
      if (need <= 0) continue;

      for (final dec in decreases) {
        final avail = remainingTrim[dec.categoryId] ?? 0;
        if (avail <= 0) continue;

        final transfer = need < avail ? need : avail;
        if (transfer < _minDeltaMinor) continue;

        swaps.add(
          BudgetSwapSuggestion(
            fromCategoryId: dec.categoryId,
            fromCategoryName: dec.categoryName,
            toCategoryId: inc.categoryId,
            toCategoryName: inc.categoryName,
            amount: Money.fromMinorUnits(transfer),
          ),
        );
        need -= transfer;
        remainingNeed[inc.categoryId] = need;
        remainingTrim[dec.categoryId] = avail - transfer;
        if (need < _minDeltaMinor) break;
      }
    }

    return swaps;
  }
}
