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

  /// Minimum number of closed cycles required before suggesting budget edits.
  static const int minClosedCycles = 2;

  /// Minimum change (50.00 major units) to avoid noisy micro-adjustments.
  static const int _minDeltaMinor = 5000;

  /// Trim suggestions keep a 10% safety cushion above median spending.
  static const int _trimBufferPercent = 110;

  /// Minimum percentage gap (10%) between current budget and suggested target.
  static const int _minGapPercent = 10;

  BudgetTunePlan analyze({
    required List<CategoryBudget> currentBudgets,
    required List<CycleSummary> closedCycleSummaries,
  }) {
    final closedCount = closedCycleSummaries.length;
    if (closedCount < minClosedCycles) {
      return BudgetTunePlan(
        analyzedCycleCount: closedCount,
        hasEnoughHistory: false,
      );
    }

    // Build per-category history from closed cycles.
    final spentHistory = <String, List<int>>{};
    final overspentCount = <String, int>{};
    final underusedCount = <String, int>{};

    for (final summary in closedCycleSummaries) {
      for (final b in summary.categoryBudgets) {
        if (isSavingsCategoryName(b.categoryName)) continue;
        final spent = b.spentAmount.inMinorUnits;
        final budgeted = b.budgetedAmount.inMinorUnits;
        spentHistory.putIfAbsent(b.categoryId, () => []).add(spent);

        if (budgeted > 0 && spent > budgeted) {
          overspentCount[b.categoryId] = (overspentCount[b.categoryId] ?? 0) + 1;
        }
        // Underused = spent <= 85% of budget (at least 15% left over).
        if (budgeted > 0 && spent * 100 <= budgeted * 85) {
          underusedCount[b.categoryId] = (underusedCount[b.categoryId] ?? 0) + 1;
        }
      }
    }

    final adjustments = <BudgetAdjustment>[];
    final increases = <BudgetAdjustment>[];
    final decreases = <BudgetAdjustment>[];

    for (final current in currentBudgets) {
      if (isSavingsCategoryName(current.categoryName)) continue;
      final samples = spentHistory[current.categoryId];
      if (samples == null || samples.length < minClosedCycles) continue;

      final sorted = List<int>.from(samples)..sort();
      final medianMinor = sorted[sorted.length ~/ 2];
      final currentMinor = current.budgetedAmount.inMinorUnits;
      final overCount = overspentCount[current.categoryId] ?? 0;
      final underCount = underusedCount[current.categoryId] ?? 0;

      // Case 1: Chronic overspender (or unbudgeted category with steady spend)
      if (medianMinor > currentMinor &&
          (overCount >= minClosedCycles ||
              (currentMinor == 0 && medianMinor >= _minDeltaMinor) ||
              (currentMinor > 0 &&
                  (medianMinor - currentMinor) * 100 >=
                      currentMinor * _minGapPercent))) {
        final targetMinor = roundToNiceMinor(medianMinor);
        final deltaMinor = targetMinor - currentMinor;
        if (deltaMinor >= _minDeltaMinor) {
          final adj = BudgetAdjustment(
            categoryId: current.categoryId,
            categoryName: current.categoryName,
            currentBudget: current.budgetedAmount,
            suggestedBudget: Money.fromMinorUnits(targetMinor),
            medianSpend: Money.fromMinorUnits(medianMinor),
            overspentCycles: overCount,
            underusedCycles: underCount,
            analyzedCycles: samples.length,
          );
          adjustments.add(adj);
          increases.add(adj);
          continue;
        }
      }

      // Case 2: Chronic underspender (unused >= 15% in at least 2 closed cycles)
      if (currentMinor > 0 && underCount >= minClosedCycles) {
        final bufferedMinor =
            (medianMinor * _trimBufferPercent + 50) ~/ 100;
        final targetMinor = roundToNiceMinor(bufferedMinor);
        final deltaMinor = currentMinor - targetMinor;
        if (targetMinor < currentMinor &&
            deltaMinor >= _minDeltaMinor &&
            deltaMinor * 100 >= currentMinor * _minGapPercent) {
          final adj = BudgetAdjustment(
            categoryId: current.categoryId,
            categoryName: current.categoryName,
            currentBudget: current.budgetedAmount,
            suggestedBudget: Money.fromMinorUnits(targetMinor),
            medianSpend: Money.fromMinorUnits(medianMinor),
            overspentCycles: overCount,
            underusedCycles: underCount,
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
