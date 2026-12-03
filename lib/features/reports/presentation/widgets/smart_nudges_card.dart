import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/preset_providers.dart';
import 'package:money_tracker/core/providers/transaction_providers.dart';
import 'package:money_tracker/features/bills/presentation/bill_form_sheet.dart';
import 'package:money_tracker/features/reports/domain/spending_pattern_service.dart';
import 'package:money_tracker/features/reports/presentation/pattern_providers.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

/// Quiet, dismissible card showing locally detected spending patterns with
/// 1-tap actions (add recurring bill, save preset, or inspect category).
class SmartNudgesCard extends ConsumerStatefulWidget {
  final int maxVisible;
  final bool isAmountsHidden;

  const SmartNudgesCard({
    super.key,
    this.maxVisible = 2,
    this.isAmountsHidden = false,
  });

  @override
  ConsumerState<SmartNudgesCard> createState() => _SmartNudgesCardState();
}

class _SmartNudgesCardState extends ConsumerState<SmartNudgesCard> {
  final Set<String> _busyNudgeIds = {};

  @override
  Widget build(BuildContext context) {
    final nudgesAsync = ref.watch(smartNudgesProvider);

    return nudgesAsync.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (nudges) {
        if (nudges.isEmpty) return const SizedBox.shrink();
        final shown = nudges.take(widget.maxVisible).toList();
        return _buildCard(context, shown);
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    List<SmartNudge> nudges,
  ) {
    final l10n = context.l10n;

    return Card(
      key: const ValueKey('smart_nudges_card'),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: context.primaryLightColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: context.primaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.smartInsightsTitle.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: context.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < nudges.length; i++) ...[
              if (i > 0) ...[
                Divider(height: 16, color: context.dividerColor),
              ],
              _NudgeItem(
                nudge: nudges[i],
                isAmountsHidden: widget.isAmountsHidden,
                isBusy: _busyNudgeIds.contains(nudges[i].id),
                onAction: () => _handleAction(context, nudges[i]),
                onDismiss: () {
                  HapticFeedback.selectionClick();
                  dismissSmartNudge(
                    ProviderScope.containerOf(context, listen: false),
                    nudges[i].id,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, SmartNudge nudge) async {
    if (_busyNudgeIds.contains(nudge.id)) return;
    HapticFeedback.selectionClick();
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = context.l10n;

    switch (nudge) {
      case RecurringBillNudge():
        await showBillForm(
          context,
          initialTitle: nudge.title,
          initialAmount: nudge.estimatedAmount,
          initialCategoryId: nudge.categoryId,
          initialDueDate: nudge.nextSuggestedDueDate,
        );
      case PresetSuggestionNudge():
        setState(() => _busyNudgeIds.add(nudge.id));
        try {
          final repo = container.read(presetRepositoryProvider);
          final messenger = ScaffoldMessenger.of(context);
          final undoLabel = l10n.undo;
          final savedMsg = l10n.nudgePresetSaved(nudge.title);
          final created = await repo.createPreset(
            title: nudge.title,
            type: TransactionType.expense,
            categoryId: nudge.categoryId,
            amount: nudge.amount,
            note: nudge.title,
          );
          container.read(refreshTriggerProvider.notifier).trigger();
          messenger
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(savedMsg),
                action: SnackBarAction(
                  label: undoLabel,
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    await repo.deletePreset(created.id);
                    container.read(refreshTriggerProvider.notifier).trigger();
                  },
                ),
              ),
            );
        } finally {
          if (mounted) setState(() => _busyNudgeIds.remove(nudge.id));
        }
      case PaceAnomalyNudge():
        _inspectCategory(container, nudge.categoryId);
      case WeekendHabitNudge():
        _inspectCategory(container, nudge.categoryId);
    }
  }

  void _inspectCategory(ProviderContainer container, String categoryId) {
    container.read(transactionTypeFilterProvider.notifier).set(null);
    container.read(noteSearchQueryProvider.notifier).set('');
    container.read(dateRangeFilterProvider.notifier).set(null);
    container.read(categoryFilterProvider.notifier).set(categoryId);
    container.read(currentNavigationIndexProvider.notifier).setIndex(1);
  }
}

class _NudgeItem extends StatelessWidget {
  final SmartNudge nudge;
  final bool isAmountsHidden;
  final bool isBusy;
  final VoidCallback onAction;
  final VoidCallback onDismiss;

  const _NudgeItem({
    required this.nudge,
    required this.isAmountsHidden,
    required this.isBusy,
    required this.onAction,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const masked = '••••';

    final IconData icon;
    final Color iconColor;
    final String body;
    final String actionLabel;

    switch (nudge) {
      case RecurringBillNudge(:final title, :final estimatedAmount, :final typicalDayOfMonth, :final cycleCount):
        icon = Icons.event_repeat_rounded;
        iconColor = context.primaryColor;
        final amt = isAmountsHidden
            ? masked
            : estimatedAmount.toFormattedString(
                currencySymbol: l10n.currencySymbol,
              );
        body = l10n.nudgeRecurringBillBody(title, amt, typicalDayOfMonth, cycleCount);
        actionLabel = l10n.nudgeAddAsBill;
      case PresetSuggestionNudge(:final title, :final amount, :final occurrences):
        icon = Icons.bolt_rounded;
        iconColor = context.savingsColor;
        final amt = isAmountsHidden
            ? masked
            : amount.toFormattedString(currencySymbol: l10n.currencySymbol);
        body = l10n.nudgePresetBody(title, amt, occurrences);
        actionLabel = l10n.nudgeSavePreset;
      case PaceAnomalyNudge(:final categoryName, :final percentAboveAverage, :final elapsedDays):
        icon = Icons.trending_up_rounded;
        iconColor = context.warningColor;
        body = l10n.nudgePaceAnomalyBody(
          l10n.localizedCategoryName(categoryName),
          percentAboveAverage,
          elapsedDays,
        );
        actionLabel = l10n.nudgeInspect;
      case WeekendHabitNudge(:final categoryName, :final weekendPercent):
        icon = Icons.weekend_outlined;
        iconColor = context.savingsColor;
        body = l10n.nudgeWeekendHabitBody(
          l10n.localizedCategoryName(categoryName),
          weekendPercent,
        );
        actionLabel = l10n.nudgeInspect;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                body,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  key: ValueKey('nudge_action_${nudge.id}'),
                  onPressed: isBusy ? null : onAction,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          key: ValueKey('nudge_dismiss_${nudge.id}'),
          icon: Icon(Icons.close_rounded, size: 18, color: context.textTertiary),
          tooltip: l10n.dismiss,
          onPressed: onDismiss,
        ),
      ],
    );
  }
}
