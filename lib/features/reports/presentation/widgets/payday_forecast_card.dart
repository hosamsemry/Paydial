import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/features/reports/domain/cycle_forecast_service.dart';
import 'package:paydial/features/reports/presentation/forecast_providers.dart';

/// Dashboard card showing the deterministic Payday Runway & Category Burn-Rate
/// forecast for the active budget cycle.
class PaydayForecastCard extends ConsumerStatefulWidget {
  final bool isAmountsHidden;

  const PaydayForecastCard({
    super.key,
    this.isAmountsHidden = false,
  });

  @override
  ConsumerState<PaydayForecastCard> createState() => _PaydayForecastCardState();
}

class _PaydayForecastCardState extends ConsumerState<PaydayForecastCard> {
  static const String _masked = '••••';
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final forecastAsync = ref.watch(currentCycleForecastProvider);

    return forecastAsync.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (forecast) {
        if (forecast == null) return const SizedBox.shrink();
        return _buildCard(context, forecast);
      },
    );
  }

  Widget _buildCard(BuildContext context, CycleForecast forecast) {
    final l10n = context.l10n;
    final hidden = widget.isAmountsHidden;
    final onTrack = forecast.isOnTrack;
    final statusColor = onTrack ? context.incomeColor : context.warningColor;
    final statusBg =
        onTrack ? context.incomeLightColor : context.warningLightColor;

    final String headline;
    if (onTrack) {
      final surplusStr = hidden
          ? _masked
          : forecast.projectedSurplus.toFormattedString(
              currencySymbol: l10n.currencySymbol,
            );
      headline = l10n.forecastOnTrackHeadline(surplusStr);
    } else {
      final shortfallStr = hidden
          ? _masked
          : forecast.projectedShortfall.toFormattedString(
              currencySymbol: l10n.currencySymbol,
            );
      final days = forecast.daysBeforePayday;
      headline = (days != null && days > 0)
          ? l10n.forecastShortfallHeadline(shortfallStr, days)
          : l10n.forecastShortfallNoDaysHeadline(shortfallStr);
    }

    final paceStr = hidden
        ? _masked
        : forecast.dailyBurnRate.toFormattedString(
            currencySymbol: l10n.currencySymbol,
          );

    final atRisk = forecast.atRiskCategories;
    final visibleRisk = _expanded ? atRisk : atRisk.take(2).toList();
    final hiddenCount = atRisk.length - visibleRisk.length;

    return Card(
      key: const ValueKey('payday_forecast_card'),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: eyebrow + current daily pace pill
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    onTrack
                        ? Icons.trending_up_rounded
                        : Icons.schedule_rounded,
                    size: 16,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.paydayForecastTitle.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.forecastCurrentPaceLabel(paceStr),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Plain-language headline
            Text(
              headline,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: context.textPrimary,
              ),
            ),

            // Coaching pill when off-track (hide if cap is 0 — already depleted)
            if (!onTrack &&
                forecast.recommendedDailyCap != null &&
                forecast.recommendedDailyCap!.inMinorUnits > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: context.surfaceVariantColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 15,
                      color: context.primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.forecastDailyCapTip(
                          hidden
                              ? _masked
                              : forecast.recommendedDailyCap!.toFormattedString(
                                  currencySymbol: l10n.currencySymbol,
                                ),
                        ),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Early-warning category burn-rate list
            if (atRisk.isNotEmpty) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: context.dividerColor),
              const SizedBox(height: 10),
              Text(
                l10n.forecastBurningFastHeader,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: context.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              ...visibleRisk.map(
                (cat) => _CategoryBurnRow(
                  forecast: cat,
                  isAmountsHidden: hidden,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(focusedBudgetCategoryIdProvider.notifier)
                        .focus(cat.categoryId);
                    ref.read(currentNavigationIndexProvider.notifier).setIndex(2);
                  },
                ),
              ),
              if (hiddenCount > 0)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _expanded = true);
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    child: Text(l10n.andMoreCount(hiddenCount)),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryBurnRow extends StatelessWidget {
  final CategoryBurnForecast forecast;
  final bool isAmountsHidden;
  final VoidCallback onTap;

  const _CategoryBurnRow({
    required this.forecast,
    required this.isAmountsHidden,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizedCat = l10n.localizedCategoryName(forecast.categoryName);
    final capStr = isAmountsHidden
        ? '••••'
        : forecast.suggestedDailyCap.toFormattedString(
            currencySymbol: l10n.currencySymbol,
          );
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Row(
          children: [
            Icon(
              Icons.local_fire_department_outlined,
              size: 16,
              color: context.warningColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.forecastCategoryEarlyWarning(
                      localizedCat,
                      forecast.daysBeforePayday,
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  if (forecast.suggestedDailyCap.inMinorUnits > 0)
                    Text(
                      l10n.forecastCategoryCapSuggestion(capStr),
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              size: 18,
              color: context.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
