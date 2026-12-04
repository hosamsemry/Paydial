import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';

class DashboardCycleSwitcherBar extends StatelessWidget {
  final String formattedRange;
  final bool isHistoricalCycle;
  final VoidCallback? onPreviousCycle;
  final VoidCallback? onNextCycle;
  final VoidCallback? onJumpToCurrent;

  const DashboardCycleSwitcherBar({
    super.key,
    required this.formattedRange,
    required this.isHistoricalCycle,
    required this.onPreviousCycle,
    required this.onNextCycle,
    required this.onJumpToCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = context.accentColor;

    return Container(
      key: const ValueKey('dashboard_cycle_switcher_bar'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHistoricalCycle
              ? accentColor.withValues(alpha: 0.45)
              : context.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          _buildArrowButton(
            context,
            key: const ValueKey('hero_prev_cycle_btn'),
            icon: Directionality.of(context) == TextDirection.rtl
                ? Icons.chevron_right_rounded
                : Icons.chevron_left_rounded,
            tooltip: context.l10n.previousCycleTooltip,
            onTap: onPreviousCycle,
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onJumpToCurrent == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onJumpToCurrent!();
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      (isHistoricalCycle
                              ? context.l10n.pastBudgetCycle
                              : context.l10n.currentBudgetCycle)
                          .toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 12,
                          color: isHistoricalCycle
                              ? accentColor
                              : context.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            formattedRange,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isHistoricalCycle
                                  ? accentColor
                                  : context.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          _buildArrowButton(
            context,
            key: const ValueKey('hero_next_cycle_btn'),
            icon: Directionality.of(context) == TextDirection.rtl
                ? Icons.chevron_left_rounded
                : Icons.chevron_right_rounded,
            tooltip: context.l10n.nextCycleTooltip,
            onTap: onNextCycle,
          ),
        ],
      ),
    );
  }

  Widget _buildArrowButton(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    final isEnabled = onTap != null;
    return IconButton(
      key: key,
      onPressed: isEnabled
          ? () {
              HapticFeedback.selectionClick();
              onTap();
            }
          : null,
      tooltip: tooltip,
      icon: Icon(
        icon,
        size: 20,
        color: isEnabled
            ? context.primaryColor
            : context.textTertiary.withValues(alpha: 0.35),
      ),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );
  }
}
