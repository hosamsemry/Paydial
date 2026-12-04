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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: context.surfaceVariantColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.compare_arrows_rounded,
                    size: 20,
                    color: context.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.comparingCyclesText(
                        activeCycle.shortLabel,
                        prevCycle.shortLabel,
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _SpendVarianceHeroCard(
              spentDeltaMinor: spentDeltaMinor,
              spendPctChange: spendPctChange,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ComparisonMetricTile(
                    label: context.l10n.expensesLabel,
                    currentValue: currentSummary.totalSpent.toFormattedString(),
                    prevValue: prevSummary.totalSpent.toFormattedString(),
                    valueColor: context.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ComparisonMetricTile(
                    label: context.l10n.incomeLabel,
                    currentValue: currentSummary.totalIncome
                        .toFormattedString(),
                    prevValue: prevSummary.totalIncome.toFormattedString(),
                    valueColor: context.incomeColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ComparisonMetricTile(
                    label: context.l10n.netSavingsLabel,
                    currentValue: currentSummary.netRemainingTotal
                        .toFormattedString(),
                    prevValue: prevSummary.netRemainingTotal
                        .toFormattedString(),
                    valueColor: currentNetMinor >= 0
                        ? context.incomeColor
                        : context.overspentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...comparedCategories.map(
              (cat) => _ComparedCategoryCard(
                name: cat.name,
                currentSpent: cat.currentSpent,
                prevSpent: cat.prevSpent,
              ),
            ),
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
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: context.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendVarianceHeroCard extends StatelessWidget {
  final int spentDeltaMinor;
  final double? spendPctChange;

  const _SpendVarianceHeroCard({
    required this.spentDeltaMinor,
    required this.spendPctChange,
  });

  @override
  Widget build(BuildContext context) {
    final accent = spentDeltaMinor > 0
        ? context.overspentColor
        : context.incomeColor;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.3)),
      ),
      color: accent.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.totalSpendingVariance,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: context.textSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    spentDeltaMinor == 0
                        ? context.l10n.identical
                        : spentDeltaMinor > 0
                        ? spendPctChange != null
                              ? '+${spendPctChange!.toStringAsFixed(1)}% ↗'
                              : context.l10n.spendIncreased
                        : spendPctChange != null
                        ? '-${spendPctChange!.abs().toStringAsFixed(1)}% ↘'
                        : context.l10n.spendDecreased,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              spentDeltaMinor == 0
                  ? context.l10n.zeroDiffNotice
                  : spentDeltaMinor > 0
                  ? context.l10n.varianceVsLastCycle(
                      Money.fromMinorUnits(spentDeltaMinor).toFormattedString(),
                      true,
                    )
                  : context.l10n.varianceVsLastCycle(
                      Money.fromMinorUnits(
                        -spentDeltaMinor,
                      ).toFormattedString(),
                      false,
                    ),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              spentDeltaMinor > 0
                  ? context.l10n.spendingIncreasedDesc
                  : (spentDeltaMinor < 0
                        ? context.l10n.spendingDecreasedDesc
                        : context.l10n.spendingMatchesDesc),
              style: TextStyle(fontSize: 12, color: context.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonMetricTile extends StatelessWidget {
  final String label;
  final String currentValue;
  final String prevValue;
  final Color valueColor;

  const _ComparisonMetricTile({
    required this.label,
    required this.currentValue,
    required this.prevValue,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: context.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              currentValue,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.prevPrefix(prevValue),
              style: TextStyle(fontSize: 12, color: context.textSecondary),
            ),
          ],
        ),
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
    final double? catPctChange = prevMinor > 0
        ? (diffMinor / prevMinor) * 100.0
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.localizedCategoryName(name),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: context.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: prevMinor == 0
                        ? context.savingsLightColor
                        : (diffMinor > 0
                              ? context.overspentColor.withValues(alpha: 0.12)
                              : (diffMinor < 0
                                    ? context.incomeColor.withValues(
                                        alpha: 0.12,
                                      )
                                    : context.surfaceVariantColor)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    prevMinor == 0
                        ? context.l10n.newBadge
                        : (diffMinor > 0
                              ? '+${(diffMinor / 100).toStringAsFixed(0)} ${context.l10n.currencySymbol} (${catPctChange != null ? "+${catPctChange.toStringAsFixed(0)}%" : ""} ↗)'
                              : (diffMinor < 0
                                    ? '-${(-diffMinor / 100).toStringAsFixed(0)} ${context.l10n.currencySymbol} (${catPctChange != null ? "-${catPctChange.abs().toStringAsFixed(0)}%" : ""} ↘)'
                                    : context.l10n.sameBadge)),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: prevMinor == 0
                          ? context.savingsColor
                          : (diffMinor > 0
                                ? context.overspentColor
                                : (diffMinor < 0
                                      ? context.incomeColor
                                      : context.textSecondary)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.currentPrefix(currentSpent.toFormattedString()),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  context.l10n.previousPrefix(prevSpent.toFormattedString()),
                  style: TextStyle(fontSize: 12, color: context.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
