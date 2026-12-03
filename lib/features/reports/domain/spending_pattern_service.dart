import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/date/budget_cycle_calculator.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/features/bills/domain/recurring_bill.dart';
import 'package:money_tracker/features/categories/domain/category.dart';
import 'package:money_tracker/features/presets/domain/transaction_preset.dart';
import 'package:money_tracker/features/reports/domain/cycle_forecast_service.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

/// A deterministic, locally detected spending insight with an optional 1-tap action.
sealed class SmartNudge {
  /// Stable key used for persisting dismissals (e.g. `bill:we internet`).
  final String id;

  /// Lower values surface first.
  final int priority;

  const SmartNudge({required this.id, required this.priority});
}

/// Detected repeated expense across cycles that isn't tracked as a recurring bill yet.
class RecurringBillNudge extends SmartNudge {
  final String title;
  final Money estimatedAmount;
  final String? categoryId;
  final String? categoryName;
  final int typicalDayOfMonth;
  final int cycleCount;
  final DateTime nextSuggestedDueDate;

  const RecurringBillNudge({
    required super.id,
    required this.title,
    required this.estimatedAmount,
    required this.categoryId,
    required this.categoryName,
    required this.typicalDayOfMonth,
    required this.cycleCount,
    required this.nextSuggestedDueDate,
  }) : super(priority: 1);
}

/// Detected frequent identical/near-identical expense worth saving as a 1-tap preset.
class PresetSuggestionNudge extends SmartNudge {
  final String title;
  final Money amount;
  final String? categoryId;
  final String? categoryName;
  final int occurrences;

  const PresetSuggestionNudge({
    required super.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.categoryName,
    required this.occurrences,
  }) : super(priority: 2);
}

/// Variable category spending meaningfully faster than prior cycles at the same elapsed day.
class PaceAnomalyNudge extends SmartNudge {
  final String categoryId;
  final String categoryName;
  final Money currentSpend;
  final Money historicalAverage;
  final int percentAboveAverage;
  final int elapsedDays;

  const PaceAnomalyNudge({
    required super.id,
    required this.categoryId,
    required this.categoryName,
    required this.currentSpend,
    required this.historicalAverage,
    required this.percentAboveAverage,
    required this.elapsedDays,
  }) : super(priority: 3);
}

/// Variable category heavily concentrated on weekend days (Thu–Sat).
class WeekendHabitNudge extends SmartNudge {
  final String categoryId;
  final String categoryName;
  final int weekendPercent;
  final int transactionCount;

  const WeekendHabitNudge({
    required super.id,
    required this.categoryId,
    required this.categoryName,
    required this.weekendPercent,
    required this.transactionCount,
  }) : super(priority: 4);
}

/// Pure, offline pattern detector that surfaces actionable insights from
/// local transaction, cycle, bill, and preset history.
class SpendingPatternService {
  const SpendingPatternService();

  static const int _billAmountTolerancePercent = 15;
  static const int _billDayTolerance = 3;
  static const int _minBaselineCycleDays = 25;
  static const int _presetMinOccurrences = 3;
  static const int _presetLookbackDays = 45;
  static const int _presetAmountTolerancePercent = 5;
  static const int _anomalyMinElapsedDays = 4;
  static const int _anomalyMinPercentIncrease = 35;
  static const int _anomalyMinExcessMinor = 10000; // 100.00 major units
  static const int _habitLookbackDays = 60;
  static const int _habitMinTransactions = 6;
  static const int _habitMinWeekendPercent = 65;

  /// Normalizes free-text notes/titles for case- and whitespace-insensitive grouping.
  static String normalizeLabel(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  List<SmartNudge> detect({
    required BudgetCycle currentCycle,
    required List<BudgetCycle> allCycles,
    required List<TransactionModel> allTransactions,
    required List<RecurringBill> existingBills,
    required Set<String> billPaymentTransactionIds,
    required List<TransactionPreset> existingPresets,
    required DateTime today,
    Set<String> dismissedNudgeIds = const {},
  }) {
    final todayDate = DateTime(today.year, today.month, today.day);
    final nudges = <SmartNudge>[];

    final billNudges = _detectHiddenBills(
      allCycles: allCycles,
      allTransactions: allTransactions,
      existingBills: existingBills,
      billPaymentTransactionIds: billPaymentTransactionIds,
      today: todayDate,
    );
    nudges.addAll(billNudges);

    final suggestedBillKeys = billNudges
        .map((b) => normalizeLabel(b.title))
        .toSet();

    nudges.addAll(
      _detectPresetSuggestions(
        allTransactions: allTransactions,
        billPaymentTransactionIds: billPaymentTransactionIds,
        existingPresets: existingPresets,
        excludedNormalizedNotes: suggestedBillKeys,
        today: todayDate,
      ),
    );

    nudges.addAll(
      _detectPaceAnomalies(
        currentCycle: currentCycle,
        allCycles: allCycles,
        allTransactions: allTransactions,
        billPaymentTransactionIds: billPaymentTransactionIds,
        existingBills: existingBills,
        today: todayDate,
      ),
    );

    nudges.addAll(
      _detectWeekendHabits(
        allTransactions: allTransactions,
        billPaymentTransactionIds: billPaymentTransactionIds,
        today: todayDate,
      ),
    );

    final filtered = nudges
        .where((n) => !dismissedNudgeIds.contains(n.id))
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));

    return filtered;
  }

  List<RecurringBillNudge> _detectHiddenBills({
    required List<BudgetCycle> allCycles,
    required List<TransactionModel> allTransactions,
    required List<RecurringBill> existingBills,
    required Set<String> billPaymentTransactionIds,
    required DateTime today,
  }) {
    // Existing bill titles (normalized) so we never suggest something already tracked.
    final trackedTitles = existingBills
        .map((b) => normalizeLabel(b.title))
        .where((t) => t.isNotEmpty)
        .toSet();

    // Consider transactions from the last 130 days (~4 cycles).
    final cutoff = DateTime(today.year, today.month, today.day - 130);
    final byNote = <String, List<TransactionModel>>{};

    for (final tx in allTransactions) {
      if (tx.type != TransactionType.expense) continue;
      if (billPaymentTransactionIds.contains(tx.id)) continue;
      final catName = tx.categoryName;
      if (catName != null && isSavingsCategoryName(catName)) continue;

      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (txDate.isBefore(cutoff) || txDate.isAfter(today)) continue;

      final rawNote = tx.note?.trim() ?? '';
      if (rawNote.length < 2) continue;
      final key = normalizeLabel(rawNote);
      if (trackedTitles.contains(key)) continue;

      byNote.putIfAbsent(key, () => []).add(tx);
    }

    final results = <RecurringBillNudge>[];
    for (final entry in byNote.entries) {
      final key = entry.key;
      final txs = entry.value..sort((a, b) => a.date.compareTo(b.date));
      if (txs.length < 2) continue;

      // Group by cycle (or calendar month fallback) — must appear once per cycle
      // across >= 2 distinct cycles.
      final byCycleKey = <String, List<TransactionModel>>{};
      for (final tx in txs) {
        final cycleKey = _cycleBucketKey(tx.date, allCycles);
        byCycleKey.putIfAbsent(cycleKey, () => []).add(tx);
      }
      if (byCycleKey.length < 2) continue;

      // A true monthly bill occurs once per cycle, not multiple times per cycle.
      if (byCycleKey.values.any((list) => list.length > 1)) continue;

      // Check amount consistency: every occurrence within +/-20% of median.
      final amounts = txs.map((t) => t.amount.inMinorUnits).toList()..sort();
      final medianMinor = amounts[amounts.length ~/ 2];
      if (medianMinor <= 0) continue;

      final amountsConsistent = amounts.every(
        (a) => (a - medianMinor).abs() * 100 <= medianMinor * _billAmountTolerancePercent,
      );
      if (!amountsConsistent) continue;

      // Check day-of-month consistency (circular distance <= 5 days so 30th & 2nd match).
      final days = txs.map((t) => t.date.day).toList();
      final anchorDay = days.last;
      final daysConsistent = days.every((d) {
        final diff = (d - anchorDay).abs();
        final circularDiff = diff > 15 ? 30 - diff : diff;
        return circularDiff <= _billDayTolerance;
      });
      if (!daysConsistent) continue;

      final latest = txs.last;
      final nextDue = _nextMonthlyDateAfter(
        today: today,
        latestPaidDate: latest.date,
        targetDay: anchorDay,
      );

      results.add(
        RecurringBillNudge(
          id: 'bill:$key',
          title: latest.note!.trim(),
          estimatedAmount: latest.amount,
          categoryId: latest.categoryId,
          categoryName: latest.categoryName,
          typicalDayOfMonth: anchorDay,
          cycleCount: byCycleKey.length,
          nextSuggestedDueDate: nextDue,
        ),
      );
    }

    // Prefer bills observed across more cycles, then larger amounts.
    results.sort((a, b) {
      final byCycles = b.cycleCount.compareTo(a.cycleCount);
      if (byCycles != 0) return byCycles;
      return b.estimatedAmount.compareTo(a.estimatedAmount);
    });
    return results.take(2).toList();
  }

  List<PresetSuggestionNudge> _detectPresetSuggestions({
    required List<TransactionModel> allTransactions,
    required Set<String> billPaymentTransactionIds,
    required List<TransactionPreset> existingPresets,
    required Set<String> excludedNormalizedNotes,
    required DateTime today,
  }) {
    final existingPresetTitles = existingPresets
        .map((p) => normalizeLabel(p.title))
        .where((t) => t.isNotEmpty)
        .toSet();
    final existingPresetNotes = existingPresets
        .map((p) => normalizeLabel(p.note ?? ''))
        .where((n) => n.isNotEmpty)
        .toSet();

    final cutoff = DateTime(today.year, today.month, today.day - _presetLookbackDays);
    final groups = <String, List<TransactionModel>>{};

    for (final tx in allTransactions) {
      if (tx.type != TransactionType.expense) continue;
      if (billPaymentTransactionIds.contains(tx.id)) continue;
      final catName = tx.categoryName;
      if (catName != null && isSavingsCategoryName(catName)) continue;

      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (txDate.isBefore(cutoff) || txDate.isAfter(today)) continue;

      final rawNote = tx.note?.trim() ?? '';
      if (rawNote.length < 2) continue;
      final normNote = normalizeLabel(rawNote);
      if (existingPresetTitles.contains(normNote) ||
          existingPresetNotes.contains(normNote) ||
          excludedNormalizedNotes.contains(normNote)) {
        continue;
      }

      final groupKey = '$normNote|${tx.categoryId ?? ''}';
      groups.putIfAbsent(groupKey, () => []).add(tx);
    }

    final results = <PresetSuggestionNudge>[];
    for (final entry in groups.entries) {
      final txs = entry.value..sort((a, b) => a.date.compareTo(b.date));
      if (txs.length < _presetMinOccurrences) continue;

      final amounts = txs.map((t) => t.amount.inMinorUnits).toList()..sort();
      final medianMinor = amounts[amounts.length ~/ 2];
      if (medianMinor <= 0) continue;

      final consistent = amounts.every(
        (a) =>
            (a - medianMinor).abs() * 100 <=
            medianMinor * _presetAmountTolerancePercent,
      );
      if (!consistent) continue;

      final latest = txs.last;
      final normNote = normalizeLabel(latest.note!);
      results.add(
        PresetSuggestionNudge(
          id: 'preset:$normNote:${latest.amount.inMinorUnits}',
          title: latest.note!.trim(),
          amount: latest.amount,
          categoryId: latest.categoryId,
          categoryName: latest.categoryName,
          occurrences: txs.length,
        ),
      );
    }

    results.sort((a, b) => b.occurrences.compareTo(a.occurrences));
    return results.take(2).toList();
  }

  List<PaceAnomalyNudge> _detectPaceAnomalies({
    required BudgetCycle currentCycle,
    required List<BudgetCycle> allCycles,
    required List<TransactionModel> allTransactions,
    required Set<String> billPaymentTransactionIds,
    required List<RecurringBill> existingBills,
    required DateTime today,
  }) {
    final start = DateTime(
      currentCycle.startDate.year,
      currentCycle.startDate.month,
      currentCycle.startDate.day,
    );
    final end = DateTime(
      currentCycle.endDate.year,
      currentCycle.endDate.month,
      currentCycle.endDate.day,
    );
    if (today.isBefore(start) || today.isAfter(end)) return const [];

    final elapsedDays =
        BudgetCycleCalculator.calendarDaysBetween(start, today) + 1;
    if (elapsedDays < _anomalyMinElapsedDays) return const [];

    final priorCycles = allCycles.where((c) {
      if (!c.endDate.isBefore(currentCycle.startDate)) return false;
      final days =
          BudgetCycleCalculator.calendarDaysBetween(c.startDate, c.endDate) + 1;
      return days >= _minBaselineCycleDays;
    }).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final baselineCycles = priorCycles.take(3).toList();
    if (baselineCycles.length < 2) return const [];

    final billCategoryIds = existingBills
        .where((b) => b.isActive && b.categoryId != null)
        .map((b) => b.categoryId!)
        .toSet();

    // Sum current-cycle variable spending by category up to today.
    final currentByCat = <String, int>{};
    final catNames = <String, String>{};
    final currentDaysByCat = <String, Set<DateTime>>{};

    for (final tx in allTransactions) {
      if (tx.type != TransactionType.expense) continue;
      if (billPaymentTransactionIds.contains(tx.id)) continue;
      final catId = tx.categoryId;
      final catName = tx.categoryName;
      if (catId == null || catName == null) continue;
      if (isSavingsCategoryName(catName)) continue;
      if (CycleForecastService.isFixedExpenseCategoryName(catName)) continue;
      if (billCategoryIds.contains(catId)) continue;

      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (txDate.isBefore(start) || txDate.isAfter(today)) continue;

      currentByCat[catId] = (currentByCat[catId] ?? 0) + tx.amount.inMinorUnits;
      catNames[catId] = catName;
      currentDaysByCat.putIfAbsent(catId, () => <DateTime>{}).add(txDate);
    }

    // For each prior cycle, sum spending in the same first [elapsedDays] days.
    final priorTotalsByCat = <String, List<int>>{};
    for (final prev in baselineCycles) {
      final pStart = DateTime(
        prev.startDate.year,
        prev.startDate.month,
        prev.startDate.day,
      );
      final pCutoff = DateTime(
        pStart.year,
        pStart.month,
        pStart.day + elapsedDays - 1,
      );
      final pEnd = DateTime(
        prev.endDate.year,
        prev.endDate.month,
        prev.endDate.day,
      );
      final effectiveCutoff = pCutoff.isAfter(pEnd) ? pEnd : pCutoff;

      final cycleCatSum = <String, int>{};
      for (final tx in allTransactions) {
        if (tx.type != TransactionType.expense) continue;
        if (billPaymentTransactionIds.contains(tx.id)) continue;
        final catId = tx.categoryId;
        if (catId == null) continue;
        final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
        if (txDate.isBefore(pStart) || txDate.isAfter(effectiveCutoff)) continue;
        cycleCatSum[catId] = (cycleCatSum[catId] ?? 0) + tx.amount.inMinorUnits;
      }

      for (final catId in currentByCat.keys) {
        priorTotalsByCat
            .putIfAbsent(catId, () => [])
            .add(cycleCatSum[catId] ?? 0);
      }
    }

    final results = <PaceAnomalyNudge>[];
    for (final entry in currentByCat.entries) {
      final catId = entry.key;
      final currentMinor = entry.value;
      // Require spending on >= 2 distinct days so a single one-off doesn't fire.
      if ((currentDaysByCat[catId]?.length ?? 0) < 2) continue;

      final priorSamples = priorTotalsByCat[catId] ?? const [];
      final nonZeroSamples = priorSamples.where((v) => v > 0).toList();
      if (nonZeroSamples.length < 2) continue;

      final avgMinor =
          nonZeroSamples.fold<int>(0, (s, v) => s + v) ~/ nonZeroSamples.length;
      if (avgMinor <= 0) continue;

      final excessMinor = currentMinor - avgMinor;
      if (excessMinor < _anomalyMinExcessMinor) continue;

      final pctAbove = ((excessMinor * 100) + (avgMinor ~/ 2)) ~/ avgMinor;
      if (pctAbove < _anomalyMinPercentIncrease) continue;

      results.add(
        PaceAnomalyNudge(
          id: 'anomaly:$catId:${currentCycle.id}',
          categoryId: catId,
          categoryName: catNames[catId]!,
          currentSpend: Money.fromMinorUnits(currentMinor),
          historicalAverage: Money.fromMinorUnits(avgMinor),
          percentAboveAverage: pctAbove,
          elapsedDays: elapsedDays,
        ),
      );
    }

    results.sort(
      (a, b) => b.percentAboveAverage.compareTo(a.percentAboveAverage),
    );
    return results.take(1).toList();
  }

  List<WeekendHabitNudge> _detectWeekendHabits({
    required List<TransactionModel> allTransactions,
    required Set<String> billPaymentTransactionIds,
    required DateTime today,
  }) {
    final cutoff =
        DateTime(today.year, today.month, today.day - _habitLookbackDays);

    final totalByCat = <String, int>{};
    final weekendByCat = <String, int>{};
    final countByCat = <String, int>{};
    final catNames = <String, String>{};

    for (final tx in allTransactions) {
      if (tx.type != TransactionType.expense) continue;
      if (billPaymentTransactionIds.contains(tx.id)) continue;
      final catId = tx.categoryId;
      final catName = tx.categoryName;
      if (catId == null || catName == null) continue;
      if (isSavingsCategoryName(catName)) continue;
      if (CycleForecastService.isFixedExpenseCategoryName(catName)) continue;

      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (txDate.isBefore(cutoff) || txDate.isAfter(today)) continue;

      final amt = tx.amount.inMinorUnits;
      totalByCat[catId] = (totalByCat[catId] ?? 0) + amt;
      countByCat[catId] = (countByCat[catId] ?? 0) + 1;
      catNames[catId] = catName;

      // Thu–Sat weekend cluster (fits Egypt/GCC Thu evening + Fri–Sat weekend).
      if (txDate.weekday == DateTime.thursday ||
          txDate.weekday == DateTime.friday ||
          txDate.weekday == DateTime.saturday) {
        weekendByCat[catId] = (weekendByCat[catId] ?? 0) + amt;
      }
    }

    final results = <WeekendHabitNudge>[];
    for (final entry in totalByCat.entries) {
      final catId = entry.key;
      final totalMinor = entry.value;
      final count = countByCat[catId] ?? 0;
      if (count < _habitMinTransactions || totalMinor <= 0) continue;

      final weekendMinor = weekendByCat[catId] ?? 0;
      final pct = ((weekendMinor * 100) + (totalMinor ~/ 2)) ~/ totalMinor;
      if (pct < _habitMinWeekendPercent) continue;

      results.add(
        WeekendHabitNudge(
          id: 'habit:$catId',
          categoryId: catId,
          categoryName: catNames[catId]!,
          weekendPercent: pct,
          transactionCount: count,
        ),
      );
    }

    results.sort((a, b) => b.weekendPercent.compareTo(a.weekendPercent));
    return results.take(1).toList();
  }

  static String _cycleBucketKey(DateTime date, List<BudgetCycle> cycles) {
    final d = DateTime(date.year, date.month, date.day);
    for (final c in cycles) {
      final s = DateTime(c.startDate.year, c.startDate.month, c.startDate.day);
      final e = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
      if (!d.isBefore(s) && !d.isAfter(e)) {
        return c.id;
      }
    }
    return '${d.year}-${d.month}';
  }

  static DateTime _nextMonthlyDateAfter({
    required DateTime today,
    required DateTime latestPaidDate,
    required int targetDay,
  }) {
    DateTime clamped(int year, int month, int day) {
      final lastDay = DateTime(year, month + 1, 0).day;
      return DateTime(year, month, day.clamp(1, lastDay));
    }

    final latestDay = DateTime(
      latestPaidDate.year,
      latestPaidDate.month,
      latestPaidDate.day,
    );
    // If the latest payment was already made within the last 15 days (including
    // today), schedule the next bill for the following month rather than today.
    final daysSinceLastPaid =
        BudgetCycleCalculator.calendarDaysBetween(latestDay, today);
    if (daysSinceLastPaid >= 0 && daysSinceLastPaid <= 15) {
      return clamped(latestDay.year, latestDay.month + 1, targetDay);
    }

    final thisMonth = clamped(today.year, today.month, targetDay);
    if (!thisMonth.isBefore(today)) return thisMonth;
    return clamped(today.year, today.month + 1, targetDay);
  }
}
