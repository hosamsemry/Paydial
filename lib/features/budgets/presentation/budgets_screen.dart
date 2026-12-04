import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/app/widgets/cycle_selector_bar.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/bill_providers.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/providers/savings_providers.dart';
import 'package:paydial/features/accounts/presentation/accounts_screen.dart';
import 'package:paydial/features/bills/presentation/bills_screen.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/presentation/widgets/budget_auto_tune_sheet.dart';
import 'package:paydial/features/budgets/presentation/widgets/category_budget_sheets.dart';
import 'package:paydial/features/budgets/presentation/widgets/expense_envelopes_list.dart';
import 'package:paydial/features/budgets/presentation/widgets/income_sources_list.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/presets/presentation/presets_management_screen.dart';
import 'package:paydial/features/savings/presentation/goals_screen.dart';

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

          // 2. Unified Quick-Access Strip (Bills, Goals, Accounts, Presets)
          _buildManageToolsStrip(context),
          const Divider(height: 1),

          // 3. Envelopes Type Segmented Switcher (Expenses vs Income)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                ? ExpenseEnvelopesList(
                    activeCycle: activeCycle,
                    allCategoriesAsync: allCategoriesAsync,
                    categoryKeys: _categoryKeys,
                    highlightedCategoryId: _highlightedCategoryId,
                    highlightAnimation: _highlightController,
                    onAddCategory: _showAddCategoryDialog,
                    onEditEnvelope: _showEditCategoryEnvelopeDialog,
                    onBudgetsRendered: (budgets) {
                      if (_pendingScrollCategoryId != null &&
                          !_scrollScheduled) {
                        _scrollScheduled = true;
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => _scrollToPendingCategory(budgets),
                        );
                      }
                    },
                  )
                : IncomeSourcesList(
                    onAddCategory: _showAddCategoryDialog,
                    onEditIncomeCategory: _showEditIncomeCategoryDialog,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildManageToolsStrip(BuildContext context) {
    final dueBillsCount =
        ref.watch(billsDueSoonProvider).asData?.value.length ?? 0;
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      color: context.backgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _ManageToolPill(
              key: const ValueKey('budgets_open_bills'),
              icon: Icons.event_repeat_rounded,
              label: l10n.manageToolBills,
              badgeCount: dueBillsCount,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BillsScreen()),
              ),
            ),
            const SizedBox(width: 8),
            _ManageToolPill(
              key: const ValueKey('manage_open_goals'),
              icon: Icons.savings_outlined,
              iconColor: context.savingsColor,
              label: l10n.manageToolGoals,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const GoalsScreen()),
              ),
            ),
            const SizedBox(width: 8),
            _ManageToolPill(
              key: const ValueKey('manage_open_accounts'),
              icon: Icons.account_balance_outlined,
              label: l10n.manageToolAccounts,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AccountsScreen()),
              ),
            ),
            const SizedBox(width: 8),
            _ManageToolPill(
              key: const ValueKey('manage_open_presets'),
              icon: Icons.bolt_rounded,
              label: l10n.manageToolPresets,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PresetsManagementScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManageToolPill extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final int badgeCount;
  final VoidCallback onTap;

  const _ManageToolPill({
    super.key,
    required this.icon,
    this.iconColor,
    required this.label,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: context.borderColor),
        boxShadow: context.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: iconColor ?? context.primaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: (context.textTheme.labelMedium ?? const TextStyle())
                      .copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                ),
                if (badgeCount > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: context.primaryLightColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.primaryColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
