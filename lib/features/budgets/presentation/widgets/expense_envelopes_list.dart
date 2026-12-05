import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/app_routes.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/guide_provider.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/presentation/widgets/budget_auto_tune_sheet.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/onboarding/presentation/widgets/contextual_tip_card.dart';

class ExpenseEnvelopesList extends ConsumerWidget {
  final BudgetCycle activeCycle;
  final AsyncValue<List<Category>> allCategoriesAsync;
  final Map<String, GlobalKey> categoryKeys;
  final String? highlightedCategoryId;
  final Animation<double> highlightAnimation;
  final VoidCallback onAddCategory;
  final void Function({
    required BudgetCycle cycle,
    required CategoryBudget budget,
    required Category category,
  })
  onEditEnvelope;
  final void Function(List<CategoryBudget> budgets) onBudgetsRendered;

  const ExpenseEnvelopesList({
    super.key,
    required this.activeCycle,
    required this.allCategoriesAsync,
    required this.categoryKeys,
    required this.highlightedCategoryId,
    required this.highlightAnimation,
    required this.onAddCategory,
    required this.onEditEnvelope,
    required this.onBudgetsRendered,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(cycleSummaryProvider(activeCycle));

    return summaryAsync.when(
      skipLoadingOnReload: true,
      loading: () => const AppSkeletonList(itemCount: 5, itemHeight: 76),
      error: (err, stack) => AppErrorState(
        onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
      ),
      data: (summary) {
        if (summary.categoryBudgets.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 48,
                    color: context.textSecondary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.noExpenseCategoriesFound,
                    style: context.titleStyle(fontWeight: FontWeight.bold, color: context.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.createCategoriesToTrackDesc,
                    textAlign: TextAlign.center,
                    style: context.bodyStyle(fontSize: 13, color: context.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.l10n.addCategory),
                    onPressed: onAddCategory,
                  ),
                ],
              ),
            ),
          );
        }

        final categoriesMap = <String, Category>{};
        if (allCategoriesAsync.hasValue && allCategoriesAsync.value != null) {
          for (final c in allCategoriesAsync.value!) {
            categoriesMap[c.id] = c;
          }
        }

        onBudgetsRendered(summary.categoryBudgets);

        return ListView.builder(
          key: PageStorageKey('cycle_budgets_list_${activeCycle.id}'),
          padding: EdgeInsets.fromLTRB(
            16,
            6,
            16,
            24 + MediaQuery.of(context).padding.bottom,
          ),
          itemCount: summary.categoryBudgets.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              final currentId = ref.watch(currentCycleProvider).value?.id;
              final showAutoTune =
                  currentId == null || activeCycle.id == currentId;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ContextualTipCard(
                    tipId: GuideTipId.manage,
                    icon: Icons.account_balance_wallet_outlined,
                    title: context.l10n.guideTipManageTitle,
                    body: context.l10n.guideTipManageBody,
                    actionLabel: context.l10n.guideTipManageAction,
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.accounts),
                  ),
                  if (showAutoTune) BudgetAutoTuneBanner(cycle: activeCycle),
                ],
              );
            }
            if (index == summary.categoryBudgets.length + 1) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.addAnotherCategory),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onAddCategory,
                ),
              );
            }

            final b = summary.categoryBudgets[index - 1];
            final category =
                categoriesMap[b.categoryId] ??
                Category(
                  id: b.categoryId,
                  name: b.categoryName,
                  type: CategoryType.expense,
                  defaultBudget: b.budgetedAmount,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );

            final isOverspent = b.isOverspent;
            final pct = b.usagePercentage;
            final hasBudget = b.budgetedAmount.inMinorUnits > 0;

            final Color statusColor;
            if (b.isAtOrOverLimit) {
              statusColor = context.overspentColor;
            } else if (b.isNearLimit) {
              statusColor = context.warningColor;
            } else {
              statusColor = context.primaryColor;
            }

            final isCustomForCycle =
                hasBudget &&
                category.defaultBudget.inMinorUnits > 0 &&
                b.budgetedAmount != category.defaultBudget;

            final cardKey = categoryKeys.putIfAbsent(
              b.categoryId,
              GlobalKey.new,
            );
            final isHighlighted = highlightedCategoryId == b.categoryId;

            Widget buildCard(ShapeBorder? shape) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: shape,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onEditEnvelope(
                  cycle: activeCycle,
                  budget: b,
                  category: category,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  context.l10n.localizedCategoryName(
                                    b.categoryName,
                                  ),
                                  style: context.titleStyle(fontWeight: FontWeight.bold, color: context.textPrimary),
                                ),
                                if (isCustomForCycle) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.primaryLightColor,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Cycle',
                                      style: context.captionStyle(fontWeight: FontWeight.bold, color: context.primaryColor),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            tooltip: context.l10n.editBudget,
                            visualDensity: VisualDensity.compact,
                            onPressed: () => onEditEnvelope(
                              cycle: activeCycle,
                              budget: b,
                              category: category,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.spentPrefix(
                              b.spentAmount.toFormattedString(
                                includeCurrency: false,
                              ),
                            ),
                            style: context.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textPrimary),
                          ),
                          Text(
                            hasBudget
                                ? b.budgetedAmount.toFormattedString(
                                    includeCurrency: false,
                                  )
                                : context.l10n.noBudgetSetShort,
                            style: context.bodyStyle(fontSize: 13, fontWeight: FontWeight.bold, color: hasBudget
                                  ? context.textSecondary
                                  : context.overspentColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: hasBudget
                              ? (pct! / 100.0).clamp(0.0, 1.0)
                              : (b.spentAmount.inMinorUnits > 0 ? 1.0 : 0.0),
                          backgroundColor: context.surfaceVariantColor,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            statusColor,
                          ),
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.defaultAllocationText(
                              category.defaultBudget.toFormattedString(
                                includeCurrency: false,
                              ),
                            ),
                            style: context.captionStyle(color: context.textSecondary),
                          ),
                          Text(
                            isOverspent
                                ? context.l10n.overAmount(
                                    (-b.remainingAmount).toFormattedString(
                                      includeCurrency: false,
                                    ),
                                  )
                                : (hasBudget
                                      ? b.remainingAmount.toFormattedString(
                                          includeCurrency: false,
                                          showSign: true,
                                        )
                                      : (b.spentAmount.inMinorUnits > 0
                                            ? context.l10n.noBudgetSet
                                            : '')),
                            style: context.captionStyle(fontWeight: FontWeight.bold, color: statusColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );

            if (!isHighlighted) {
              return KeyedSubtree(key: cardKey, child: buildCard(null));
            }

            return KeyedSubtree(
              key: cardKey,
              child: AnimatedBuilder(
                animation: highlightAnimation,
                builder: (context, _) {
                  final t = highlightAnimation.value;
                  final strength = t < 0.65
                      ? 1.0
                      : (1.0 - (t - 0.65) / 0.35).clamp(0.0, 1.0);
                  final borderColor = Color.lerp(
                    context.borderColor,
                    context.primaryColor,
                    strength,
                  )!;
                  return buildCard(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusLarge - 4,
                      ),
                      side: BorderSide(
                        color: borderColor,
                        width: 1.0 + strength,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
