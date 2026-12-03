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
/// Separates day-to-day spending from fixed/lump-sum payments (bills, rent,
/// once-per-cycle expenses, and Savings transfers) so paying rent early in the
/// cycle never distorts the daily burn projection or triggers burn-rate alerts.
class CycleForecast {
  final BudgetCycle cycle;
  final int elapsedDays;
  final int totalDays;
  final int remainingDaysAfterToday;

  /// Average day-to-day spending per elapsed day (excludes bills, lump-sum
  /// fixed expenses, and Savings).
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

  /// Non-overspent variable envelopes burning fast enough to run out before payday (soonest first).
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

  /// Minimum distinct spending days in a category before projecting its daily
  /// burn rate. Prevents one-off payments or same-day lump purchases from
  /// appearing as "burning faster than planned".
  static const int minSpendingDaysForCategoryBurn = 2;

  /// A single transaction consuming >= 50% of its category's budget is treated
  /// as a lump-sum/fixed payment rather than a daily spending rate.
  static const int _lumpSumBudgetPercent = 50;

  /// A category must project at least 110% of its budget to trigger an early
  /// burn-rate warning (avoids nagging over tiny 1–5% variance).
  static const int _categoryOverrunThresholdPercent = 110;

  static const List<String> _fixedCategoryKeywords = [
    // English fixed obligations
    'rent',
    'housing',
    'mortgage',
    'subscription',
    'bill',
    'utilit',
    'internet',
    'wifi',
    'insurance',
    'tuition',
    'installment',
    'loan',
    'membership',
    'electric',
    'water',
    'gas bill',
    // Arabic fixed obligations
    'إيجار',
    'ايجار',
    'سكن',
    'فواتير',
    'فاتورة',
    'اشتراك',
    'أقساط',
    'اقساط',
    'قسط',
    'تأمين',
    'تامين',
    'إنترنت',
    'انترنت',
    'كهرباء',
    'مياه',
    'قرض',
  ];

  /// Returns true for categories that represent fixed/periodic obligations
  /// (Rent, Subscriptions, Bills, Installments, etc.) rather than variable
  /// day-to-day spending.
  static bool isFixedExpenseCategoryName(String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    for (final keyword in _fixedCategoryKeywords) {
      if (normalized.contains(keyword)) return true;
    }
    return false;
  }

  /// Detects categories that behave like fixed once-per-cycle bills (e.g. Rent,
  /// Internet, Tuition) based on prior recorded cycles.
  ///
  /// A category is considered historically fixed if it appeared in at least 2
  /// prior cycles and never had more than 1 expense transaction in any of them,
  /// OR if it is linked to an active recurring bill.
  static Set<String> detectFixedCategories({
    required List<List<TransactionModel>> priorCycleTransactions,
    Set<String> recurringBillCategoryIds = const {},
  }) {
    final maxCountByCategory = <String, int>{};
    final cyclesSeenByCategory = <String, int>{};

    for (final cycleTxs in priorCycleTransactions) {
      final countsThisCycle = <String, int>{};
      for (final tx in cycleTxs) {
        if (tx.type != TransactionType.expense) continue;
        final catId = tx.categoryId;
        if (catId == null) continue;
        final catName = tx.categoryName;
        if (catName != null && isSavingsCategoryName(catName)) continue;
        countsThisCycle[catId] = (countsThisCycle[catId] ?? 0) + 1;
      }
      for (final entry in countsThisCycle.entries) {
        cyclesSeenByCategory[entry.key] =
            (cyclesSeenByCategory[entry.key] ?? 0) + 1;
        final prevMax = maxCountByCategory[entry.key] ?? 0;
        if (entry.value > prevMax) {
          maxCountByCategory[entry.key] = entry.value;
        }
      }
    }

    final fixed = <String>{...recurringBillCategoryIds};
    for (final entry in maxCountByCategory.entries) {
      if (entry.value == 1 && (cyclesSeenByCategory[entry.key] ?? 0) >= 2) {
        fixed.add(entry.key);
      }
    }
    return fixed;
  }

  /// Computes a [CycleForecast] for [cycle] as of [today].
  ///
  /// Returns `null` if:
  /// - [today] is outside [cycle],
  /// - fewer than [minElapsedDays] have elapsed,
  /// - no spending pool (budgets or income) exists, or
  /// - no variable day-to-day spending (nor committed bills) exists yet.
  CycleForecast? compute({
    required BudgetCycle cycle,
    required CycleSummary summary,
    required List<TransactionModel> cycleTransactions,
    required Set<String> billPaymentTransactionIds,
    required Money committedBills,
    required DateTime today,
    Set<String> fixedCategoryIds = const {},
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
    final budgetByCategory = <String, int>{};
    final nameByCategory = <String, String>{};
    for (final b in summary.categoryBudgets) {
      if (isSavingsCategoryName(b.categoryName)) continue;
      nonSavingsBudgetMinor += b.budgetedAmount.inMinorUnits;
      nonSavingsSpentMinor += b.spentAmount.inMinorUnits;
      budgetByCategory[b.categoryId] = b.budgetedAmount.inMinorUnits;
      nameByCategory[b.categoryId] = b.categoryName;
    }

    final poolMinor = nonSavingsBudgetMinor > 0
        ? nonSavingsBudgetMinor
        : summary.totalIncome.inMinorUnits;
    if (poolMinor <= 0) {
      return null;
    }

    // Group non-bill, non-Savings expenses up to today by category so we can
    // separate one-off/fixed lump payments (e.g. Rent) from daily variable burn.
    final catSpentMinor = <String, int>{};
    final catTxCount = <String, int>{};
    final catDistinctDays = <String, Set<DateTime>>{};
    var uncategorizedDayToDayMinor = 0;

    for (final tx in cycleTransactions) {
      if (tx.type != TransactionType.expense) continue;
      if (billPaymentTransactionIds.contains(tx.id)) continue;
      final catName = tx.categoryName;
      if (catName != null && isSavingsCategoryName(catName)) continue;

      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (txDate.isAfter(todayDate)) continue;

      final amt = tx.amount.inMinorUnits;
      final catId = tx.categoryId;
      if (catId == null) {
        if (catName == null || !isFixedExpenseCategoryName(catName)) {
          uncategorizedDayToDayMinor += amt;
        }
      } else {
        if (catName != null) {
          nameByCategory.putIfAbsent(catId, () => catName);
        }
        catSpentMinor[catId] = (catSpentMinor[catId] ?? 0) + amt;
        catTxCount[catId] = (catTxCount[catId] ?? 0) + 1;
        catDistinctDays.putIfAbsent(catId, () => <DateTime>{}).add(txDate);
      }
    }

    // Identify fixed / lump-sum categories in the current cycle:
    //  1) Named fixed obligations (Rent, Subscriptions, Bills, Installments…)
    //  2) Categories linked to active recurring bills or historically once-per-cycle
    //  3) A single payment consuming >= 50% of its envelope budget
    // Their spend still counts in already-spent totals, but is NOT extrapolated
    // across the remaining days of the cycle.
    final lumpSumCategoryIds = <String>{};
    var dayToDaySpentMinor = uncategorizedDayToDayMinor;

    for (final entry in catSpentMinor.entries) {
      final catId = entry.key;
      final spent = entry.value;
      final count = catTxCount[catId] ?? 0;
      final budget = budgetByCategory[catId] ?? 0;
      final catName = nameByCategory[catId] ?? '';

      final isFixedByName = isFixedExpenseCategoryName(catName);
      final distinctDays = catDistinctDays[catId]?.length ?? 0;
      // If a historically once-per-cycle category is now being spent across
      // >= 3 distinct days this cycle, treat it as active variable spending.
      final isHistoricalFixed =
          fixedCategoryIds.contains(catId) && distinctDays < 3;
      final isSingleLargeLump =
          count <= 1 && budget > 0 && spent * 100 >= budget * _lumpSumBudgetPercent;

      if (isFixedByName || isHistoricalFixed || isSingleLargeLump) {
        lumpSumCategoryIds.add(catId);
        continue;
      }
      dayToDaySpentMinor += spent;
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

    // Per-category burn-rate early warnings:
    // Only for variable (non-fixed, non-lump-sum) categories with spending
    // across >= 2 distinct calendar days that are NOT already at/over 100%.
    final atRisk = <CategoryBurnForecast>[];
    if (remainingDaysAfterToday > 0) {
      for (final b in summary.categoryBudgets) {
        if (isSavingsCategoryName(b.categoryName)) continue;
        if (isFixedExpenseCategoryName(b.categoryName)) continue;
        if (b.budgetedAmount.inMinorUnits <= 0) continue;
        if (b.isAtOrOverLimit) continue;
        if (lumpSumCategoryIds.contains(b.categoryId)) continue;

        final distinctDays = catDistinctDays[b.categoryId]?.length ?? 0;
        if (distinctDays < minSpendingDaysForCategoryBurn) continue;

        final catSpentDayToDay = catSpentMinor[b.categoryId] ?? 0;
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
