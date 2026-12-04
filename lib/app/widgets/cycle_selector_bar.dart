import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';

/// Unified cycle switcher bar used across Transactions, Budgets, and Insights.
///
/// Offers 1-tap previous/next stepping with RTL-mirrored chevrons plus a
/// tappable center pill that opens a modal bottom sheet listing all cycles.
class CycleSelectorBar extends StatelessWidget {
  final List<BudgetCycle> cycles;
  final BudgetCycle selectedCycle;
  final String? currentCycleId;
  final ValueChanged<BudgetCycle> onCycleSelected;

  const CycleSelectorBar({
    super.key,
    required this.cycles,
    required this.selectedCycle,
    required this.onCycleSelected,
    this.currentCycleId,
  });

  Future<void> _showCyclePickerSheet(BuildContext context) async {
    HapticFeedback.selectionClick();
    final picked = await showModalBottomSheet<BudgetCycle>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => _CyclePickerSheet(
        cycles: cycles,
        selectedId: selectedCycle.id,
        currentCycleId: currentCycleId,
      ),
    );
    if (picked != null && picked.id != selectedCycle.id) {
      HapticFeedback.selectionClick();
      onCycleSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final index = cycles.indexWhere((c) => c.id == selectedCycle.id);
    final prevCycle =
        (index >= 0 && index < cycles.length - 1) ? cycles[index + 1] : null;
    final nextCycle = index > 0 ? cycles[index - 1] : null;
    final isCurrent = currentCycleId != null && selectedCycle.id == currentCycleId;
    final isHistorical = currentCycleId != null && !isCurrent;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      key: const ValueKey('cycle_selector_bar'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: context.backgroundColor,
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('cycle_selector_prev'),
            tooltip: context.l10n.previousCycleTooltip,
            icon: Icon(
              isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
              color: prevCycle != null
                  ? context.textPrimary
                  : context.textTertiary.withValues(alpha: 0.4),
            ),
            onPressed: prevCycle == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onCycleSelected(prevCycle);
                  },
          ),
          Expanded(
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  border: Border.all(
                    color: isHistorical
                        ? context.primaryColor.withValues(alpha: 0.5)
                        : context.borderColor,
                  ),
                  boxShadow: context.cardShadow,
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  child: InkWell(
                    key: const ValueKey('cycle_selector_pill'),
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    onTap: () => _showCyclePickerSheet(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isCurrent) ...[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: context.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                          ],
                          Flexible(
                            child: Text(
                              selectedCycle.formattedRange,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (context.textTheme.labelLarge ??
                                      const TextStyle())
                                  .copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isHistorical
                                        ? context.primaryColor
                                        : context.textPrimary,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: isHistorical
                                ? context.primaryColor
                                : context.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('cycle_selector_next'),
            tooltip: context.l10n.nextCycleTooltip,
            icon: Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              color: nextCycle != null
                  ? context.textPrimary
                  : context.textTertiary.withValues(alpha: 0.4),
            ),
            onPressed: nextCycle == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onCycleSelected(nextCycle);
                  },
          ),
        ],
      ),
    );
  }
}

class _CyclePickerSheet extends StatelessWidget {
  final List<BudgetCycle> cycles;
  final String selectedId;
  final String? currentCycleId;

  const _CyclePickerSheet({
    required this.cycles,
    required this.selectedId,
    required this.currentCycleId,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.6;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 16;

    return ConstrainedBox(
      key: const ValueKey('cycle_picker_sheet'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.selectCycleTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: context.l10n.close,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(12, 8, 12, bottomPadding),
              itemCount: cycles.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final c = cycles[index];
                final isSelected = c.id == selectedId;
                final isCurrent = currentCycleId != null && c.id == currentCycleId;

                return ListTile(
                  selected: isSelected,
                  selectedTileColor: context.primaryLightColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                  ),
                  title: Text(
                    c.formattedRange,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? context.primaryColor
                          : context.textPrimary,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.primaryLightColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            context.l10n.currentCycleBadge,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: context.primaryColor,
                            ),
                          ),
                        ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: context.primaryColor,
                        ),
                      ],
                    ],
                  ),
                  onTap: () => Navigator.pop(context, c),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
