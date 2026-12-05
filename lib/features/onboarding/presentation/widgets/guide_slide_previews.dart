import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';

/// Slide 1 preview: compact Editorial Hero card reflecting the user's chosen
/// currency and budget cycle start day.
class GuideCyclePreview extends ConsumerWidget {
  const GuideCyclePreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    ref.watch(primaryCurrencyProvider);
    final startDay = ref.watch(budgetCycleStartDayProvider).asData?.value;
    final cycleLabel = (startDay == null || startDay == 1)
        ? l10n.calendarMonth
        : l10n.settingsCycleSummary(startDay);
    final dailySample = const Money.fromMinorUnits(18500).toFormattedString();

    return Container(
      key: const ValueKey('guide_preview_cycle'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.heroSurfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.heroBorderColor),
        boxShadow: context.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: context.heroTrackColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 12,
                      color: context.heroAccentColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      cycleLabel,
                      style: context.captionStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.heroTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.speed_rounded,
                size: 18,
                color: context.heroAccentColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            context.overlineText(l10n.guidePreviewDailySafe),
            style: context.overlineStyle(
              fontSize: 10,
              color: context.heroTextSecondary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dailySample,
            style: context.amountStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: context.heroTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            child: LinearProgressIndicator(
              value: 0.62,
              minHeight: 6,
              backgroundColor: context.heroTrackColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                context.heroAccentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 2 preview: built-in amount calculator expression + 1-tap preset chips.
class GuideLoggingPreview extends ConsumerWidget {
  const GuideLoggingPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    ref.watch(primaryCurrencyProvider);
    final totalSample = const Money.fromMinorUnits(7500).toFormattedString();
    final coffeeSample = const Money.fromMinorUnits(4500).toFormattedString();
    final rideSample = const Money.fromMinorUnits(3000).toFormattedString();

    return Container(
      key: const ValueKey('guide_preview_logging'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: context.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: context.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calculate_outlined,
                  size: 18,
                  color: context.incomeColor,
                ),
                const SizedBox(width: 10),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '45 + 30',
                    style: context.amountStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '= $totalSample',
                  style: context.amountStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.incomeColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MiniPresetChip(
                icon: Icons.coffee_outlined,
                label: l10n.guidePreviewCoffee,
                amount: coffeeSample,
              ),
              _MiniPresetChip(
                icon: Icons.local_taxi_outlined,
                label: l10n.guidePreviewRide,
                amount: rideSample,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniPresetChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String amount;

  const _MiniPresetChip({
    required this.icon,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: context.primaryLightColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(
          color: context.primaryColor.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: context.primaryColor),
          const SizedBox(width: 6),
          Text(
            '$label · $amount',
            style: context.captionStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 3 preview: mini envelope progress card + Manage quick-access pills.
class GuideManagePreview extends StatelessWidget {
  const GuideManagePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tools = <(IconData, String)>[
      (Icons.event_repeat_rounded, l10n.manageToolBills),
      (Icons.savings_outlined, l10n.manageToolGoals),
      (Icons.account_balance_outlined, l10n.manageToolAccounts),
      (Icons.bolt_rounded, l10n.manageToolPresets),
    ];

    return Container(
      key: const ValueKey('guide_preview_manage'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: context.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: context.savingsLightColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.restaurant_outlined,
                  size: 16,
                  color: context.savingsColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.localizedCategoryName('Food'),
                          style: context.bodyStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '65%',
                          style: context.captionStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      child: LinearProgressIndicator(
                        value: 0.65,
                        minHeight: 6,
                        backgroundColor: context.surfaceVariantColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          context.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (icon, label) in tools)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.backgroundColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 13, color: context.primaryColor),
                      const SizedBox(width: 5),
                      Text(
                        label,
                        style: context.captionStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Slide 4 preview: on-device encryption badge + mini offline trend sparkline.
class GuideInsightsPreview extends StatelessWidget {
  const GuideInsightsPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const barHeights = <double>[22, 34, 26, 42, 30];

    return Container(
      key: const ValueKey('guide_preview_insights'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: context.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: context.primaryLightColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 14,
                        color: context.primaryColor,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.guidePreviewOnDevice,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.captionStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: context.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.auto_graph_rounded,
                      size: 15,
                      color: context.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.guidePreviewOfflineInsights,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.captionStyle(
                          fontSize: 12,
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            height: 46,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < barHeights.length; i++)
                  Container(
                    width: 8,
                    height: barHeights[i],
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      color: i == barHeights.length - 2
                          ? context.primaryColor
                          : context.primaryColor.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
