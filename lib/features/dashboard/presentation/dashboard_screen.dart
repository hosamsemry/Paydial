import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/app_routes.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/alert_dismissal_provider.dart';
import 'package:paydial/core/providers/bill_providers.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/daily_spending_provider.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/core/providers/savings_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/bills/presentation/due_bills_card.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/domain/threshold_monitor.dart';
import 'package:paydial/features/reports/presentation/widgets/payday_forecast_card.dart';
import 'package:paydial/features/reports/presentation/widgets/smart_nudges_card.dart';
import 'package:paydial/features/savings/presentation/cycle_closeout_card.dart';
import 'package:paydial/features/savings/presentation/savings_vault_card.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';
import 'widgets/balance_hero_card.dart';
import 'widgets/dashboard_category_budgets_section.dart';
import 'widgets/dashboard_cycle_switcher_bar.dart';
import 'widgets/dashboard_quick_presets_section.dart';
import 'widgets/dashboard_recent_transactions_section.dart';
import 'widgets/near_limit_alert_card.dart';
import 'widgets/overspent_alert_card.dart';

class DashboardScreen extends ConsumerWidget {
  final VoidCallback onNavigateToTransactions;
  final VoidCallback onNavigateToBudgets;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTransactions,
    required this.onNavigateToBudgets,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(primaryCurrencyProvider);
    final isAmountsHidden = ref.watch(dashboardAmountsHiddenProvider);
    final currentCycleAsync = ref.watch(currentCycleProvider);
    final allCycles = ref.watch(allCyclesProvider).asData?.value ?? const [];
    final overrideCycle = ref.watch(dashboardCycleProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.appName),
        actions: [
          currentCycleAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, s) => const SizedBox.shrink(),
            data: (currentCycle) {
              final activeCycle =
                  (overrideCycle != null &&
                      allCycles.any((c) => c.id == overrideCycle.id))
                  ? overrideCycle
                  : currentCycle;
              return IconButton(
                icon: const Icon(Icons.analytics_outlined),
                tooltip: context.l10n.cycleSummaryTitle,
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.cycleSummary,
                    arguments: activeCycle,
                  );
                },
              );
            },
          ),
          IconButton(
            key: const ValueKey('dashboard_accounts_btn'),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: context.l10n.accountsTitle,
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.accounts);
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.l10n.settingsTitle,
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
        ],
      ),
      body: currentCycleAsync.when(
        skipLoadingOnReload: true,
        loading: () => const AppSkeletonList(itemCount: 4, itemHeight: 96),
        error: (err, stack) => AppErrorState(
          onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
        ),
        data: (currentCycle) {
          final cycle =
              (overrideCycle != null &&
                  allCycles.any((c) => c.id == overrideCycle.id))
              ? overrideCycle
              : currentCycle;
          final cycleIndex = allCycles.indexWhere((c) => c.id == cycle.id);
          final prevCycle =
              (cycleIndex >= 0 && cycleIndex < allCycles.length - 1)
              ? allCycles[cycleIndex + 1]
              : null;
          final nextCycle = cycleIndex > 0 ? allCycles[cycleIndex - 1] : null;
          final isHistoricalCycle = cycle.id != currentCycle.id;

          final summaryAsync = ref.watch(cycleSummaryProvider(cycle));

          return RefreshIndicator(
            onRefresh: () async {
              ref.read(refreshTriggerProvider.notifier).trigger();
            },
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                // Room to scroll the last card clear of the add button.
                96 + MediaQuery.of(context).padding.bottom,
              ),
              children: [
                summaryAsync.when(
                  skipLoadingOnReload: true,
                  loading: () => const Column(
                    children: [
                      AppSkeletonBox(height: 170, borderRadius: 20),
                      SizedBox(height: 16),
                      AppSkeletonBox(height: 82, borderRadius: 16),
                    ],
                  ),
                  error: (err, _) => AppErrorState.inline(
                    onRetry: () =>
                        ref.read(refreshTriggerProvider.notifier).trigger(),
                  ),
                  data: (summary) {
                    final billCategoryIdsAsync = ref.watch(
                      billLinkedCategoryIdsProvider,
                    );
                    final billIdsReady =
                        billCategoryIdsAsync.hasValue ||
                        billCategoryIdsAsync.hasError;
                    final billCategoryIds =
                        billCategoryIdsAsync.asData?.value ?? const <String>{};
                    final overspentBudgets = !billIdsReady
                        ? const <CategoryBudget>[]
                        : (summary.categoryBudgets
                              .where(
                                (b) =>
                                    b.isAtOrOverLimit &&
                                    !ThresholdMonitor.isBillOrFixedCategory(
                                      categoryId: b.categoryId,
                                      categoryName: b.categoryName,
                                      billCategoryIds: billCategoryIds,
                                    ),
                              )
                              .toList()
                            ..sort(
                              (a, b) => a.remainingAmount.compareTo(
                                b.remainingAmount,
                              ),
                            ));
                    final nearLimitBudgets = !billIdsReady
                        ? const <CategoryBudget>[]
                        : (summary.categoryBudgets
                              .where(
                                (b) =>
                                    b.isNearLimit &&
                                    !ThresholdMonitor.isBillOrFixedCategory(
                                      categoryId: b.categoryId,
                                      categoryName: b.categoryName,
                                      billCategoryIds: billCategoryIds,
                                    ),
                              )
                              .toList()
                            ..sort(
                              (a, b) => (b.usagePercentage ?? 0).compareTo(
                                a.usagePercentage ?? 0,
                              ),
                            ));

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Consumer(
                          builder: (context, ref, _) {
                            final closeoutAsync = ref.watch(
                              pendingCycleCloseoutProvider,
                            );
                            return closeoutAsync.when(
                              loading: () => const SizedBox.shrink(),
                              error: (e, s) => const SizedBox.shrink(),
                              data: (closeout) => closeout != null
                                  ? CycleCloseoutCard(closeout: closeout)
                                  : const SizedBox.shrink(),
                            );
                          },
                        ),
                        const DueBillsCard(),
                        DashboardCycleSwitcherBar(
                          formattedRange: cycle.formattedRange,
                          isHistoricalCycle: isHistoricalCycle,
                          onPreviousCycle: prevCycle != null
                              ? () => ref
                                    .read(dashboardCycleProvider.notifier)
                                    .select(prevCycle)
                              : null,
                          onNextCycle: nextCycle != null
                              ? () => ref
                                    .read(dashboardCycleProvider.notifier)
                                    .select(
                                      nextCycle.id == currentCycle.id
                                          ? null
                                          : nextCycle,
                                    )
                              : null,
                          onJumpToCurrent: isHistoricalCycle
                              ? () => ref
                                    .read(dashboardCycleProvider.notifier)
                                    .select(null)
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Consumer(
                          builder: (context, ref, _) {
                            final dailyAsync = ref.watch(
                              todaySpendingSummaryProvider,
                            );
                            return dailyAsync.when(
                              skipLoadingOnReload: true,
                              loading: () => const SizedBox.shrink(),
                              error: (err, stack) => const SizedBox.shrink(),
                              data: (daily) => BalanceHeroCard(
                                cycle: cycle,
                                summary: summary,
                                daily: daily,
                                isAmountsHidden: isAmountsHidden,
                                isHistoricalCycle: isHistoricalCycle,
                                onToggleAmountsVisibility: () {
                                  ref
                                      .read(
                                        dashboardAmountsHiddenProvider.notifier,
                                      )
                                      .toggle();
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        if (!isHistoricalCycle) ...[
                          PaydayForecastCard(isAmountsHidden: isAmountsHidden),
                          SmartNudgesCard(
                            maxVisible: 1,
                            isAmountsHidden: isAmountsHidden,
                          ),
                        ],
                        const SavingsVaultCard(),
                        const SizedBox(height: 16),
                        DashboardQuickPresetsSection(
                          isAmountsHidden: isAmountsHidden,
                        ),
                        if (overspentBudgets.isNotEmpty)
                          OverspentAlertCard(
                            cycle: cycle,
                            overspentBudgets: overspentBudgets,
                            onViewTransactions: (budget) {
                              ref
                                  .read(selectedCycleProvider.notifier)
                                  .select(cycle);
                              ref
                                  .read(categoryFilterProvider.notifier)
                                  .set(budget.categoryId);
                              onNavigateToTransactions();
                            },
                            onEditBudgets: onNavigateToBudgets,
                          ),
                        if (nearLimitBudgets.isNotEmpty)
                          Consumer(
                            builder: (context, ref, _) {
                              final dismissedAsync = ref.watch(
                                dismissedNearLimitCategoriesProvider(cycle.id),
                              );
                              final optimisticMap = ref.watch(
                                optimisticDismissedNearLimitProvider,
                              );
                              final dismissedIds = <String>{
                                ...(dismissedAsync.value ?? const <String>{}),
                                ...(optimisticMap[cycle.id] ??
                                    const <String>{}),
                              };
                              final visibleNearLimit = nearLimitBudgets
                                  .where(
                                    (b) => !dismissedIds.contains(b.categoryId),
                                  )
                                  .toList();

                              if (visibleNearLimit.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return NearLimitAlertCard(
                                cycle: cycle,
                                nearLimitBudgets: visibleNearLimit,
                                onDismiss: (categoryIds) {
                                  ref
                                      .read(
                                        optimisticDismissedNearLimitProvider
                                            .notifier,
                                      )
                                      .dismiss(cycle.id, categoryIds);
                                  ref
                                      .read(alertDismissalRepositoryProvider)
                                      .dismissNearLimitCategories(
                                        cycle.id,
                                        categoryIds,
                                      )
                                      .then((_) {
                                        ref
                                            .read(
                                              alertDismissalTriggerProvider
                                                  .notifier,
                                            )
                                            .trigger();
                                      });
                                },
                                onViewTransactions: (budget) {
                                  ref
                                      .read(selectedCycleProvider.notifier)
                                      .select(cycle);
                                  ref
                                      .read(categoryFilterProvider.notifier)
                                      .set(budget.categoryId);
                                  onNavigateToTransactions();
                                },
                                onEditBudgets: onNavigateToBudgets,
                              );
                            },
                          ),
                        DashboardCategoryBudgetsSection(
                          cycle: cycle,
                          summary: summary,
                          isAmountsHidden: isAmountsHidden,
                          onNavigateToBudgets: onNavigateToBudgets,
                          onNavigateToTransactions: onNavigateToTransactions,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                DashboardRecentTransactionsSection(
                  isAmountsHidden: isAmountsHidden,
                  onNavigateToTransactions: onNavigateToTransactions,
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'dashboard_add_fab',
        onPressed: () => AddEditTransactionDialog.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
