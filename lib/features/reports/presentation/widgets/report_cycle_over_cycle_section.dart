import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/date/budget_cycle_calculator.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';

class ReportCycleOverCycleSection extends ConsumerWidget {
  final BudgetCycle activeCycle;
  final CycleSummary currentSummary;

  const ReportCycleOverCycleSection({
    super.key,
    required this.activeCycle,
    required this.currentSummary,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prevCycleAsync = ref.watch(previousCycleProvider(activeCycle));
    final prevCycle = prevCycleAsync.value;
    if (prevCycle == null) {
      return prevCycleAsync.hasError
          ? AppErrorState.inline(
              onRetry: () =>
                  ref.read(refreshTriggerProvider.notifier).trigger(),
            )
          : const Center(child: CircularProgressIndicator());
    }
    final prevSummaryAsync = ref.watch(cycleSummaryProvider(prevCycle));
    final activeDays =
        BudgetCycleCalculator.calendarDaysBetween(
          activeCycle.startDate,
          activeCycle.endDate,
        ) +
        1;
    final prevDays =
        BudgetCycleCalculator.calendarDaysBetween(
          prevCycle.startDate,
          prevCycle.endDate,
        ) +
        1;
    final prevIsShorter = prevDays < activeDays - 3;

    return prevSummaryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => AppErrorState.inline(
        onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
      ),
      data: (prevSummary) {
        final currentSpentMinor = currentSummary.totalSpent.inMinorUnits;
        final prevSpentMinor = prevSummary.totalSpent.inMinorUnits;
        final spentDeltaMinor = currentSpentMinor - prevSpentMinor;

        final double? spendPctChange = prevSpentMinor > 0
            ? ((currentSpentMinor - prevSpentMinor) / prevSpentMinor) * 100.0
            : null;
        final currentNetMinor = currentSummary.netRemainingTotal.inMinorUnits;
        final currencySymbol = context.l10n.currencySymbol;

        final categoryMap =
            <String, ({String name, Money currentSpent, Money prevSpent})>{};
        for (final b in currentSummary.categoryBudgets) {
          categoryMap[b.categoryId] = (
            name: b.categoryName,
            currentSpent: b.spentAmount,
            prevSpent: const Money.zero(),
          );
        }
        for (final b in prevSummary.categoryBudgets) {
          if (categoryMap.containsKey(b.categoryId)) {
            final existing = categoryMap[b.categoryId]!;
            categoryMap[b.categoryId] = (
              name: existing.name,
              currentSpent: existing.currentSpent,
              prevSpent: b.spentAmount,
            );
          } else {
            categoryMap[b.categoryId] = (
              name: b.categoryName,
              currentSpent: const Money.zero(),
              prevSpent: b.spentAmount,
            );
          }
        }

        final comparedCategories =
            categoryMap.values
                .where(
                  (item) =>
                      item.currentSpent.inMinorUnits > 0 ||
                      item.prevSpent.inMinorUnits > 0,
                )
                .toList()
              ..sort((a, b) {
                final deltaA =
                    a.currentSpent.inMinorUnits - a.prevSpent.inMinorUnits;
                final deltaB =
                    b.currentSpent.inMinorUnits - b.prevSpent.inMinorUnits;
                return deltaB.compareTo(deltaA);
              });

        final isFirstCycleBaseline =
            prevSpentMinor == 0 &&
            prevSummary.totalIncome.inMinorUnits == 0 &&
            prevSummary.totalBudgeted.inMinorUnits == 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (prevIsShorter && !isFirstCycleBaseline)
              _InfoBanner(
                key: const ValueKey('previous_cycle_shorter_note'),
                backgroundColor: context.surfaceVariantColor,
                iconColor: context.textSecondary,
                text: context.l10n.previousCycleShorter(prevDays),
              ),
            if (isFirstCycleBaseline)
              _InfoBanner(
                backgroundColor: context.savingsLightColor,
                iconColor: context.savingsColor,
                text: context.l10n.noTransactionsPreviousCycle,
              ),

            // Unified Editorial MoM Overview Card
            _CycleComparisonOverviewCard(
              comparingText: context.l10n.comparingCyclesText(
                activeCycle.shortLabel,
                prevCycle.shortLabel,
              ),
              spentDeltaMinor: spentDeltaMinor,
              spendPctChange: spendPctChange,
              currentIncome: currentSummary.totalIncome.toFormattedString(
                currencySymbol: currencySymbol,
              ),
              prevIncome: prevSummary.totalIncome.toFormattedString(
                currencySymbol: currencySymbol,
              ),
              currentExpenses: currentSummary.totalSpent.toFormattedString(
                currencySymbol: currencySymbol,
              ),
              prevExpenses: prevSummary.totalSpent.toFormattedString(
                currencySymbol: currencySymbol,
              ),
              currentNet: currentSummary.netRemainingTotal.toFormattedString(
                showSign: true,
                currencySymbol: currencySymbol,
              ),
              prevNet: prevSummary.netRemainingTotal.toFormattedString(
                showSign: true,
                currencySymbol: currencySymbol,
              ),
              isNetPositive: currentNetMinor >= 0,
            ),

            if (comparedCategories.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (var i = 0; i < comparedCategories.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _ComparedCategoryCard(
                  name: comparedCategories[i].name,
                  currentSpent: comparedCategories[i].currentSpent,
                  prevSpent: comparedCategories[i].prevSpent,
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final Color backgroundColor;
  final Color iconColor;
  final String text;

  const _InfoBanner({
    super.key,
    required this.backgroundColor,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 17, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: context.captionStyle(
                fontSize: 12.5,
                color: context.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleComparisonOverviewCard extends StatelessWidget {
  final String comparingText;
  final int spentDeltaMinor;
  final double? spendPctChange;
  final String currentIncome;
  final String prevIncome;
  final String currentExpenses;
  final String prevExpenses;
  final String currentNet;
  final String prevNet;
  final bool isNetPositive;

  const _CycleComparisonOverviewCard({
    required this.comparingText,
    required this.spentDeltaMinor,
    required this.spendPctChange,
    required this.currentIncome,
    required this.prevIncome,
    required this.currentExpenses,
    required this.prevExpenses,
    required this.currentNet,
    required this.prevNet,
    required this.isNetPositive,
  });

  @override
  Widget build(BuildContext context) {
    final isIncrease = spentDeltaMinor > 0;
    final isDecrease = spentDeltaMinor < 0;
    final accent = isIncrease
        ? context.overspentColor
        : (isDecrease ? context.incomeColor : context.textSecondary);
    final pillBg = isIncrease
        ? context.overspentLightColor
        : (isDecrease ? context.incomeLightColor : context.surfaceVariantColor);
    final currencySymbol = context.l10n.currencySymbol;

    final badgeText = spentDeltaMinor == 0
        ? context.l10n.identical
        : isIncrease
        ? spendPctChange != null
              ? '+${spendPctChange!.toStringAsFixed(1)}%'
              : context.l10n.spendIncreased
        : spendPctChange != null
        ? '-${spendPctChange!.abs().toStringAsFixed(1)}%'
        : context.l10n.spendDecreased;

    final headlineText = spentDeltaMinor == 0
        ? context.l10n.zeroDiffNotice
        : isIncrease
        ? context.l10n.varianceVsLastCycle(
            Money.fromMinorUnits(
              spentDeltaMinor,
            ).toFormattedString(currencySymbol: currencySymbol),
            true,
          )
        : context.l10n.varianceVsLastCycle(
            Money.fromMinorUnits(
              -spentDeltaMinor,
            ).toFormattedString(currencySymbol: currencySymbol),
            false,
          );

    return Container(
      decoration: context.editorialCardDecoration(radius: AppTheme.radiusLg),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Comparing cycles metadata + variance pill
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.compare_arrows_rounded,
                      size: 15,
                      color: context.primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        comparingText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.captionStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  border: Border.all(color: accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (spentDeltaMinor != 0) ...[
                      Icon(
                        isIncrease
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 13,
                        color: accent,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      badgeText,
                      style: context.captionStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2. Hero Spending Variance Headline
          Text(
            context.l10n.totalSpendingVariance,
            style: context.captionStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              headlineText,
              maxLines: 1,
              style: context.amountStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: accent,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isIncrease
                ? context.l10n.spendingIncreasedDesc
                : (isDecrease
                      ? context.l10n.spendingDecreasedDesc
                      : context.l10n.spendingMatchesDesc),
            style: context.captionStyle(
              fontSize: 12.5,
              color: context.textSecondary,
            ),
          ),

          const SizedBox(height: 16),
          Divider(height: 1, color: context.dividerColor),
          const SizedBox(height: 16),

          // 3. Two spacious metric tiles: Income & Expenses (12px gap)
          Row(
            children: [
              Expanded(
                child: _ComparisonStatTile(
                  label: context.l10n.incomeLabel,
                  currentValue: currentIncome,
                  prevValue: prevIncome,
                  valueColor: context.incomeColor,
                  badgeBg: context.incomeLightColor,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ComparisonStatTile(
                  label: context.l10n.expensesLabel,
                  currentValue: currentExpenses,
                  prevValue: prevExpenses,
                  valueColor: context.expenseColor,
                  badgeBg: context.expenseLightColor,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 4. Full-width Net Savings comparison strip (zero crowding)
          _NetSavingsStrip(
            label: context.l10n.netSavingsLabel,
            currentValue: currentNet,
            prevValue: prevNet,
            valueColor: isNetPositive
                ? context.incomeColor
                : context.overspentColor,
          ),
        ],
      ),
    );
  }
}

class _ComparisonStatTile extends StatelessWidget {
  final String label;
  final String currentValue;
  final String prevValue;
  final Color valueColor;
  final Color badgeBg;
  final IconData icon;

  const _ComparisonStatTile({
    required this.label,
    required this.currentValue,
    required this.prevValue,
    required this.valueColor,
    required this.badgeBg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? context.backgroundColor
            : context.backgroundColor.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: context.borderColor.withValues(alpha: isDark ? 0.85 : 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 12, color: valueColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.captionStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              currentValue,
              maxLines: 1,
              style: context.amountStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.l10n.prevPrefix(prevValue),
              maxLines: 1,
              style: context.amountStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: context.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NetSavingsStrip extends StatelessWidget {
  final String label;
  final String currentValue;
  final String prevValue;
  final Color valueColor;

  const _NetSavingsStrip({
    required this.label,
    required this.currentValue,
    required this.prevValue,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isDark
            ? context.backgroundColor
            : context.backgroundColor.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: context.borderColor.withValues(alpha: isDark ? 0.85 : 0.75),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.captionStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    currentValue,
                    maxLines: 1,
                    style: context.amountStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: valueColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                context.l10n.prevPrefix(prevValue),
                maxLines: 1,
                style: context.amountStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: context.textTertiary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparedCategoryCard extends StatelessWidget {
  final String name;
  final Money currentSpent;
  final Money prevSpent;

  const _ComparedCategoryCard({
    required this.name,
    required this.currentSpent,
    required this.prevSpent,
  });

  @override
  Widget build(BuildContext context) {
    final diffMinor = currentSpent.inMinorUnits - prevSpent.inMinorUnits;
    final prevMinor = prevSpent.inMinorUnits;
    final currentMinor = currentSpent.inMinorUnits;
    final double? catPctChange = prevMinor > 0
        ? (diffMinor / prevMinor) * 100.0
        : null;
    final currencySymbol = context.l10n.currencySymbol;

    final maxMinor = math.max(1, math.max(currentMinor, prevMinor));
    final currentFraction = (currentMinor / maxMinor).clamp(0.0, 1.0);
    final prevFraction = (prevMinor / maxMinor).clamp(0.0, 1.0);

    final badgeColor = prevMinor == 0
        ? context.savingsColor
        : (diffMinor > 0
              ? context.overspentColor
              : (diffMinor < 0 ? context.incomeColor : context.textSecondary));
    final badgeBg = prevMinor == 0
        ? context.savingsLightColor
        : (diffMinor > 0
              ? context.overspentLightColor
              : (diffMinor < 0
                    ? context.incomeLightColor
                    : context.surfaceVariantColor));
    final currentBarColor = prevMinor == 0
        ? context.savingsColor
        : (diffMinor > 0
              ? context.overspentColor
              : (diffMinor < 0 ? context.incomeColor : context.primaryColor));

    final badgeLabel = prevMinor == 0
        ? context.l10n.newBadge
        : (diffMinor > 0
              ? '+${Money.fromMinorUnits(diffMinor).toFormattedString(decimalDigits: 0, currencySymbol: currencySymbol)}${catPctChange != null ? " (+${catPctChange.toStringAsFixed(0)}%)" : ""}'
              : (diffMinor < 0
                    ? '-${Money.fromMinorUnits(-diffMinor).toFormattedString(decimalDigits: 0, currencySymbol: currencySymbol)}${catPctChange != null ? " (-${catPctChange.abs().toStringAsFixed(0)}%)" : ""}'
                    : context.l10n.sameBadge));

    return Container(
      decoration: context.editorialCardDecoration(radius: AppTheme.radiusMd),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.localizedCategoryName(name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.bodyStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                child: Text(
                  badgeLabel,
                  style: context.amountStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ComparisonBarRow(
            label: context.l10n.currentPrefix(
              currentSpent.toFormattedString(currencySymbol: currencySymbol),
            ),
            fraction: currentFraction,
            barColor: currentBarColor,
            barHeight: 7,
            isPrimary: true,
          ),
          const SizedBox(height: 8),
          _ComparisonBarRow(
            label: context.l10n.previousPrefix(
              prevSpent.toFormattedString(currencySymbol: currencySymbol),
            ),
            fraction: prevFraction,
            barColor: context.textTertiary.withValues(alpha: 0.4),
            barHeight: 5,
            isPrimary: false,
          ),
        ],
      ),
    );
  }
}

class _ComparisonBarRow extends StatelessWidget {
  final String label;
  final double fraction;
  final Color barColor;
  final double barHeight;
  final bool isPrimary;

  const _ComparisonBarRow({
    required this.label,
    required this.fraction,
    required this.barColor,
    required this.barHeight,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.amountStyle(
            fontSize: isPrimary ? 12.5 : 11.5,
            fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
            color: isPrimary ? context.textPrimary : context.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        LayoutBuilder(
          builder: (context, constraints) {
            final targetWidth = fraction <= 0
                ? 0.0
                : math.max(6.0, constraints.maxWidth * fraction);
            return Container(
              height: barHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.surfaceVariantColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              ),
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                height: barHeight,
                width: targetWidth,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
