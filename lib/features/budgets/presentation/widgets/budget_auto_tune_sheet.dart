import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/features/budgets/domain/budget_auto_tuner_service.dart';
import 'package:paydial/features/budgets/presentation/auto_tune_providers.dart';

/// Opens the Smart Budget Auto-Tuner review sheet for [cycle].
Future<void> showBudgetAutoTuneSheet(
  BuildContext context, {
  required BudgetCycle cycle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => BudgetAutoTuneSheet(cycle: cycle),
  );
}

/// Quiet 1-line banner displayed on the Budgets screen when auto-tune has
/// actionable suggestions from recent closed cycles. Can be dismissed per cycle
/// via swipe or the close button (auto-tune remains reachable from the AppBar).
class BudgetAutoTuneBanner extends ConsumerWidget {
  final BudgetCycle cycle;

  const BudgetAutoTuneBanner({super.key, required this.cycle});

  void _dismiss(WidgetRef ref) {
    HapticFeedback.lightImpact();
    ref.read(autoTuneDismissedCyclesProvider.notifier).dismissCycle(cycle.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissedCycles = ref.watch(autoTuneDismissedCyclesProvider);
    if (dismissedCycles.contains(cycle.id)) return const SizedBox.shrink();

    final planAsync = ref.watch(budgetAutoTunePlanProvider(cycle));
    return planAsync.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (plan) {
        if (!plan.hasSuggestions) return const SizedBox.shrink();
        final l10n = context.l10n;
        return Dismissible(
          key: ValueKey('budget_auto_tune_dismissible_${cycle.id}'),
          direction: DismissDirection.horizontal,
          onDismissed: (_) => _dismiss(ref),
          child: Card(
            key: const ValueKey('budget_auto_tune_banner'),
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              onTap: () {
                HapticFeedback.selectionClick();
                showBudgetAutoTuneSheet(context, cycle: cycle);
              },
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 6, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: context.primaryLightColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.auto_fix_high_rounded,
                        size: 16,
                        color: context.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.autoTuneBannerText(
                          plan.adjustments.length,
                          plan.analyzedCycleCount,
                        ),
                        style: context.bodyStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.autoTuneReviewAction,
                      style: context.bodyStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: context.primaryColor,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('dismiss_auto_tune_banner_btn'),
                      tooltip: l10n.close,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: context.textTertiary,
                      ),
                      onPressed: () => _dismiss(ref),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Interactive bottom sheet allowing the user to inspect, toggle, and apply
/// deterministic envelope budget improvements in one tap (with Undo).
class BudgetAutoTuneSheet extends ConsumerStatefulWidget {
  final BudgetCycle cycle;

  const BudgetAutoTuneSheet({super.key, required this.cycle});

  @override
  ConsumerState<BudgetAutoTuneSheet> createState() =>
      _BudgetAutoTuneSheetState();
}

class _BudgetAutoTuneSheetState extends ConsumerState<BudgetAutoTuneSheet> {
  final Set<String> _deselectedIds = {};
  bool _updateDefaults = true;
  bool _applying = false;

  Future<void> _apply(List<BudgetAdjustment> selected) async {
    if (_applying || selected.isEmpty) return;
    setState(() => _applying = true);

    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final cycle = widget.cycle;
    final updateDefaults = _updateDefaults;

    try {
      final previous = await applyBudgetAdjustments(
        container: container,
        cycle: cycle,
        adjustments: selected,
        updateDefaultAllocations: updateDefaults,
      );
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);

      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.autoTuneAppliedSnackbar(selected.length)),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () async {
                HapticFeedback.lightImpact();
                await revertBudgetAdjustments(
                  container: container,
                  cycle: cycle,
                  previousBudgets: previous,
                  updateDefaultAllocations: updateDefaults,
                );
              },
            ),
          ),
        );
    } on Exception catch (_) {
      if (mounted) {
        setState(() => _applying = false);
        messenger
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final planAsync = ref.watch(budgetAutoTunePlanProvider(widget.cycle));
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: planAsync.when(
        loading: () => const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (_, _) => AppErrorState(
          onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
        ),
        data: (plan) {
          if (!plan.hasEnoughHistory) {
            return _buildInfoState(
              context,
              icon: Icons.history_rounded,
              iconColor: context.textSecondary,
              title: l10n.autoTuneNotEnoughHistoryTitle,
              body: l10n.autoTuneNotEnoughHistoryBody,
            );
          }

          if (plan.isAlreadyBalanced) {
            return _buildInfoState(
              context,
              icon: Icons.check_circle_outline_rounded,
              iconColor: context.incomeColor,
              title: l10n.autoTuneAlreadyBalancedTitle,
              body: l10n.autoTuneAlreadyBalancedBody(plan.analyzedCycleCount),
            );
          }

          final selected = plan.adjustments
              .where((a) => !_deselectedIds.contains(a.categoryId))
              .toList();
          final selectedNetMinor = selected.fold<int>(
            0,
            (s, a) => s + a.delta.inMinorUnits,
          );

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.78,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.autoTuneBudgetsTitle,
                  style: (context.textTheme.titleLarge ?? const TextStyle()).copyWith(fontWeight: FontWeight.w800, color: context.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.autoTuneSubtitle(plan.analyzedCycleCount),
                  style: context.bodyStyle(fontSize: 13, color: context.textSecondary),
                ),
                const SizedBox(height: 16),

                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Zero-sum swap highlights
                        if (plan.swaps.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: context.primaryLightColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: context.primaryColor
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.swap_horiz_rounded,
                                      size: 16,
                                      color: context.primaryColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.autoTuneSwapsHeader,
                                      style: context.captionStyle(fontWeight: FontWeight.w700, color: context.primaryColor),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ...plan.swaps.map(
                                  (swap) => Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      l10n.autoTuneSwapLine(
                                        swap.amount.toFormattedString(
                                          currencySymbol: l10n.currencySymbol,
                                        ),
                                        l10n.localizedCategoryName(
                                          swap.fromCategoryName,
                                        ),
                                        l10n.localizedCategoryName(
                                          swap.toCategoryName,
                                        ),
                                      ),
                                      style: context.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textPrimary),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        Text(
                          l10n.autoTuneReviewHeader,
                          style: context.captionStyle(fontWeight: FontWeight.w700, color: context.textSecondary),
                        ),
                        const SizedBox(height: 8),

                        ...plan.adjustments.map((adj) {
                          final checked =
                              !_deselectedIds.contains(adj.categoryId);
                          final deltaColor = adj.isIncrease
                              ? context.warningColor
                              : context.incomeColor;
                          final deltaBg = adj.isIncrease
                              ? context.warningLightColor
                              : context.incomeLightColor;
                          final signedDelta = adj.isIncrease
                              ? '+${adj.delta.toFormattedString(currencySymbol: l10n.currencySymbol)}'
                              : '-${Money.fromMinorUnits(-adj.delta.inMinorUnits).toFormattedString(currencySymbol: l10n.currencySymbol)}';
                          final medianStr = adj.medianSpend.toFormattedString(
                            currencySymbol: l10n.currencySymbol,
                          );
                          final reason = adj.isIncrease &&
                                  adj.overspentCycles > 0
                              ? l10n.autoTuneReasonOver(
                                  medianStr,
                                  adj.overspentCycles,
                                  adj.analyzedCycles,
                                )
                              : adj.isDecrease && adj.underusedCycles > 0
                                  ? l10n.autoTuneReasonUnder(
                                      medianStr,
                                      adj.underusedCycles,
                                      adj.analyzedCycles,
                                    )
                                  : l10n.autoTuneReasonTypical(medianStr);

                          return CheckboxListTile(
                            key: ValueKey('auto_tune_row_${adj.categoryId}'),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: context.primaryColor,
                            value: checked,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _deselectedIds.remove(adj.categoryId);
                                } else {
                                  _deselectedIds.add(adj.categoryId);
                                }
                              });
                            },
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.localizedCategoryName(
                                      adj.categoryName,
                                    ),
                                    style: context.bodyStyle(fontWeight: FontWeight.w700, color: context.textPrimary),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: deltaBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    signedDelta,
                                    style: context.captionStyle(fontWeight: FontWeight.w700, color: deltaColor),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text(
                                  '${adj.currentBudget.toFormattedString(currencySymbol: l10n.currencySymbol)} → ${adj.suggestedBudget.toFormattedString(currencySymbol: l10n.currencySymbol)}',
                                  style: context.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textPrimary),
                                ),
                                Text(
                                  reason,
                                  style: context.captionStyle(color: context.textSecondary),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                Divider(height: 16, color: context.dividerColor),
                CheckboxListTile(
                  key: const ValueKey('auto_tune_defaults_checkbox'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  activeColor: context.primaryColor,
                  value: _updateDefaults,
                  onChanged: (v) =>
                      setState(() => _updateDefaults = v ?? true),
                  title: Text(
                    l10n.autoTuneUpdateDefaults,
                    style: context.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textPrimary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    selectedNetMinor == 0
                        ? l10n.autoTuneNetBalanced
                        : l10n.autoTuneNetDelta(
                            selectedNetMinor > 0
                                ? '+${Money.fromMinorUnits(selectedNetMinor).toFormattedString(currencySymbol: l10n.currencySymbol)}'
                                : '-${Money.fromMinorUnits(-selectedNetMinor).toFormattedString(currencySymbol: l10n.currencySymbol)}',
                          ),
                    style: context.captionStyle(fontWeight: FontWeight.w600, color: selectedNetMinor == 0
                          ? context.incomeColor
                          : context.textSecondary),
                  ),
                ),
                ElevatedButton(
                  key: const ValueKey('auto_tune_apply_btn'),
                  onPressed:
                      (_applying || selected.isEmpty) ? null : () => _apply(selected),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: _applying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.autoTuneApplyButton(selected.length)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoState(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String body,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Icon(icon, size: 40, color: iconColor),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: (context.textTheme.titleLarge ?? const TextStyle()).copyWith(fontSize: 17, fontWeight: FontWeight.w700, color: context.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: context.bodyStyle(fontSize: 13, color: context.textSecondary, height: 1.45),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
