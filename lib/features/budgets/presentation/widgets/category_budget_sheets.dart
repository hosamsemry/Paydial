import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/core/providers/savings_providers.dart';
import 'package:money_tracker/features/budgets/domain/category_budget.dart';
import 'package:money_tracker/features/categories/data/category_repository.dart';
import 'package:money_tracker/features/categories/domain/category.dart';

/// Opens a modal bottom sheet to create a new expense or income category.
/// Returns the created [Category] if saved, or `null` if cancelled.
Future<Category?> showAddCategorySheet(
  BuildContext context, {
  CategoryType initialType = CategoryType.expense,
  bool lockType = false,
}) {
  return showModalBottomSheet<Category>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _AddCategorySheet(
      initialType: initialType,
      lockType: lockType,
    ),
  );
}

/// Opens a modal bottom sheet to edit an expense category's cycle budget, name,
/// and optionally its default allocation for upcoming cycles.
Future<void> showEditCategoryEnvelopeSheet(
  BuildContext context, {
  required BudgetCycle cycle,
  required CategoryBudget budget,
  required Category category,
  required VoidCallback onRequestDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _EditCategoryEnvelopeSheet(
      cycle: cycle,
      budget: budget,
      category: category,
      onRequestDelete: onRequestDelete,
    ),
  );
}

/// Opens a modal bottom sheet to edit an income category's name and expected amount.
Future<void> showEditIncomeCategorySheet(
  BuildContext context, {
  required Category category,
  required VoidCallback onRequestDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _EditIncomeCategorySheet(
      category: category,
      onRequestDelete: onRequestDelete,
    ),
  );
}

class _AddCategorySheet extends ConsumerStatefulWidget {
  final CategoryType initialType;
  final bool lockType;

  const _AddCategorySheet({
    required this.initialType,
    required this.lockType,
  });

  @override
  ConsumerState<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends ConsumerState<_AddCategorySheet> {
  final _nameController = TextEditingController();
  final _budgetController = TextEditingController();
  late CategoryType _type;
  String? _nameError;
  String? _budgetError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _nameError = null;
      _budgetError = null;
    });

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = context.l10n.nameRequired);
      return;
    }

    Money budget = const Money.zero();
    final budgetText = _budgetController.text.trim();
    if (budgetText.isNotEmpty) {
      final p = Money.tryParse(budgetText);
      if (p == null) {
        setState(() => _budgetError = context.l10n.enterValidAmount);
        return;
      }
      if (p.isNegative) {
        setState(() => _budgetError = context.l10n.amountCannotBeNegative);
        return;
      }
      budget = p;
    }

    setState(() => _saving = true);
    try {
      final catRepo = ref.read(categoryRepositoryProvider);
      final created = await catRepo.createCategory(
        name: name,
        type: _type,
        defaultBudget: budget,
      );
      if (_type == CategoryType.expense &&
          name.toLowerCase() != 'savings' &&
          name != 'مدخرات') {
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
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, created);
    } on DuplicateCategoryNameException catch (e) {
      if (mounted) setState(() => _nameError = e.message);
    } catch (e) {
      if (mounted) {
        setState(() => _nameError = context.l10n.failedToCreate(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset =
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      key: const ValueKey('add_category_sheet'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _type == CategoryType.expense
                      ? (widget.lockType
                            ? context.l10n.newExpenseCategory
                            : context.l10n.addExpenseCategory)
                      : (widget.lockType
                            ? context.l10n.newIncomeCategory
                            : context.l10n.addIncomeCategory),
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.close,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          if (!widget.lockType) ...[
            const SizedBox(height: 12),
            SegmentedButton<CategoryType>(
              segments: [
                ButtonSegment(
                  value: CategoryType.expense,
                  label: Text(context.l10n.expense),
                  icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                ),
                ButtonSegment(
                  value: CategoryType.income,
                  label: Text(context.l10n.income),
                  icon: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 16,
                  ),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (set) {
                HapticFeedback.selectionClick();
                setState(() => _type = set.first);
              },
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            autofocus: true,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: InputDecoration(
              labelText: context.l10n.categoryNameLabel,
              hintText: _type == CategoryType.expense
                  ? context.l10n.groceriesGymHint
                  : context.l10n.salaryFreelanceHint,
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _budgetController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: _type == CategoryType.expense
                  ? context.l10n.defaultAllocationLabel
                  : context.l10n.expectedIncomeLabel,
              hintText: '0.00',
              suffixText: context.l10n.currencySymbol,
              errorText: _budgetError,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.onPrimaryColor,
                    ),
                  )
                : Text(
                    widget.lockType ? context.l10n.create : context.l10n.save,
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditCategoryEnvelopeSheet extends ConsumerStatefulWidget {
  final BudgetCycle cycle;
  final CategoryBudget budget;
  final Category category;
  final VoidCallback onRequestDelete;

  const _EditCategoryEnvelopeSheet({
    required this.cycle,
    required this.budget,
    required this.category,
    required this.onRequestDelete,
  });

  @override
  ConsumerState<_EditCategoryEnvelopeSheet> createState() =>
      _EditCategoryEnvelopeSheetState();
}

class _EditCategoryEnvelopeSheetState
    extends ConsumerState<_EditCategoryEnvelopeSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _cycleBudgetController;
  bool _updateDefaultAllocation = false;
  String? _budgetError;
  String? _nameError;
  bool _saving = false;

  bool get _isSavings {
    final trimmed = widget.category.name.trim();
    return trimmed.toLowerCase() == 'savings' || trimmed == 'مدخرات';
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category.name);
    _cycleBudgetController = TextEditingController(
      text: widget.budget.budgetedAmount.inMinorUnits == 0
          ? ''
          : widget.budget.budgetedAmount.toFormattedString(
              includeCurrency: false,
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cycleBudgetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _budgetError = null;
      _nameError = null;
    });

    final text = _cycleBudgetController.text.trim();
    final Money parsed;
    if (text.isEmpty) {
      parsed = const Money.zero();
    } else {
      final p = Money.tryParse(text);
      if (p == null) {
        setState(() => _budgetError = context.l10n.enterValidAmount);
        return;
      }
      if (p.isNegative) {
        setState(() => _budgetError = context.l10n.amountCannotBeNegative);
        return;
      }
      parsed = p;
    }

    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      setState(() => _nameError = context.l10n.nameRequired);
      return;
    }

    setState(() => _saving = true);
    try {
      final cycleRepo = ref.read(budgetCycleRepositoryProvider);
      final catRepo = ref.read(categoryRepositoryProvider);

      if (newName != widget.category.name && !_isSavings) {
        await catRepo.updateCategory(id: widget.category.id, name: newName);
      }

      await cycleRepo.updateCategoryBudget(
        cycleId: widget.cycle.id,
        categoryId: widget.budget.categoryId,
        budgetAmount: parsed,
        updateDefaultAllocation: _updateDefaultAllocation,
      );

      if (!_isSavings) {
        await ref
            .read(savingsSyncServiceProvider)
            .syncSavingsBudgetForCycle(cycleId: widget.cycle.id);
      }

      await ref.read(budgetAlertServiceProvider).reevaluate(widget.cycle);
      ref.read(refreshTriggerProvider.notifier).trigger();
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } on DuplicateCategoryNameException catch (e) {
      if (mounted) setState(() => _nameError = e.message);
    } catch (e) {
      if (mounted) {
        setState(() => _nameError = context.l10n.failedToSave(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset =
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      key: const ValueKey('edit_category_envelope_sheet'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.editBudgetForCategory(
                        context.l10n.localizedCategoryName(
                          widget.category.name,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${context.l10n.cycleLabel} ${widget.cycle.formattedRange}',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!_isSavings)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: context.overspentColor,
                  ),
                  tooltip: context.l10n.delete,
                  onPressed: widget.onRequestDelete,
                ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.close,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_isSavings)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.incomeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: context.incomeColor.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                context.l10n.savingsAutoAbsorbHint,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: context.incomeColor,
                  height: 1.35,
                ),
              ),
            ),

          TextField(
            controller: _cycleBudgetController,
            autofocus: true,
            textInputAction: _isSavings
                ? TextInputAction.done
                : TextInputAction.next,
            onSubmitted: _isSavings ? (_) => _save() : null,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
            decoration: InputDecoration(
              labelText: context.l10n.budgetAmountForCycle,
              hintText: '0.00',
              suffixText: context.l10n.currencySymbol,
              errorText: _budgetError,
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _nameController,
            enabled: !_isSavings,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
            ),
            decoration: InputDecoration(
              labelText: context.l10n.categoryNameLabel,
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Icon(Icons.info_outline, size: 14, color: context.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.l10n.defaultAllocationText(
                    widget.category.defaultBudget.toFormattedString(
                      includeCurrency: false,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _updateDefaultAllocation,
            title: Text(
              context.l10n.updateDefaultAllocationForFuture,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: context.textPrimary,
              ),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: context.primaryColor,
            onChanged: (val) {
              HapticFeedback.selectionClick();
              setState(() => _updateDefaultAllocation = val ?? false);
            },
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.isDark
                  ? context.warningLightColor.withValues(alpha: 0.65)
                  : context.warningLightColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: context.warningColor.withValues(alpha: 0.45),
              ),
            ),
            child: Text(
              _updateDefaultAllocation
                  ? context.l10n.cycleAppliesUpcomingNote
                  : context.l10n.cycleAppliesCurrentOnlyNote(
                      widget.cycle.shortLabel,
                    ),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: context.warningColor,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.onPrimaryColor,
                    ),
                  )
                : Text(context.l10n.save),
          ),
        ],
      ),
    );
  }
}

class _EditIncomeCategorySheet extends ConsumerStatefulWidget {
  final Category category;
  final VoidCallback onRequestDelete;

  const _EditIncomeCategorySheet({
    required this.category,
    required this.onRequestDelete,
  });

  @override
  ConsumerState<_EditIncomeCategorySheet> createState() =>
      _EditIncomeCategorySheetState();
}

class _EditIncomeCategorySheetState
    extends ConsumerState<_EditIncomeCategorySheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _expectedIncomeController;
  String? _nameError;
  String? _budgetError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category.name);
    _expectedIncomeController = TextEditingController(
      text: widget.category.defaultBudget.inMinorUnits == 0
          ? ''
          : widget.category.defaultBudget.toFormattedString(
              includeCurrency: false,
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _expectedIncomeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _nameError = null;
      _budgetError = null;
    });

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = context.l10n.nameRequired);
      return;
    }

    Money budget = const Money.zero();
    final text = _expectedIncomeController.text.trim();
    if (text.isNotEmpty) {
      final p = Money.tryParse(text);
      if (p == null) {
        setState(() => _budgetError = context.l10n.enterValidAmount);
        return;
      }
      if (p.isNegative) {
        setState(() => _budgetError = context.l10n.amountCannotBeNegative);
        return;
      }
      budget = p;
    }

    setState(() => _saving = true);
    try {
      await ref.read(categoryRepositoryProvider).updateCategory(
            id: widget.category.id,
            name: name,
            defaultBudget: budget,
          );
      ref.read(refreshTriggerProvider.notifier).trigger();
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } on DuplicateCategoryNameException catch (e) {
      if (mounted) setState(() => _nameError = e.message);
    } catch (e) {
      if (mounted) {
        setState(() => _nameError = context.l10n.failedToSave(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset =
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      key: const ValueKey('edit_income_category_sheet'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.editCategoryName(
                    context.l10n.localizedCategoryName(widget.category.name),
                  ),
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: context.overspentColor,
                ),
                tooltip: context.l10n.delete,
                onPressed: widget.onRequestDelete,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.close,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: InputDecoration(
              labelText: context.l10n.categoryNameLabel,
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _expectedIncomeController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.l10n.expectedIncomeLabel,
              hintText: '0.00',
              suffixText: context.l10n.currencySymbol,
              errorText: _budgetError,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.onPrimaryColor,
                    ),
                  )
                : Text(context.l10n.save),
          ),
        ],
      ),
    );
  }
}
