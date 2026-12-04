import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';

class DashboardCategoryBudgetsSection extends ConsumerWidget {
  final BudgetCycle cycle;
  final CycleSummary summary;
  final bool isAmountsHidden;
  final VoidCallback onNavigateToBudgets;
  final VoidCallback onNavigateToTransactions;

  const DashboardCategoryBudgetsSection({
    super.key,
    required this.cycle,
    required this.summary,
    required this.isAmountsHidden,
    required this.onNavigateToBudgets,
    required this.onNavigateToTransactions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortedBudgets = [...summary.categoryBudgets]
      ..sort((a, b) {
        if (a.isAtOrOverLimit != b.isAtOrOverLimit) {
          return a.isAtOrOverLimit ? -1 : 1;
        }
        if (a.isNearLimit != b.isNearLimit) {
          return a.isNearLimit ? -1 : 1;
        }
        final pctA = a.usagePercentage ?? 0.0;
        final pctB = b.usagePercentage ?? 0.0;
        if (pctA != pctB) {
          return pctB.compareTo(pctA);
        }
        return a.categoryName.compareTo(b.categoryName);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                context.l10n.categoryBudgets,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: onNavigateToBudgets,
              child: Text(context.l10n.viewAll),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: summary.categoryBudgets.isEmpty
                ? Center(child: Text(context.l10n.noCategoriesYet))
                : Column(
                    children: sortedBudgets.take(4).map((b) {
                      final isOver = b.isAtOrOverLimit;
                      final pct = b.usagePercentage;
                      final hasBudget = b.budgetedAmount.inMinorUnits > 0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          key: ValueKey('dashboard_budget_row_${b.categoryId}'),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusSmall,
                          ),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(selectedCycleProvider.notifier)
                                .select(cycle);
                            ref
                                .read(categoryFilterProvider.notifier)
                                .set(b.categoryId);
                            onNavigateToTransactions();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 2,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        context.l10n.localizedCategoryName(
                                          b.categoryName,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      isAmountsHidden
                                          ? '•••• / ••••'
                                          : '${b.spentAmount.toFormattedString(includeCurrency: false)} / ${b.budgetedAmount.toFormattedString(includeCurrency: false)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isOver
                                            ? context.overspentColor
                                            : context.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: hasBudget
                                        ? (pct! / 100.0).clamp(0.0, 1.0)
                                        : (b.spentAmount.inMinorUnits > 0
                                              ? 1.0
                                              : 0.0),
                                    backgroundColor:
                                        context.surfaceVariantColor,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      isOver
                                          ? context.overspentColor
                                          : (b.isNearLimit
                                                ? context.warningColor
                                                : context.accentColor),
                                    ),
                                    minHeight: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ),
      ],
    );
  }
}
