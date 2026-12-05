import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/app_routes.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/app/widgets/cycle_selector_bar.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/alert_dismissal_provider.dart';
import 'package:paydial/core/providers/bill_providers.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/daily_spending_provider.dart';
import 'package:paydial/core/providers/guide_provider.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/core/providers/savings_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/accounts/presentation/accounts_summary_card.dart';
import 'package:paydial/features/bills/presentation/due_bills_card.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/domain/threshold_monitor.dart';
import 'package:paydial/features/onboarding/presentation/widgets/contextual_tip_card.dart';
import 'package:paydial/features/reports/presentation/widgets/payday_forecast_card.dart';
import 'package:paydial/features/reports/presentation/widgets/smart_nudges_card.dart';
import 'package:paydial/features/savings/presentation/cycle_closeout_card.dart';
import 'package:paydial/features/savings/presentation/savings_vault_card.dart';
import 'package:paydial/features/settings/presentation/settings_providers.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';
import 'widgets/balance_hero_card.dart';
import 'widgets/dashboard_alert_deck.dart';
import 'widgets/dashboard_quick_presets_section.dart';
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
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo_emblem.png',
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.l10n.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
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
              return TextButton.icon(
                key: const ValueKey('dashboard_summary_btn'),
                icon: const Icon(Icons.analytics_outlined, size: 18),
                label: Text(context.l10n.summary),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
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
          final isHistoricalCycle = cycle.id != currentCycle.id;
          final selectorCycles = allCycles.isNotEmpty ? allCycles : [cycle];

          final summaryAsync = ref.watch(cycleSummaryProvider(cycle));

          return Column(
            children: [
              CycleSelectorBar(
                cycles: selectorCycles,
                selectedCycle: cycle,
                currentCycleId: currentCycle.id,
                onCycleSelected: (picked) {
                  ref
                      .read(dashboardCycleProvider.notifier)
                      .select(picked.id == currentCycle.id ? null : picked);
                },
              ),
              const Divider(height: 1),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.read(refreshTriggerProvider.notifier).trigger();
                  },
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      14,
                      16,
                      // Room to scroll the last card clear of the add button.
                      96 + MediaQuery.of(context).padding.bottom,
                    ),
                    children: [
                      ContextualTipCard(
                        tipId: GuideTipId.dashboard,
                        icon: Icons.lightbulb_outline_rounded,
                        title: context.l10n.guideTipDashboardTitle,
                        body: context.l10n.guideTipDashboardBody,
                        autoHide:
                            ref.watch(hasTransactionsProvider).asData?.value ??
                            false,
                        actionLabel: context.l10n.guideTipDashboardAction,
                        onAction: () => AddEditTransactionDialog.show(context),
                      ),
                      summaryAsync.when(
                        skipLoadingOnReload: true,
                        loading: () => const Column(
                          children: [
                            AppSkeletonBox(height: 170, borderRadius: 20),
                            SizedBox(height: 14),
                            AppSkeletonBox(height: 82, borderRadius: 14),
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
                              billCategoryIdsAsync.asData?.value ??
                              const <String>{};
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
                              // Tier 1: Primary Editorial Hero Card (always above the fold)
                              Consumer(
                                builder: (context, ref, _) {
                                  final dailyAsync = ref.watch(
                                    todaySpendingSummaryProvider,
                                  );
                                  return dailyAsync.when(
                                    skipLoadingOnReload: true,
                                    loading: () => const SizedBox.shrink(),
                                    error: (err, stack) =>
                                        const SizedBox.shrink(),
                                    data: (daily) => BalanceHeroCard(
                                      cycle: cycle,
                                      summary: summary,
                                      daily: daily,
                                      isAmountsHidden: isAmountsHidden,
                                      isHistoricalCycle: isHistoricalCycle,
                                      onToggleAmountsVisibility: () {
                                        ref
                                            .read(
                                              dashboardAmountsHiddenProvider
                                                  .notifier,
                                            )
                                            .toggle();
                                      },
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 14),

                              // Tier 2: Fast daily logging strip
                              DashboardQuickPresetsSection(
                                isAmountsHidden: isAmountsHidden,
                              ),

                              // Tier 3: Consolidated Priority Alert Deck
                              Consumer(
                                builder: (context, ref, _) {
                                  final closeout = ref
                                      .watch(pendingCycleCloseoutProvider)
                                      .asData
                                      ?.value;
                                  final dueBills =
                                      ref
                                          .watch(billsDueSoonProvider)
                                          .asData
                                          ?.value ??
                                      const [];
                                  final dismissedAsync = ref.watch(
                                    dismissedNearLimitCategoriesProvider(
                                      cycle.id,
                                    ),
                                  );
                                  final optimisticMap = ref.watch(
                                    optimisticDismissedNearLimitProvider,
                                  );
                                  final dismissedIds = <String>{
                                    ...(dismissedAsync.value ??
                                        const <String>{}),
                                    ...(optimisticMap[cycle.id] ??
                                        const <String>{}),
                                  };
                                  final visibleNearLimit = nearLimitBudgets
                                      .where(
                                        (b) => !dismissedIds.contains(
                                          b.categoryId,
                                        ),
                                      )
                                      .toList();

                                  final alerts = <Widget>[
                                    if (overspentBudgets.isNotEmpty)
                                      OverspentAlertCard(
                                        cycle: cycle,
                                        overspentBudgets: overspentBudgets,
                                        onViewTransactions: (budget) {
                                          ref
                                              .read(
                                                selectedCycleProvider.notifier,
                                              )
                                              .select(cycle);
                                          ref
                                              .read(
                                                categoryFilterProvider.notifier,
                                              )
                                              .set(budget.categoryId);
                                          onNavigateToTransactions();
                                        },
                                        onEditBudgets: onNavigateToBudgets,
                                      ),
                                    if (dueBills.isNotEmpty)
                                      const DueBillsCard(),
                                    if (closeout != null)
                                      CycleCloseoutCard(closeout: closeout),
                                    if (visibleNearLimit.isNotEmpty)
                                      NearLimitAlertCard(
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
                                              .read(
                                                alertDismissalRepositoryProvider,
                                              )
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
                                              .read(
                                                selectedCycleProvider.notifier,
                                              )
                                              .select(cycle);
                                          ref
                                              .read(
                                                categoryFilterProvider.notifier,
                                              )
                                              .set(budget.categoryId);
                                          onNavigateToTransactions();
                                        },
                                        onEditBudgets: onNavigateToBudgets,
                                      ),
                                  ];

                                  return DashboardAlertDeck(alerts: alerts);
                                },
                              ),

                              // Tier 4: Forward-looking insights
                              if (!isHistoricalCycle) ...[
                                PaydayForecastCard(
                                  isAmountsHidden: isAmountsHidden,
                                ),
                                SmartNudgesCard(
                                  maxVisible: 1,
                                  isAmountsHidden: isAmountsHidden,
                                ),
                              ],

                              // Tier 5: Wealth & Accounts summary (2-column on >= 340px)
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final useGrid =
                                      constraints.maxWidth >= 340 &&
                                      MediaQuery.textScalerOf(context)
                                              .scale(14) <=
                                          18;
                                  if (!useGrid) {
                                    return const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        SavingsVaultCard(),
                                        SizedBox(height: 12),
                                        AccountsSummaryCard(),
                                      ],
                                    );
                                  }
                                  return const IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(
                                          child: SavingsVaultCard(
                                            compact: true,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: AccountsSummaryCard(
                                            compact: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
