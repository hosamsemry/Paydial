import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/core/providers/bill_providers.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/features/reports/domain/cycle_forecast_service.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

final cycleForecastServiceProvider = Provider<CycleForecastService>((ref) {
  return const CycleForecastService();
});

/// Live end-of-cycle runway and category burn-rate forecast for the active cycle.
final currentCycleForecastProvider = FutureProvider<CycleForecast?>((ref) async {
  ref.watch(refreshTriggerProvider);
  final cycleRepo = ref.watch(budgetCycleRepositoryProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);
  final catRepo = ref.watch(categoryRepositoryProvider);
  final calcService = ref.watch(budgetCalculationServiceProvider);
  final billRepo = ref.watch(recurringBillRepositoryProvider);
  final billSchedule = ref.watch(billScheduleProvider);
  final forecastService = ref.watch(cycleForecastServiceProvider);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final cycle = await cycleRepo.getOrCreateCycleForDate(today);
  final allCycles = await cycleRepo.getAllCycles();
  final budgetMap = await cycleRepo.getCycleBudgets(cycle.id);
  final cycleTxs = await txRepo.getTransactionsForCycle(cycle);
  final allCategories = await catRepo.getAllCategories(includeInactive: true);
  final allBills = await billRepo.getAllBills();
  final billPaymentIds = await billRepo.getBillPaymentTransactionIds();

  final summary = calcService.calculateCycleSummary(
    cycle: cycle,
    categories: allCategories,
    budgetMap: budgetMap,
    transactions: cycleTxs,
  );

  final committedBills = billSchedule
      .withRecordedCycles(allCycles)
      .committedUntil(
        bills: allBills,
        handled: await billRepo.getHandledDueDates(),
        today: today,
        cycleEnd: cycle.endDate,
      );

  // Inspect up to 3 most recent prior recorded cycles to detect once-per-cycle
  // fixed categories (like Rent or Internet paid manually outside Bills).
  final priorCycles = allCycles
      .where((c) => c.endDate.isBefore(cycle.startDate))
      .toList()
    ..sort((a, b) => b.startDate.compareTo(a.startDate));
  final priorCycleTxs = <List<TransactionModel>>[];
  for (final prev in priorCycles.take(3)) {
    priorCycleTxs.add(await txRepo.getTransactionsForCycle(prev));
  }

  final recurringBillCategoryIds = allBills
      .where((b) => b.isActive && b.categoryId != null)
      .map((b) => b.categoryId!)
      .toSet();

  final fixedCategoryIds = CycleForecastService.detectFixedCategories(
    priorCycleTransactions: priorCycleTxs,
    recurringBillCategoryIds: recurringBillCategoryIds,
  );

  return forecastService.compute(
    cycle: cycle,
    summary: summary,
    cycleTransactions: cycleTxs,
    billPaymentTransactionIds: billPaymentIds,
    committedBills: committedBills,
    today: today,
    fixedCategoryIds: fixedCategoryIds,
  );
});
