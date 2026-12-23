import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/features/categories/domain/category.dart';

class CycleSummaryScreen extends ConsumerWidget {
  final BudgetCycle cycle;

  const CycleSummaryScreen({super.key, required this.cycle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(primaryCurrencyProvider);
    final isAmountsHidden = ref.watch(dashboardAmountsHiddenProvider);
    final summaryAsync = ref.watch(cycleSummaryProvider(cycle));
    final isDark = context.isDark;
    final currencySymbol = context.l10n.currencySymbol;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.cycleSummaryTitle)),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => AppErrorState(
          onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
        ),
        data: (summary) {
          final isNetPositive = summary.netRemainingTotal.inMinorUnits >= 0;
          final plannedSavings = summary.categoryBudgets
              .where((b) => isSavingsCategoryName(b.categoryName))
              .fold(const Money.zero(), (sum, b) => sum + b.budgetedAmount);

          return ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              32 + MediaQuery.of(context).padding.bottom,
            ),
            children: [
              // 1. Cycle Period Banner
              Card(
                color: isDark ? context.surfaceColor : context.primaryLightColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  side: BorderSide(
                    color: context.accentColor.withValues(
                      alpha: isDark ? 0.32 : 0.42,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.primaryColor.withValues(
                            alpha: isDark ? 0.16 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.calendar_month_rounded,
                          color: context.primaryColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.overlineText(
                                context.l10n.budgetCyclePeriod,
                              ),
                              style: context.overlineStyle(
                                color: context.primaryColor,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cycle.formattedRange,
                              style: (context.textTheme.titleLarge ?? const TextStyle()).copyWith(fontSize: 18, fontWeight: FontWeight.w800, color: context.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Overview Grid Cards
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: context.l10n.totalIncomeLabel,
                        amount: isAmountsHidden
                            ? '••••'
                            : summary.totalIncome.toFormattedString(
                                currencySymbol: currencySymbol,
                              ),
                        color: context.incomeColor,
                        icon: Icons.arrow_downward_rounded,
                        isMasked: isAmountsHidden,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: context.l10n.totalExpensesLabel,
                        amount: isAmountsHidden
                            ? '••••'
                            : summary.totalSpent.toFormattedString(
                                currencySymbol: currencySymbol,
                              ),
                        color: context.expenseColor,
                        icon: Icons.arrow_upward_rounded,
                        isMasked: isAmountsHidden,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: context.l10n.plannedSavingsLabel,
                        amount: isAmountsHidden
                            ? '••••'
                            : plannedSavings.toFormattedString(
                                currencySymbol: currencySymbol,
                              ),
                        color: context.savingsColor,
                        icon: Icons.savings_rounded,
                        isMasked: isAmountsHidden,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: context.l10n.overspentShortLabel,
                        amount: '${summary.overspentCategoriesCount}',
                        color: summary.overspentCategoriesCount > 0
                            ? context.overspentColor
                            : context.incomeColor,
                        icon: Icons.warning_amber_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Dual Remaining Totals: Positive Unused vs Net Remaining
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.budgetBalanceAnalysis,
                        style: context.titleStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Positive Unused Total
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.positiveUnusedTotal,
                                  style: context.bodyStyle(
                                    fontWeight: FontWeight.w600,
                                    color: context.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  context.l10n.positiveUnusedDesc,
                                  style: context.captionStyle(
                                    color: context.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 136),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                isAmountsHidden
                                    ? '••••'
                                    : summary.positiveUnusedTotal
                                          .toFormattedString(
                                            currencySymbol: currencySymbol,
                                          ),
                                maxLines: 1,
                                style: context.amountStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: isAmountsHidden ? 1.8 : 0,
                                  color: context.primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),

                      // Net Remaining Total
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.netRemainingTotalLabel,
                                  style: context.bodyStyle(
                                    fontWeight: FontWeight.w600,
                                    color: context.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  context.l10n.netRemainingDesc,
                                  style: context.captionStyle(
                                    color: context.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 136),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                isAmountsHidden
                                    ? '••••'
                                    : summary.netRemainingTotal
                                          .toFormattedString(
                                            showSign: true,
                                            currencySymbol: currencySymbol,
                                          ),
                                maxLines: 1,
                                style: context.amountStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: isAmountsHidden ? 1.8 : 0,
                                  color: isNetPositive
                                      ? context.incomeColor
                                      : context.overspentColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 4. Per-Category Breakdown Table
              Text(
                context.l10n.perCategoryBreakdown,
                style: context.titleStyle(
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      color: context.surfaceVariantColor.withValues(
                        alpha: isDark ? 0.55 : 0.75,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              context.l10n.colCategory,
                              style: context.captionStyle(
                                fontWeight: FontWeight.w700,
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 2,
                            child: Text(
                              context.l10n.colBudget,
                              textAlign: TextAlign.end,
                              style: context.captionStyle(
                                fontWeight: FontWeight.w700,
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 2,
                            child: Text(
                              context.l10n.colSpent,
                              textAlign: TextAlign.end,
                              style: context.captionStyle(
                                fontWeight: FontWeight.w700,
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 2,
                            child: Text(
                              context.l10n.colRemaining,
                              textAlign: TextAlign.end,
                              style: context.captionStyle(
                                fontWeight: FontWeight.w700,
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Rows
                    for (var i = 0; i < summary.categoryBudgets.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      Builder(
                        builder: (context) {
                          final b = summary.categoryBudgets[i];
                          final isOver = b.isOverspent;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    context.l10n.localizedCategoryName(
                                      b.categoryName,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.bodyStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  flex: 2,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      isAmountsHidden
                                          ? '•••'
                                          : b.budgetedAmount.toFormattedString(
                                              includeCurrency: false,
                                              decimalDigits: 0,
                                            ),
                                      maxLines: 1,
                                      style: context.amountStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: context.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  flex: 2,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      isAmountsHidden
                                          ? '•••'
                                          : b.spentAmount.toFormattedString(
                                              includeCurrency: false,
                                              decimalDigits: 0,
                                            ),
                                      maxLines: 1,
                                      style: context.amountStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  flex: 2,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      isAmountsHidden
                                          ? '•••'
                                          : b.remainingAmount.toFormattedString(
                                              includeCurrency: false,
                                              decimalDigits: 0,
                                              showSign: true,
                                            ),
                                      maxLines: 1,
                                      style: context.amountStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isOver
                                            ? context.overspentColor
                                            : context.incomeColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricCard({
    required BuildContext context,
    required String title,
    required String amount,
    required Color color,
    required IconData icon,
    bool isMasked = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.captionStyle(
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(
                      alpha: context.isDark ? 0.18 : 0.12,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                amount,
                maxLines: 1,
                style: context.amountStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: isMasked ? 1.8 : 0,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
