import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/app/widgets/app_error_state.dart';
import 'package:money_tracker/app/widgets/app_skeleton.dart';
import 'package:money_tracker/app/widgets/cycle_selector_bar.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/core/providers/savings_providers.dart';
import 'package:money_tracker/features/bills/presentation/bills_screen.dart';
import 'package:money_tracker/features/budgets/domain/category_budget.dart';
import 'package:money_tracker/features/budgets/presentation/widgets/budget_auto_tune_sheet.dart';
import 'package:money_tracker/features/budgets/presentation/widgets/category_budget_sheets.dart';
import 'package:money_tracker/features/categories/domain/category.dart';

/// Unified Category & Budget Envelope Management Screen.
/// Combines category definition with budget cycle allocation and default monthly targets.
class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen>
    with SingleTickerProviderStateMixin {
  CategoryType _selectedType = CategoryType.expense;
  final Map<String, GlobalKey> _categoryKeys = {};
  late final AnimationController _highlightController;
  String? _highlightedCategoryId;
  String? _pendingScrollCategoryId;
  bool _scrollScheduled = false;

  @override
  void initState() {
    super.initState();
    _highlightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _highlightedCategoryId = null);
        }
      });
  }

  @override
  void dispose() {
    _highlightController.dispose();
    super.dispose();
  }

  void _triggerHighlight(String categoryId) {
    if (!mounted) return;
    if (context.reduceMotion) {
      return;
    }
    setState(() => _highlightedCategoryId = categoryId);
    _highlightController.forward(from: 0);
  }

  ScrollPosition? _findListScrollPosition(List<CategoryBudget> budgets) {
    for (final b in budgets) {
      final ctx = _categoryKeys[b.categoryId]?.currentContext;
      if (ctx != null) {
        final pos = Scrollable.maybeOf(ctx)?.position;
        if (pos != null) return pos;
      }
    }
    final primary = PrimaryScrollController.maybeOf(context);
    if (primary != null && primary.positions.length == 1) {
      return primary.position;
    }
    return null;
  }

  void _scrollToPendingCategory(
    List<CategoryBudget> budgets, {
    int attempt = 0,
  }) {
    if (!mounted) return;
    final targetId = _pendingScrollCategoryId;
    if (targetId == null) {
      _scrollScheduled = false;
      return;
    }

    if (ref.read(focusedBudgetCategoryIdProvider) == targetId) {
      ref.read(focusedBudgetCategoryIdProvider.notifier).clear();
    }

    final targetIndex = budgets.indexWhere((b) => b.categoryId == targetId);
    if (targetIndex == -1) {
      _pendingScrollCategoryId = null;
      _scrollScheduled = false;
      return;
    }

    final targetCtx = _categoryKeys[targetId]?.currentContext;
    if (targetCtx != null) {
      _pendingScrollCategoryId = null;
      _scrollScheduled = false;
      _triggerHighlight(targetId);
      Scrollable.ensureVisible(
        targetCtx,
        alignment: 0.25,
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    if (attempt >= 10) {
      _pendingScrollCategoryId = null;
      _scrollScheduled = false;
      return;
    }

    final pos = _findListScrollPosition(budgets);
    if (pos != null && pos.hasContentDimensions) {
      double nextOffset;
      if (attempt == 0) {
        nextOffset = (targetIndex * 130.0).clamp(0.0, pos.maxScrollExtent);
      } else {
        int? minVisible;
        int? maxVisible;
        for (var i = 0; i < budgets.length; i++) {
          if (_categoryKeys[budgets[i].categoryId]?.currentContext != null) {
            minVisible ??= i;
            maxVisible = i;
          }
        }
        final step = pos.viewportDimension * 0.75;
        if (maxVisible != null && targetIndex > maxVisible) {
          nextOffset = (pos.pixels + step).clamp(0.0, pos.maxScrollExtent);
        } else if (minVisible != null && targetIndex < minVisible) {
          nextOffset = (pos.pixels - step).clamp(0.0, pos.maxScrollExtent);
        } else {
          nextOffset = pos.pixels;
        }
      }
      if ((nextOffset - pos.pixels).abs() > 0.5) {
        pos.jumpTo(nextOffset);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToPendingCategory(budgets, attempt: attempt + 1),
    );
  }

  void _showAddCategoryDialog() {
    showAddCategorySheet(context, initialType: _selectedType);
  }

  void _showEditCategoryEnvelopeDialog({
    required BudgetCycle cycle,
    required CategoryBudget budget,
    required Category category,
  }) {
    showEditCategoryEnvelopeSheet(
      context,
      cycle: cycle,
      budget: budget,
      category: category,
      onRequestDelete: () => _confirmDeleteCategory(category),
    );
  }

  void _showEditIncomeCategoryDialog(Category category) {
    showEditIncomeCategorySheet(
      context,
      category: category,
      onRequestDelete: () => _confirmDeleteCategory(category),
    );
  }

  void _confirmDeleteCategory(Category category) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteCategoryName(category.name)),
        content: Text(context.l10n.deleteCategoryConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.overspentColor,
              foregroundColor: context.onOverspentColor,
            ),
            onPressed: () async {
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(context);
              final ctxNav = Navigator.of(ctx);
              final failedToDeleteFn = context.l10n.failedToDelete;
              final overspentColor = context.overspentColor;

              try {
                await ref.read(categoryRepositoryProvider).deleteCategory(category.id);
                if (category.type == CategoryType.expense &&
                    category.name.trim().toLowerCase() != 'savings' &&
                    category.name.trim() != 'مدخرات') {
                  final cycle = await ref
                      .read(budgetCycleRepositoryProvider)
                      .getCycleForDateOrNull(DateTime.now());
                  if (cycle != null) {
                    await ref
                        .read(savingsSyncServiceProvider)
                        .syncSavingsBudgetForCycle(cycleId: cycle.id);
                  }
                }
                ref.read(refreshTriggerProvider.notifier).trigger();
                ctxNav.pop(); // Close confirmation
                nav.pop(); // Close edit dialog
              } catch (e) {
                ctxNav.pop();
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(failedToDeleteFn(e.toString())),
                    backgroundColor: overspentColor,
                  ),
                );
              }
            },
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentCycleAsync = ref.watch(currentCycleProvider);
    final selectedCycle = ref.watch(selectedCycleProvider);
    final allCyclesAsync = ref.watch(allCyclesProvider);
    final allCategoriesAsync = ref.watch(allCategoriesProvider);
    final focusedCategoryId = ref.watch(focusedBudgetCategoryIdProvider);

    if (focusedCategoryId != null &&
        _pendingScrollCategoryId != focusedCategoryId) {
      _pendingScrollCategoryId = focusedCategoryId;
      _scrollScheduled = false;
      if (_selectedType != CategoryType.expense) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selectedType != CategoryType.expense) {
            setState(() => _selectedType = CategoryType.expense);
          }
        });
      }
    }

    final activeCycle = selectedCycle ?? currentCycleAsync.value;
    final isCurrentCycle = activeCycle != null &&
        (currentCycleAsync.value == null ||
            activeCycle.id == currentCycleAsync.value!.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navBudgets),
        actions: [
          if (isCurrentCycle)
            IconButton(
              key: const ValueKey('budgets_auto_tune_btn'),
              icon: const Icon(Icons.auto_fix_high_rounded),
              tooltip: context.l10n.autoTuneBudgetsTitle,
              onPressed: () => showBudgetAutoTuneSheet(
                context,
                cycle: activeCycle,
              ),
            ),
          IconButton(
            key: const ValueKey('budgets_open_bills'),
            icon: const Icon(Icons.receipt_long_rounded),
            tooltip: context.l10n.billsTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BillsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: context.l10n.addCategory,
            onPressed: _showAddCategoryDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Cycle Switcher
          allCyclesAsync.when(
            skipLoadingOnReload: true,
            loading: () => const SizedBox.shrink(),
            error: (e, s) => const SizedBox.shrink(),
            data: (cycles) {
              if (cycles.isEmpty) return const SizedBox.shrink();
              final current = (activeCycle != null &&
                      cycles.any((c) => c.id == activeCycle.id))
                  ? activeCycle
                  : cycles.first;

              return CycleSelectorBar(
                cycles: cycles,
                selectedCycle: current,
                currentCycleId: currentCycleAsync.asData?.value.id,
                onCycleSelected: (c) =>
                    ref.read(selectedCycleProvider.notifier).select(c),
              );
            },
          ),
          const Divider(height: 1),

          // 2. Envelopes Type Segmented Switcher (Expenses vs Income)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<CategoryType>(
                segments: [
                  ButtonSegment(
                    value: CategoryType.expense,
                    label: Text(context.l10n.expenseEnvelopes),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                  ),
                  ButtonSegment(
                    value: CategoryType.income,
                    label: Text(context.l10n.incomeSources),
                    icon: const Icon(Icons.account_balance_wallet_outlined, size: 16),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (set) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedType = set.first);
                },
              ),
            ),
          ),

          // 3. Envelope List
          Expanded(
            child: activeCycle == null
                ? const AppSkeletonList(itemCount: 5, itemHeight: 76)
                : _selectedType == CategoryType.expense
                    ? _buildExpenseEnvelopesList(activeCycle, allCategoriesAsync)
                    : _buildIncomeSourcesList(activeCycle, allCategoriesAsync),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseEnvelopesList(
    BudgetCycle activeCycle,
    AsyncValue<List<Category>> allCategoriesAsync,
  ) {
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.createCategoriesToTrackDesc,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.l10n.addCategory),
                    onPressed: _showAddCategoryDialog,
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

        if (_pendingScrollCategoryId != null && !_scrollScheduled) {
          _scrollScheduled = true;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _scrollToPendingCategory(summary.categoryBudgets),
          );
        }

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
              if (currentId != null && activeCycle.id != currentId) {
                return const SizedBox.shrink();
              }
              return BudgetAutoTuneBanner(cycle: activeCycle);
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
                  onPressed: _showAddCategoryDialog,
                ),
              );
            }

            final b = summary.categoryBudgets[index - 1];
            final category = categoriesMap[b.categoryId] ??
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

            Color statusColor;
            if (b.isAtOrOverLimit) {
              statusColor = context.overspentColor;
            } else if (b.isNearLimit) {
              statusColor = context.warningColor;
            } else {
              statusColor = context.primaryColor;
            }

            final isCustomForCycle = hasBudget &&
                category.defaultBudget.inMinorUnits > 0 &&
                b.budgetedAmount != category.defaultBudget;

            final cardKey = _categoryKeys.putIfAbsent(
              b.categoryId,
              GlobalKey.new,
            );
            final isHighlighted = _highlightedCategoryId == b.categoryId;

            Widget buildCard(ShapeBorder? shape) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: shape,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _showEditCategoryEnvelopeDialog(
                  cycle: activeCycle,
                  budget: b,
                  category: category,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Title, status chip, and edit button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  context.l10n.localizedCategoryName(b.categoryName),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: context.textPrimary,
                                  ),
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
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: context.primaryColor,
                                      ),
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
                            onPressed: () => _showEditCategoryEnvelopeDialog(
                              cycle: activeCycle,
                              budget: b,
                              category: category,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Spent vs Budgeted Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.spentPrefix(
                              b.spentAmount.toFormattedString(includeCurrency: false),
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            hasBudget
                                ? b.budgetedAmount.toFormattedString(includeCurrency: false)
                                : context.l10n.noBudgetSetShort,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: hasBudget
                                  ? context.textSecondary
                                  : context.overspentColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Linear Progress Indicator
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: hasBudget
                              ? (pct! / 100.0).clamp(0.0, 1.0)
                              : (b.spentAmount.inMinorUnits > 0 ? 1.0 : 0.0),
                          backgroundColor: context.surfaceVariantColor,
                          valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Bottom Info: Remaining & Default allocation
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.defaultAllocationText(
                              category.defaultBudget.toFormattedString(includeCurrency: false),
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textSecondary,
                            ),
                          ),
                          Text(
                            isOverspent
                                ? context.l10n.overAmount(
                                    (-b.remainingAmount).toFormattedString(includeCurrency: false),
                                  )
                                : (hasBudget
                                    ? b.remainingAmount.toFormattedString(
                                        includeCurrency: false,
                                        showSign: true,
                                      )
                                    : (b.spentAmount.inMinorUnits > 0
                                        ? context.l10n.noBudgetSet
                                        : '')),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: statusColor,
                            ),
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
                animation: _highlightController,
                builder: (context, _) {
                  final t = _highlightController.value;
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

  Widget _buildIncomeSourcesList(
    BudgetCycle activeCycle,
    AsyncValue<List<Category>> allCategoriesAsync,
  ) {
    final incomeCategoriesAsync = ref.watch(incomeCategoriesProvider);

    return incomeCategoriesAsync.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => AppErrorState(
        onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
      ),
      data: (incomeCategories) {
        if (incomeCategories.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 48,
                    color: context.textSecondary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.incomeSources,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.l10n.addIncomeCategory),
                    onPressed: _showAddCategoryDialog,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          key: const PageStorageKey('income_sources_list'),
          padding: EdgeInsets.fromLTRB(
            16,
            6,
            16,
            24 + MediaQuery.of(context).padding.bottom,
          ),
          itemCount: incomeCategories.length + 1,
          itemBuilder: (context, index) {
            if (index == incomeCategories.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.addIncomeCategory),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _showAddCategoryDialog,
                ),
              );
            }

            final cat = incomeCategories[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _showEditIncomeCategoryDialog(cat),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.incomeColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_downward_rounded,
                          color: context.incomeColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.localizedCategoryName(cat.name),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.expectedIncomeText(
                                cat.defaultBudget.toFormattedString(includeCurrency: false),
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: context.l10n.edit,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _showEditIncomeCategoryDialog(cat),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
