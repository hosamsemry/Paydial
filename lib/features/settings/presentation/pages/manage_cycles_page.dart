import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/bill_providers.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/providers/savings_providers.dart';
import 'package:paydial/features/budgets/data/budget_cycle_repository.dart';
import 'package:paydial/features/budgets/presentation/auto_tune_providers.dart';
import 'package:paydial/features/settings/presentation/widgets/settings_page_scaffold.dart';

/// Lists every recorded budget cycle with a live summary of its records and
/// lets the user permanently delete a past cycle or clear and reset the
/// current cycle.
class ManageCyclesPage extends ConsumerStatefulWidget {
  const ManageCyclesPage({super.key});

  @override
  ConsumerState<ManageCyclesPage> createState() => _ManageCyclesPageState();
}

class _ManageCyclesPageState extends ConsumerState<ManageCyclesPage> {
  String? _busyCycleId;

  Future<void> _confirmAndRemoveCycle(
    BudgetCycle cycle,
    CycleDataCounts counts, {
    required bool isCurrent,
  }) async {
    if (_busyCycleId != null) return;
    HapticFeedback.selectionClick();

    final l10n = context.l10n;
    final bullets = _buildDetailLines(l10n, counts, isCurrent: isCurrent);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: dialogCtx.overspentColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isCurrent
                      ? l10n.clearCycleDialogTitle
                      : l10n.deleteCycleDialogTitle,
                  style: dialogCtx.titleStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCurrent
                      ? l10n.clearCycleDialogLead(cycle.formattedRange)
                      : l10n.deleteCycleDialogLead(cycle.formattedRange),
                  style: dialogCtx.bodyStyle(
                    fontSize: 13.5,
                    color: dialogCtx.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: dialogCtx.backgroundColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: dialogCtx.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < bullets.length; i++) ...[
                        if (i > 0) const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: dialogCtx.overspentColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                bullets[i],
                                style: dialogCtx.bodyStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.deleteCycleCannotUndo,
                  style: dialogCtx.captionStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: dialogCtx.overspentColor,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              key: const ValueKey('confirm_remove_cycle_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: dialogCtx.overspentColor,
                foregroundColor: dialogCtx.onOverspentColor,
              ),
              onPressed: () => Navigator.pop(dialogCtx, true),
              child: Text(
                isCurrent
                    ? l10n.clearCycleConfirmButton
                    : l10n.deleteCycleConfirmButton,
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busyCycleId = cycle.id);
    final messenger = ScaffoldMessenger.of(context);
    final primaryColor = context.primaryColor;
    final successMsg = isCurrent
        ? context.l10n.cycleClearedSnackbar
        : context.l10n.cycleDeletedSnackbar;

    try {
      await ref
          .read(budgetCycleRepositoryProvider)
          .deleteCycleData(cycle, keepCycleShell: isCurrent);

      if (isCurrent) {
        await ref
            .read(savingsSyncServiceProvider)
            .syncSavingsBudgetForCycle(cycleId: cycle.id);
      }

      try {
        await ref.read(billServiceProvider).rescheduleReminders();
      } catch (_) {
        // Notification plugin may be unavailable in headless environments.
      }

      if (ref.read(selectedCycleProvider)?.id == cycle.id) {
        ref.read(selectedCycleProvider.notifier).select(null);
      }
      if (ref.read(dashboardCycleProvider)?.id == cycle.id) {
        ref.read(dashboardCycleProvider.notifier).select(null);
      }
      ref.invalidate(autoTuneDismissedCyclesProvider);
      ref.read(refreshTriggerProvider.notifier).trigger();

      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(successMsg), backgroundColor: primaryColor),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyCycleId = null);
      }
    }
  }

  List<String> _buildDetailLines(
    AppLocalizations l10n,
    CycleDataCounts counts, {
    required bool isCurrent,
  }) {
    final lines = <String>[
      if (counts.transactionsCount > 0)
        l10n.manageCyclesTransactionsCount(counts.transactionsCount),
      if (counts.transfersCount > 0)
        l10n.manageCyclesTransfersCount(counts.transfersCount),
      if (counts.billOccurrencesCount > 0)
        l10n.manageCyclesRecurringCount(counts.billOccurrencesCount),
      if (counts.savingsSweepsCount > 0)
        l10n.manageCyclesSweepsCount(counts.savingsSweepsCount),
      isCurrent ? l10n.clearCycleBudgetsBullet : l10n.deleteCycleBudgetsBullet,
    ];
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final allCyclesAsync = ref.watch(allCyclesProvider);
    final currentCycleId = ref.watch(currentCycleProvider).asData?.value.id;

    return SettingsPageScaffold(
      title: context.l10n.manageCyclesTitle,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: context.editorialCardDecoration(
            color: context.surfaceVariantColor.withValues(alpha: 0.65),
            radius: AppTheme.radiusMd,
            elevated: false,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: context.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.manageCyclesInfoBanner,
                  style: context.captionStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        allCyclesAsync.when(
          skipLoadingOnReload: true,
          loading: () => const AppSkeletonList(itemCount: 3, itemHeight: 84),
          error: (_, _) => AppErrorState.inline(
            onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
          ),
          data: (cycles) {
            if (cycles.isEmpty) {
              return Container(
                decoration: context.editorialCardDecoration(
                  radius: AppTheme.radiusMd,
                ),
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    context.l10n.noCyclesRecordedYet,
                    style: context.bodyStyle(color: context.textSecondary),
                  ),
                ),
              );
            }

            return Column(
              children: [
                for (var i = 0; i < cycles.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _CycleManageCard(
                    cycle: cycles[i],
                    isCurrent:
                        currentCycleId != null &&
                        cycles[i].id == currentCycleId,
                    isBusy: _busyCycleId == cycles[i].id,
                    isAnyBusy: _busyCycleId != null,
                    onRemove: (counts) => _confirmAndRemoveCycle(
                      cycles[i],
                      counts,
                      isCurrent:
                          currentCycleId != null &&
                          cycles[i].id == currentCycleId,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CycleManageCard extends ConsumerWidget {
  final BudgetCycle cycle;
  final bool isCurrent;
  final bool isBusy;
  final bool isAnyBusy;
  final ValueChanged<CycleDataCounts> onRemove;

  const _CycleManageCard({
    required this.cycle,
    required this.isCurrent,
    required this.isBusy,
    required this.isAnyBusy,
    required this.onRemove,
  });

  String _formatSummary(AppLocalizations l10n, CycleDataCounts counts) {
    if (counts.isEmpty) return l10n.manageCyclesNoActivity;
    final parts = <String>[
      if (counts.transactionsCount > 0)
        l10n.manageCyclesTransactionsCount(counts.transactionsCount),
      if (counts.transfersCount > 0)
        l10n.manageCyclesTransfersCount(counts.transfersCount),
      if (counts.billOccurrencesCount > 0)
        l10n.manageCyclesRecurringCount(counts.billOccurrencesCount),
      if (counts.savingsSweepsCount > 0)
        l10n.manageCyclesSweepsCount(counts.savingsSweepsCount),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countsAsync = ref.watch(cycleDataCountsProvider(cycle));
    final l10n = context.l10n;
    final currencySymbol = l10n.currencySymbol;
    final counts = countsAsync.asData?.value;
    final hasTotals =
        counts != null &&
        (counts.totalIncome.inMinorUnits > 0 ||
            counts.totalExpenses.inMinorUnits > 0);

    return Container(
      key: ValueKey('manage_cycle_card_${cycle.id}'),
      decoration: context.editorialCardDecoration(radius: AppTheme.radiusMd),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          cycle.formattedRange,
                          style: context.titleStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: context.primaryLightColor,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusPill,
                              ),
                            ),
                            child: Text(
                              l10n.currentCycleBadge,
                              style: context.captionStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: context.primaryColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    countsAsync.when(
                      loading: () => Text(
                        '…',
                        style: context.captionStyle(
                          color: context.textTertiary,
                        ),
                      ),
                      error: (_, _) => Text(
                        l10n.manageCyclesNoActivity,
                        style: context.captionStyle(
                          color: context.textTertiary,
                        ),
                      ),
                      data: (data) => Text(
                        _formatSummary(l10n, data),
                        style: context.captionStyle(
                          fontSize: 12.5,
                          color: data.isEmpty
                              ? context.textTertiary
                              : context.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (isBusy)
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.overspentColor,
                  ),
                )
              else
                TextButton.icon(
                  key: ValueKey('remove_cycle_button_${cycle.id}'),
                  style: TextButton.styleFrom(
                    foregroundColor: context.overspentColor,
                    backgroundColor: context.overspentLightColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      side: BorderSide(
                        color: context.overspentColor.withValues(alpha: 0.22),
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: isAnyBusy
                      ? null
                      : () {
                          final snapshot =
                              counts ??
                              const CycleDataCounts(
                                transactionsCount: 0,
                                transfersCount: 0,
                                billOccurrencesCount: 0,
                                savingsSweepsCount: 0,
                              );
                          onRemove(snapshot);
                        },
                  icon: Icon(
                    isCurrent
                        ? Icons.restart_alt_rounded
                        : Icons.delete_outline_rounded,
                    size: 16,
                  ),
                  label: Text(
                    isCurrent ? l10n.clearCycleAction : l10n.deleteCycleAction,
                    style: context.captionStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: context.overspentColor,
                    ),
                  ),
                ),
            ],
          ),
          if (hasTotals) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _CycleTotalChip(
                    label: l10n.incomeLabel,
                    amount: counts.totalIncome.toFormattedString(
                      currencySymbol: currencySymbol,
                    ),
                    color: context.incomeColor,
                    icon: Icons.south_west_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CycleTotalChip(
                    label: l10n.expensesLabel,
                    amount: counts.totalExpenses.toFormattedString(
                      currencySymbol: currencySymbol,
                    ),
                    color: context.expenseColor,
                    icon: Icons.north_east_rounded,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CycleTotalChip extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final IconData icon;

  const _CycleTotalChip({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? context.backgroundColor
            : context.backgroundColor.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(
          color: context.borderColor.withValues(alpha: isDark ? 0.85 : 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.captionStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              amount,
              maxLines: 1,
              style: context.amountStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
