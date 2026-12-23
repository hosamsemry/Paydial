import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

class ReportBudgetVsActualSection extends StatelessWidget {
  final CycleSummary summary;

  const ReportBudgetVsActualSection({super.key, required this.summary});

  List<CategoryBudget> _sortedCategoryBudgets() {
    final sorted = List<CategoryBudget>.from(summary.categoryBudgets);
    sorted.sort((a, b) {
      // 1. Overspent categories first, largest overage at top
      if (a.isOverspent != b.isOverspent) {
        return a.isOverspent ? -1 : 1;
      }
      if (a.isOverspent && b.isOverspent) {
        final overA = -a.remainingAmount.inMinorUnits;
        final overB = -b.remainingAmount.inMinorUnits;
        final cmp = overB.compareTo(overA);
        if (cmp != 0) return cmp;
      }
      // 2. Highest utilization percentage next
      final pctA =
          a.usagePercentage ?? (a.spentAmount.inMinorUnits > 0 ? 100.0 : -1.0);
      final pctB =
          b.usagePercentage ?? (b.spentAmount.inMinorUnits > 0 ? 100.0 : -1.0);
      final pctCmp = pctB.compareTo(pctA);
      if (pctCmp != 0) return pctCmp;
      // 3. Highest spent amount as tie-breaker
      return b.spentAmount.inMinorUnits.compareTo(a.spentAmount.inMinorUnits);
    });
    return sorted;
  }

  void _openCategoryTransactionsSheet(
    BuildContext context,
    CategoryBudget budget,
  ) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _CategoryTransactionsSheet(
        cycle: summary.cycle,
        budget: budget,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = context.l10n.currencySymbol;
    final totalBudgetMinor = summary.totalBudgeted.inMinorUnits;
    final totalSpentMinor = summary.totalSpent.inMinorUnits;
    final deltaMinor = totalBudgetMinor - totalSpentMinor;
    final isOverTotal = deltaMinor < 0;
    final double totalPct = totalBudgetMinor > 0
        ? (totalSpentMinor / totalBudgetMinor) * 100.0
        : (totalSpentMinor > 0 ? 100.0 : 0.0);
    final isWarningTotal = !isOverTotal && totalPct >= 80.0;
    final barColor = isOverTotal
        ? context.overspentColor
        : (isWarningTotal ? context.warningColor : context.primaryColor);

    final sortedBudgets = _sortedCategoryBudgets();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Overall Budget Utilization Hero Card
        Container(
          decoration: context.editorialCardDecoration(radius: AppTheme.radiusLg),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isOverTotal
                          ? context.overspentLightColor
                          : (isWarningTotal
                                ? context.warningLightColor
                                : context.primaryLightColor),
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    child: Text(
                      '${totalPct.round()}%',
                      style: context.amountStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: barColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          isOverTotal
                              ? context.l10n.overAmount(
                                  Money.fromMinorUnits(
                                    -deltaMinor,
                                  ).toFormattedString(
                                    currencySymbol: currencySymbol,
                                  ),
                                )
                              : context.l10n.underAmount(
                                  Money.fromMinorUnits(
                                    deltaMinor,
                                  ).toFormattedString(
                                    currencySymbol: currencySymbol,
                                  ),
                                ),
                          maxLines: 1,
                          style: context.amountStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isOverTotal
                                ? context.overspentColor
                                : context.incomeColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                child: LinearProgressIndicator(
                  value: (totalPct / 100.0).clamp(0.0, 1.0),
                  backgroundColor: context.surfaceVariantColor,
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _BudgetSummaryTile(
                      label: context.l10n.totalBudgetedLabel,
                      amount: summary.totalBudgeted.toFormattedString(
                        currencySymbol: currencySymbol,
                      ),
                      color: context.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BudgetSummaryTile(
                      label: context.l10n.totalActualSpent,
                      amount: summary.totalSpent.toFormattedString(
                        currencySymbol: currencySymbol,
                      ),
                      color: isOverTotal
                          ? context.overspentColor
                          : context.expenseColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 2. Sorted Category Breakdown Cards (tap to inspect transactions)
        for (var i = 0; i < sortedBudgets.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _BudgetCategoryRowCard(
            budget: sortedBudgets[i],
            currencySymbol: currencySymbol,
            onTap: () =>
                _openCategoryTransactionsSheet(context, sortedBudgets[i]),
          ),
        ],
      ],
    );
  }
}

class _BudgetSummaryTile extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;

  const _BudgetSummaryTile({
    required this.label,
    required this.amount,
    required this.color,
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
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.captionStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              amount,
              maxLines: 1,
              style: context.amountStyle(
                fontSize: 16,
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

class _BudgetCategoryRowCard extends StatelessWidget {
  final CategoryBudget budget;
  final String currencySymbol;
  final VoidCallback onTap;

  const _BudgetCategoryRowCard({
    required this.budget,
    required this.currencySymbol,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOver = budget.isOverspent;
    final pct = budget.usagePercentage;
    final hasBudget = budget.budgetedAmount.inMinorUnits > 0;
    final isWarning = !isOver && pct != null && pct >= 80.0;
    final progressColor = isOver
        ? context.overspentColor
        : (isWarning ? context.warningColor : context.primaryColor);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      key: ValueKey('budget_actual_card_${budget.categoryId}'),
      decoration: context.editorialCardDecoration(radius: AppTheme.radiusMd),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              context.l10n.localizedCategoryName(
                                budget.categoryName,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.bodyStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          if (pct != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              '${pct.round()}%',
                              style: context.amountStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: progressColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isOver
                            ? context.overspentLightColor
                            : context.incomeLightColor,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusPill,
                        ),
                      ),
                      child: Text(
                        isOver
                            ? context.l10n.overAmount(
                                (-budget.remainingAmount).toFormattedString(
                                  currencySymbol: currencySymbol,
                                ),
                              )
                            : context.l10n.underAmount(
                                budget.remainingAmount.toFormattedString(
                                  currencySymbol: currencySymbol,
                                ),
                              ),
                        style: context.amountStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isOver
                              ? context.overspentColor
                              : context.incomeColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isRtl
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      size: 18,
                      color: context.textTertiary,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          context.l10n.budgetPrefix(
                            budget.budgetedAmount.toFormattedString(
                              currencySymbol: currencySymbol,
                            ),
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          context.l10n.actualPrefix(
                            budget.spentAmount.toFormattedString(
                              currencySymbol: currencySymbol,
                            ),
                          ),
                          maxLines: 1,
                          style: context.amountStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  child: LinearProgressIndicator(
                    value: hasBudget
                        ? (pct! / 100.0).clamp(0.0, 1.0)
                        : (budget.spentAmount.inMinorUnits > 0 ? 1.0 : 0.0),
                    backgroundColor: context.surfaceVariantColor,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTransactionsSheet extends ConsumerWidget {
  final BudgetCycle cycle;
  final CategoryBudget budget;

  const _CategoryTransactionsSheet({
    required this.cycle,
    required this.budget,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txsAsync = ref.watch(transactionsForCycleProvider(cycle));
    final currencySymbol = context.l10n.currencySymbol;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.65;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 16;

    return ConstrainedBox(
      key: ValueKey('budget_category_sheet_${budget.categoryId}'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.localizedCategoryName(budget.categoryName),
                        style: context.titleStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${context.l10n.actualPrefix(budget.spentAmount.toFormattedString(currencySymbol: currencySymbol))} · ${context.l10n.budgetPrefix(budget.budgetedAmount.toFormattedString(currencySymbol: currencySymbol))}',
                        style: context.amountStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: context.l10n.close,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: txsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    context.l10n.noTransactionsFound,
                    style: context.bodyStyle(color: context.textSecondary),
                  ),
                ),
              ),
              data: (allTxs) {
                final filtered =
                    allTxs
                        .where((t) => t.categoryId == budget.categoryId)
                        .toList()
                      ..sort((a, b) => b.date.compareTo(a.date));

                if (filtered.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20, 24, 20, bottomPadding + 8),
                    child: Center(
                      child: Text(
                        context.l10n.noTransactionsFound,
                        style: context.bodyStyle(color: context.textSecondary),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(12, 8, 12, bottomPadding),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final tx = filtered[index];
                    final hasNote =
                        tx.note != null && tx.note!.trim().isNotEmpty;
                    final catLabel = context.l10n.localizedCategoryName(
                      budget.categoryName,
                    );
                    return ListTile(
                      dense: true,
                      onTap: () {
                        Navigator.pop(context);
                        AddEditTransactionDialog.show(
                          context,
                          transaction: tx,
                        );
                      },
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: context.expenseLightColor,
                        child: Icon(
                          Icons.north_east_rounded,
                          size: 15,
                          color: context.expenseColor,
                        ),
                      ),
                      title: Text(
                        hasNote ? tx.note!.trim() : catLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.bodyStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        DateFormat('d MMM yyyy').format(tx.date),
                        style: context.captionStyle(
                          color: context.textSecondary,
                        ),
                      ),
                      trailing: Text(
                        '-${tx.amount.toFormattedString(currencySymbol: currencySymbol)}',
                        style: context.amountStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
