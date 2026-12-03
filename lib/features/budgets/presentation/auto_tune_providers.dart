import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/date/budget_cycle_calculator.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/core/providers/savings_providers.dart';
import 'package:money_tracker/features/budgets/domain/budget_auto_tuner_service.dart';
import 'package:money_tracker/features/budgets/domain/cycle_summary.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

final budgetAutoTunerServiceProvider = Provider<BudgetAutoTunerService>((ref) {
  return const BudgetAutoTunerService();
});

/// Computes a [BudgetTunePlan] for [activeCycle] using up to 3 most recent
/// closed recorded cycles.
final budgetAutoTunePlanProvider =
    FutureProvider.family<BudgetTunePlan, BudgetCycle>((ref, activeCycle) async {
      ref.watch(refreshTriggerProvider);
      final cycleRepo = ref.watch(budgetCycleRepositoryProvider);
      final txRepo = ref.watch(transactionRepositoryProvider);
      final catRepo = ref.watch(categoryRepositoryProvider);
      final calcService = ref.watch(budgetCalculationServiceProvider);
      final tuner = ref.watch(budgetAutoTunerServiceProvider);

      final allCycles = await cycleRepo.getAllCycles();
      final allCategories = await catRepo.getAllCategories(includeInactive: true);

      final activeBudgetMap = await cycleRepo.getCycleBudgets(activeCycle.id);
      final activeTxs = await txRepo.getTransactionsForCycle(activeCycle);
      final activeSummary = calcService.calculateCycleSummary(
        cycle: activeCycle,
        categories: allCategories,
        budgetMap: activeBudgetMap,
        transactions: activeTxs,
      );

      final closedCycles = allCycles.where((c) {
        if (!c.endDate.isBefore(activeCycle.startDate)) return false;
        final days =
            BudgetCycleCalculator.calendarDaysBetween(c.startDate, c.endDate) +
                1;
        return days >= BudgetAutoTunerService.minCycleDays;
      }).toList()
        ..sort((a, b) => b.startDate.compareTo(a.startDate));

      // Take up to 3 most recent closed cycles that actually had spending activity
      // (skipping empty cycles created when browsing history).
      final closedSummaries = <CycleSummary>[];
      for (final closed in closedCycles) {
        if (closedSummaries.length >= 3) break;
        final txs = await txRepo.getTransactionsForCycle(closed);
        final expenseCount =
            txs.where((t) => t.type == TransactionType.expense).length;
        if (expenseCount < 3) continue;
        final bMap = await cycleRepo.getCycleBudgets(closed.id);
        closedSummaries.add(
          calcService.calculateCycleSummary(
            cycle: closed,
            categories: allCategories,
            budgetMap: bMap,
            transactions: txs,
          ),
        );
      }

      return tuner.analyze(
        currentBudgets: activeSummary.categoryBudgets,
        closedCycleSummaries: closedSummaries,
      );
    });

/// Snapshot of a category's budgets before Auto-Tune so Undo restores both
/// the cycle allocation and the category's default budget verbatim.
typedef BudgetUndoSnapshot = Map<String, ({Money cycleBudget, Money? defaultBudget})>;

/// Applies a set of selected [BudgetAdjustment]s to [cycle], syncs Savings,
/// re-evaluates threshold alerts, and returns a snapshot of the previous
/// budgets so the caller can support verbatim 1-tap Undo.
Future<BudgetUndoSnapshot> applyBudgetAdjustments({
  required ProviderContainer container,
  required BudgetCycle cycle,
  required List<BudgetAdjustment> adjustments,
  required bool updateDefaultAllocations,
}) async {
  final cycleRepo = container.read(budgetCycleRepositoryProvider);
  final catRepo = container.read(categoryRepositoryProvider);
  final allCats = await catRepo.getAllCategories(includeInactive: true);
  final defaultById = <String, Money>{
    for (final c in allCats) c.id: c.defaultBudget,
  };

  final previous = <String, ({Money cycleBudget, Money? defaultBudget})>{};

  for (final adj in adjustments) {
    previous[adj.categoryId] = (
      cycleBudget: adj.currentBudget,
      defaultBudget: defaultById[adj.categoryId],
    );
    await cycleRepo.updateCategoryBudget(
      cycleId: cycle.id,
      categoryId: adj.categoryId,
      budgetAmount: adj.suggestedBudget,
      updateDefaultAllocation: updateDefaultAllocations,
    );
  }

  await container
      .read(savingsSyncServiceProvider)
      .syncSavingsBudgetForCycle(cycleId: cycle.id);
  await container.read(budgetAlertServiceProvider).reevaluate(cycle);
  container.read(refreshTriggerProvider.notifier).trigger();

  return previous;
}

/// Restores budgets captured by [applyBudgetAdjustments] verbatim.
Future<void> revertBudgetAdjustments({
  required ProviderContainer container,
  required BudgetCycle cycle,
  required BudgetUndoSnapshot previousBudgets,
  required bool updateDefaultAllocations,
}) async {
  final cycleRepo = container.read(budgetCycleRepositoryProvider);
  final catRepo = container.read(categoryRepositoryProvider);
  for (final entry in previousBudgets.entries) {
    await cycleRepo.updateCategoryBudget(
      cycleId: cycle.id,
      categoryId: entry.key,
      budgetAmount: entry.value.cycleBudget,
      updateDefaultAllocation: false,
    );
    if (updateDefaultAllocations && entry.value.defaultBudget != null) {
      await catRepo.updateCategory(
        id: entry.key,
        defaultBudget: entry.value.defaultBudget!,
      );
    }
  }
  await container
      .read(savingsSyncServiceProvider)
      .syncSavingsBudgetForCycle(cycleId: cycle.id);
  await container.read(budgetAlertServiceProvider).reevaluate(cycle);
  container.read(refreshTriggerProvider.notifier).trigger();
}
