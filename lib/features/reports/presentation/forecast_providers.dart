import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/core/providers/bill_providers.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/features/reports/domain/cycle_forecast_service.dart';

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
  final budgetMap = await cycleRepo.getCycleBudgets(cycle.id);
  final cycleTxs = await txRepo.getTransactionsForCycle(cycle);
  final allCategories = await catRepo.getAllCategories(includeInactive: true);
  final billPaymentIds = await billRepo.getBillPaymentTransactionIds();

  final summary = calcService.calculateCycleSummary(
    cycle: cycle,
    categories: allCategories,
    budgetMap: budgetMap,
    transactions: cycleTxs,
  );

  final committedBills = billSchedule
      .withRecordedCycles(await cycleRepo.getAllCycles())
      .committedUntil(
        bills: await billRepo.getAllBills(),
        handled: await billRepo.getHandledDueDates(),
        today: today,
        cycleEnd: cycle.endDate,
      );

  return forecastService.compute(
    cycle: cycle,
    summary: summary,
    cycleTransactions: cycleTxs,
    billPaymentTransactionIds: billPaymentIds,
    committedBills: committedBills,
    today: today,
  );
});
