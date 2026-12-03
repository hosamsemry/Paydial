import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/date/budget_cycle_calculator.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/features/budgets/domain/cycle_summary.dart';
import 'package:money_tracker/features/categories/domain/category.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

/// Per-category burn-rate warning for an envelope that isn't overspent yet,
/// but is burning fast enough to run out before payday.
class CategoryBurnForecast {
  final String categoryId;
  final String categoryName;
  final Money dailyBurnRate;
  final Money suggestedDailyCap;
  final Money projectedOverrun;
  final DateTime projectedRunOutDate;
  final int daysBeforePayday;

  const CategoryBurnForecast({
    required this.categoryId,
    required this.categoryName,
    required this.dailyBurnRate,
    required this.suggestedDailyCap,
    required this.projectedOverrun,
    required this.projectedRunOutDate,
    required this.daysBeforePayday,
  });
}

/// Deterministic end-of-cycle runway and burn-rate forecast for the active cycle.
///
/// Separates day-to-day spending from fixed bill payments and Savings transfers
/// so paying rent on Day 1 doesn't distort the daily burn projection.
class CycleForecast {
  final BudgetCycle cycle;
  final int elapsedDays;
  final int totalDays;
  final int remainingDaysAfterToday;

  /// Average day-to-day spending per elapsed day (excludes bills & Savings).
  final Money dailyBurnRate;

  /// Projected end-of-cycle balance vs spending pool:
  /// >= 0 means projected surplus; < 0 means projected shortfall.
  final Money projectedEndDelta;

  /// Projected total spend by payday (already spent + projected future day-to-day + committed bills).
  final Money projectedTotalSpend;

  /// Spending pool used as baseline (sum of non-Savings budgets, or total income if unbudgeted).
  final Money spendingPool;

  /// When [isProjectedShortfall] is true, how many days before payday the pool runs dry.
  final int? daysBeforePayday;

  /// Estimated calendar date when the spending pool hits zero (only when off-track).
  final DateTime? projectedRunOutDate;

  /// Daily spending cap over the remaining days to finish on budget (only when off-track).
  final Money? recommendedDailyCap;

  /// Non-overspent envelopes burning fast enough to run out before payday (soonest first).
  final List<CategoryBurnForecast> atRiskCategories;

  const CycleForecast({
    required this.cycle,
    required this.elapsedDays,
    required this.totalDays,
    required this.remainingDaysAfterToday,
    required this.dailyBurnRate,
    required this.projectedEndDelta,
    required this.projectedTotalSpend,
    required this.spendingPool,
    this.daysBeforePayday,
    this.projectedRunOutDate,
    this.recommendedDailyCap,
    this.atRiskCategories = const [],
  });

  bool get isOnTrack => !projectedEndDelta.isNegative;
  bool get isProjectedShortfall => projectedEndDelta.isNegative;
  Money get projectedSurplus =>
      isOnTrack ? projectedEndDelta : const Money.zero();
  Money get projectedShortfall => isProjectedShortfall
      ? Money.fromMinorUnits(-projectedEndDelta.inMinorUnits)
      : const Money.zero();
}

/// Pure, deterministic forecasting engine for Paydial cycles.
class CycleForecastService {
  const CycleForecastService();

  /// Minimum elapsed days in the cycle before projecting end-of-cycle pace,
  /// preventing noisy Day-1 extrapolations.
  static const int minElapsedDays = 2;

  /// A category must project at least 110% of its budget to trigger an early
  /// burn-rate warning (avoids nagging over tiny 1–5% variance).
  static const int _categoryOverrunThresholdPercent = 110;

  /// Computes a [CycleForecast] for [cycle] as of [today].
  ///
  /// Returns `null` if:
  /// - [today] is outside [cycle],
  /// - fewer than [minElapsedDays] have elapsed,
  /// - no spending pool (budgets or income) exists, or
  /// - no day-to-day spending has been recorded yet.
  CycleForecast? compute({
    required BudgetCycle cycle,
    required CycleSummary summary,
    required List<TransactionModel> cycleTransactions,
    required Set<String> billPaymentTransactionIds,
    required Money committedBills,
    required DateTime today,
  }) {
    final todayDate = DateTime(today.year, today.month, today.day);
    final start = DateTime(
      cycle.startDate.year,
      cycle.startDate.month,
      cycle.startDate.day,
    );
    final end = DateTime(
      cycle.endDate.year,
      cycle.endDate.month,
      cycle.endDate.day,
    );

    if (todayDate.isBefore(start) || todayDate.isAfter(end)) {
      return null;
    }

    final totalDays = BudgetCycleCalculator.calendarDaysBetween(start, end) + 1;
    final elapsedDays =
        (BudgetCycleCalculator.calendarDaysBetween(start, todayDate) + 1)
            .clamp(1, totalDays);
    final remainingDaysAfterToday = totalDays - elapsedDays;

    if (elapsedDays < minElapsedDays) {
      return null;
    }

    // Spending pool matches todaySpendingSummaryProvider: non-Savings budgets
    // (falling back to cycle income when budgets haven't been allocated yet).
    var nonSavingsBudgetMinor = 0;
    var nonSavingsSpentMinor = 0;
    for (final b in summary.categoryBudgets) {
      if (isSavingsCategoryName(b.categoryName)) continue;
      nonSavingsBudgetMinor += b.budgetedAmount.inMinorUnits;
      nonSavingsSpentMinor += b.spentAmount.inMinorUnits;
    }

    final poolMinor = nonSavingsBudgetMinor > 0
        ? nonSavingsBudgetMinor
        : summary.totalIncome.inMinorUnits;
    if (poolMinor <= 0) {
      return null;
    }

    // Day-to-day expenses up to today (excluding Savings transfers & bill payments).
    var dayToDaySpentMinor = 0;
    final catDayToDayMinor = <String, int>{};

    for (final tx in cycleTransactions) {
      if (tx.type != TransactionType.expense) continue;
      if (billPaymentTransactionIds.contains(tx.id)) continue;
      final catName = tx.categoryName;
      if (catName != null && isSavingsCategoryName(catName)) continue;

      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (txDate.isAfter(todayDate)) continue;

      final amt = tx.amount.inMinorUnits;
      dayToDaySpentMinor += amt;
      final catId = tx.categoryId;
      if (catId != null) {
        catDayToDayMinor[catId] = (catDayToDayMinor[catId] ?? 0) + amt;
      }
    }

    if (dayToDaySpentMinor <= 0 && committedBills.inMinorUnits <= 0) {
      return null;
    }

    final dailyBurnMinor = _divRoundHalfUp(dayToDaySpentMinor, elapsedDays);
    final projectedRemainingDayToDayMinor = remainingDaysAfterToday > 0
        ? _divRoundHalfUp(
            dayToDaySpentMinor * remainingDaysAfterToday,
            elapsedDays,
          )
        : 0;

    final projectedTotalSpendMinor = nonSavingsSpentMinor +
        projectedRemainingDayToDayMinor +
        committedBills.inMinorUnits;
    final projectedEndDeltaMinor = poolMinor - projectedTotalSpendMinor;

    int? daysBeforePayday;
    DateTime? runOutDate;
    Money? recommendedDailyCap;

    if (projectedEndDeltaMinor < 0 && remainingDaysAfterToday > 0) {
      final freeRemainingMinor =
          poolMinor - nonSavingsSpentMinor - committedBills.inMinorUnits;
      if (freeRemainingMinor <= 0) {
        runOutDate = todayDate;
        daysBeforePayday = remainingDaysAfterToday;
        recommendedDailyCap = const Money.zero();
      } else {
        final daysUntilZero =
            dailyBurnMinor > 0 ? freeRemainingMinor ~/ dailyBurnMinor : 0;
        final candidateDate = DateTime(
          todayDate.year,
          todayDate.month,
          todayDate.day + daysUntilZero,
        );
        runOutDate = candidateDate.isAfter(end) ? end : candidateDate;
        final gap = BudgetCycleCalculator.calendarDaysBetween(runOutDate, end);
        daysBeforePayday = gap.clamp(1, remainingDaysAfterToday);
        recommendedDailyCap = Money.fromMinorUnits(
          freeRemainingMinor ~/ remainingDaysAfterToday,
        );
      }
    }

    // Per-category burn-rate early warnings (only for categories NOT already at/over 100%).
    final atRisk = <CategoryBurnForecast>[];
    if (remainingDaysAfterToday > 0) {
      for (final b in summary.categoryBudgets) {
        if (isSavingsCategoryName(b.categoryName)) continue;
        if (b.budgetedAmount.inMinorUnits <= 0) continue;
        if (b.isAtOrOverLimit) continue;

        final catSpentDayToDay = catDayToDayMinor[b.categoryId] ?? 0;
        if (catSpentDayToDay <= 0) continue;

        final projectedCatRemaining = _divRoundHalfUp(
          catSpentDayToDay * remainingDaysAfterToday,
          elapsedDays,
        );
        final projectedCatTotal =
            b.spentAmount.inMinorUnits + projectedCatRemaining;

        // Require >= 110% projected usage to avoid noisy micro-overruns.
        if (projectedCatTotal * 100 <
            b.budgetedAmount.inMinorUnits * _categoryOverrunThresholdPercent) {
          continue;
        }

        final catDailyBurn = _divRoundHalfUp(catSpentDayToDay, elapsedDays);
        if (catDailyBurn <= 0) continue;

        final remainingMinor = b.remainingAmount.inMinorUnits;
        final daysUntilEmpty = remainingMinor ~/ catDailyBurn;
        final catRunOut = DateTime(
          todayDate.year,
          todayDate.month,
          todayDate.day + daysUntilEmpty,
        );
        final clampedRunOut = catRunOut.isAfter(end) ? end : catRunOut;
        final earlyDays =
            BudgetCycleCalculator.calendarDaysBetween(clampedRunOut, end);
        if (earlyDays <= 0) continue;

        atRisk.add(
          CategoryBurnForecast(
            categoryId: b.categoryId,
            categoryName: b.categoryName,
            dailyBurnRate: Money.fromMinorUnits(catDailyBurn),
            suggestedDailyCap: Money.fromMinorUnits(
              remainingMinor ~/ remainingDaysAfterToday,
            ),
            projectedOverrun: Money.fromMinorUnits(
              projectedCatTotal - b.budgetedAmount.inMinorUnits,
            ),
            projectedRunOutDate: clampedRunOut,
            daysBeforePayday: earlyDays.clamp(1, remainingDaysAfterToday),
          ),
        );
      }

      // Soonest to run out (most days early) first; tie-break by larger overrun.
      atRisk.sort((a, b) {
        final byDays = b.daysBeforePayday.compareTo(a.daysBeforePayday);
        if (byDays != 0) return byDays;
        return b.projectedOverrun.compareTo(a.projectedOverrun);
      });
    }

    return CycleForecast(
      cycle: cycle,
      elapsedDays: elapsedDays,
      totalDays: totalDays,
      remainingDaysAfterToday: remainingDaysAfterToday,
      dailyBurnRate: Money.fromMinorUnits(dailyBurnMinor),
      projectedEndDelta: Money.fromMinorUnits(projectedEndDeltaMinor),
      projectedTotalSpend: Money.fromMinorUnits(projectedTotalSpendMinor),
      spendingPool: Money.fromMinorUnits(poolMinor),
      daysBeforePayday: daysBeforePayday,
      projectedRunOutDate: runOutDate,
      recommendedDailyCap: recommendedDailyCap,
      atRiskCategories: atRisk,
    );
  }

  /// Exact integer division rounded half-up (for non-negative values).
  static int _divRoundHalfUp(int numerator, int denominator) {
    return (numerator + (denominator ~/ 2)) ~/ denominator;
  }
}
