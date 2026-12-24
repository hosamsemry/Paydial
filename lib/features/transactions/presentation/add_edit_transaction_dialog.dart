import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/math_expression_evaluator.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/account_providers.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/presentation/widgets/category_budget_sheets.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/presets/domain/transaction_preset.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

class AddEditTransactionDialog extends ConsumerStatefulWidget {
  final TransactionModel? initialTransaction;
  final TransactionPreset? initialPreset;
  final QuickAddDraft? initialDraft;
  final TransactionType defaultType;

  const AddEditTransactionDialog({
    super.key,
    this.initialTransaction,
    this.initialPreset,
    this.initialDraft,
    this.defaultType = TransactionType.expense,
  });

  static Future<void> show(
    BuildContext context, {
    TransactionModel? transaction,
    TransactionPreset? preset,
    QuickAddDraft? draft,
    TransactionType defaultType = TransactionType.expense,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => AddEditTransactionDialog(
        initialTransaction: transaction,
        initialPreset: preset,
        initialDraft: draft,
        defaultType: defaultType,
      ),
    );
  }

  @override
  ConsumerState<AddEditTransactionDialog> createState() =>
      _AddEditTransactionDialogState();
}

class _AddEditTransactionDialogState
    extends ConsumerState<AddEditTransactionDialog> {
  late TransactionType _type;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  String? _selectedCategoryId;
  String? _selectedAccountId;
  late DateTime _selectedDate;
  String? _amountError;
  String? _categoryError;
  bool _isSaving = false;

  // Keeps the category chips above the keyboard while the amount is typed.
  final _scrollController = ScrollController();
  final _amountFocus = FocusNode();
  final _amountKey = GlobalKey();
  final _categoriesKey = GlobalKey();
  double _lastKeyboardInset = 0;

  Money? _liveExpressionPreview;
  String? _autoFilledFromCategory;
  bool _isAutoFillingAmount = false;

  static final RegExp _operatorPattern = RegExp(r'[+\-*/×÷]');

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    final preset = widget.initialPreset;
    final draft = widget.initialDraft;
    _type = tx?.type ?? preset?.type ?? draft?.type ?? widget.defaultType;
    _amountController = TextEditingController(
      text: tx != null
          ? tx.amount.toFormattedString(includeCurrency: false)
          : preset != null
          ? preset.amount.toFormattedString(includeCurrency: false)
          : draft?.amount != null
          ? draft!.amount!.toFormattedString(includeCurrency: false)
          : '',
    );
    _amountController.addListener(_onAmountChanged);
    _noteController = TextEditingController(
      text: tx?.note ?? preset?.note ?? draft?.note ?? '',
    );
    _selectedAccountId = tx?.accountId ?? draft?.accountId;
    _selectedCategoryId = tx?.categoryId ?? preset?.categoryId ?? draft?.categoryId;
    _selectedDate = tx?.date ?? draft?.date ?? DateTime.now();
  }

  void _applyDraft(QuickAddDraft draft) {
    setState(() {
      _type = draft.type;
      _autoFilledFromCategory = null;
      if (draft.amount != null) {
        _amountController.text =
            draft.amount!.toFormattedString(includeCurrency: false);
        _amountError = null;
      }
      if (draft.categoryId != null) {
        _selectedCategoryId = draft.categoryId;
        _categoryError = null;
      }
      _selectedAccountId = draft.accountId;
      _selectedDate = draft.date;
      if (draft.note != null && draft.note!.isNotEmpty) {
        _noteController.text = draft.note!;
      }
    });
  }

  void _onAmountChanged() {
    final text = _amountController.text.trim();
    Money? next;
    if (text.isNotEmpty && _operatorPattern.hasMatch(text)) {
      final evaluated = MathExpressionEvaluator.tryEvaluate(text);
      if (evaluated != null && evaluated.inMinorUnits > 0) {
        next = evaluated;
      }
    }
    final clearAutoFill =
        !_isAutoFillingAmount && _autoFilledFromCategory != null;
    if (next != _liveExpressionPreview || clearAutoFill) {
      setState(() {
        _liveExpressionPreview = next;
        if (clearAutoFill) _autoFilledFromCategory = null;
      });
    }
  }

  void _maybeAutoFillIncomeAmount(Category category) {
    if (!category.type.isIncome || category.defaultBudget.inMinorUnits <= 0) {
      return;
    }
    final canReplace = _amountController.text.trim().isEmpty ||
        _autoFilledFromCategory != null;
    if (!canReplace) return;
    _isAutoFillingAmount = true;
    _amountController.text = category.defaultBudget.toFormattedString(
      includeCurrency: false,
    );
    _isAutoFillingAmount = false;
    _amountError = null;
    _autoFilledFromCategory = context.l10n.localizedCategoryName(category.name);
  }

  void _insertMathOperator(String op) {
    HapticFeedback.selectionClick();
    final value = _amountController.value;
    final text = value.text;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final updated = text.replaceRange(start, end, op);
    _amountController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + op.length),
    );
    _amountFocus.requestFocus();
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _amountController.dispose();
    _noteController.dispose();
    _scrollController.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  /// When the keyboard opens over the amount field, scroll just far enough
  /// that the whole category chip block sits above the keyboard, without
  /// pushing the amount field off the top. On small phones the amount field
  /// lands at the top with as many chips as fit below it; any overflow cuts
  /// off the least-used chips at the end (chips are sorted by frequency).
  void _revealCategoryChips() {
    if (!mounted || !_scrollController.hasClients) return;
    final amountBox = _amountKey.currentContext?.findRenderObject();
    final chipsBox = _categoriesKey.currentContext?.findRenderObject();
    if (amountBox == null || chipsBox == null) return;
    final viewport = RenderAbstractViewport.of(amountBox);
    final position = _scrollController.position;
    final chipsEndAtBottom = viewport.getOffsetToReveal(chipsBox, 1.0).offset;
    final amountAtTop = viewport.getOffsetToReveal(amountBox, 0.0).offset;
    final target = math
        .min(chipsEndAtBottom, amountAtTop)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (target > position.pixels + 0.5) position.jumpTo(target);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _showQuickAddCategorySheet(
    BuildContext context,
    CategoryType categoryType,
  ) async {
    final created = await showAddCategorySheet(
      context,
      initialType: categoryType,
      lockType: true,
    );
    if (created != null && mounted) {
      setState(() {
        _selectedCategoryId = created.id;
        _categoryError = null;
        _maybeAutoFillIncomeAmount(created);
      });
    }
  }

  Money? _tryParseAmountOrExpression(String input) {
    return MathExpressionEvaluator.tryEvaluate(input);
  }

  Future<void> _saveTransaction(List<Category> categories) async {
    setState(() {
      _amountError = null;
      _categoryError = null;
    });

    final amountText = _amountController.text.trim();
    final parsedAmount = _tryParseAmountOrExpression(amountText);

    if (parsedAmount == null || parsedAmount.inMinorUnits <= 0) {
      final normalizedRaw = Money.normalizeDigits(amountText)
          .replaceAll(',', '')
          .replaceAll('،', '')
          .replaceAll('٫', '.');
      final numVal = double.tryParse(normalizedRaw);
      if (numVal != null && numVal > Money.maxMajorUnits) {
        setState(() => _amountError = context.l10n.amountExceedsLimit);
      } else {
        setState(() => _amountError = context.l10n.enterValidAmountOrExpr);
      }
      return;
    }

    // Auto-update amount field to the evaluated clean value
    _amountController.text = parsedAmount.toFormattedString(
      includeCurrency: false,
    );

    if (_type == TransactionType.expense &&
        (_selectedCategoryId == null || _selectedCategoryId!.isEmpty)) {
      setState(
        () => _categoryError = context.l10n.selectCategoryForExpense,
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final txService = ref.read(transactionServiceProvider);
      final note = _noteController.text;
      final accounts = ref.read(activeAccountsProvider).asData?.value ?? const <Account>[];
      Account? selectedAccount;
      if (_selectedAccountId != null) {
        for (final a in accounts) {
          if (a.id == _selectedAccountId) {
            selectedAccount = a;
            break;
          }
        }
      }
      final currencyCode =
          selectedAccount?.currencyCode ??
          ref.read(primaryCurrencyProvider).code;

      if (widget.initialTransaction == null) {
        await txService.add(
          type: _type,
          amount: parsedAmount,
          currencyCode: currencyCode,
          accountId: _selectedAccountId,
          categoryId: _selectedCategoryId,
          date: _selectedDate,
          note: note,
        );
      } else {
        await txService.update(
          id: widget.initialTransaction!.id,
          type: _type,
          amount: parsedAmount,
          currencyCode: selectedAccount?.currencyCode,
          accountId: _selectedAccountId,
          updateAccountId: true,
          categoryId: _selectedCategoryId,
          date: _selectedDate,
          note: note,
        );
      }

      ref.read(refreshTriggerProvider.notifier).trigger();
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorSavingTransaction(e.toString()))));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboardInset != _lastKeyboardInset) {
      final opening = keyboardInset > _lastKeyboardInset;
      _lastKeyboardInset = keyboardInset;
      if (opening && _amountFocus.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _revealCategoryChips(),
        );
      }
    }
    final categoriesAsync = ref.watch(categoriesProvider);
    final currentCycle = ref.watch(currentCycleProvider).asData?.value;
    final allCycles = ref.watch(allCyclesProvider).asData?.value ?? const [];
    final targetCycle =
        allCycles.where((c) => c.contains(_selectedDate)).firstOrNull ??
        (currentCycle != null && currentCycle.contains(_selectedDate)
            ? currentCycle
            : null);
    final activeSummary = targetCycle != null
        ? ref.watch(cycleSummaryProvider(targetCycle)).asData?.value
        : null;
    CategoryBudget? selectedEnvelope;
    if (_type == TransactionType.expense &&
        _selectedCategoryId != null &&
        activeSummary != null) {
      for (final b in activeSummary.categoryBudgets) {
        if (b.categoryId == _selectedCategoryId &&
            b.budgetedAmount.inMinorUnits > 0) {
          selectedEnvelope = b;
          break;
        }
      }
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final isToday = _sameDay(_selectedDate, today);
    final isYesterday = _sameDay(_selectedDate, yesterday);
    final isExpense = _type == TransactionType.expense;
    final typeColor = isExpense ? context.expenseColor : context.incomeColor;
    final typeTint = isExpense
        ? context.expenseLightColor
        : context.incomeLightColor;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            16,
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compact sheet header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.initialTransaction != null
                        ? context.l10n.editTransaction
                        : context.l10n.addTransaction,
                    style: (context.textTheme.titleLarge ?? const TextStyle())
                        .copyWith(color: context.textPrimary),
                  ),
                ),
                if (widget.initialTransaction == null &&
                    Localizations.localeOf(context).languageCode == 'en') ...[
                  Material(
                    color: context.primaryLightColor,
                    shape: StadiumBorder(
                      side: BorderSide(color: context.heroBorderColor),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const ValueKey('add_dialog_quick_add_btn'),
                      onTap: () async {
                        final draft = await QuickAddSheet.showForDraft(context);
                        if (draft != null && mounted) {
                          _applyDraft(draft);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.mic_rounded,
                              size: 16,
                              color: context.primaryColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              context.l10n.quickAddVoiceButton,
                              style:
                                  (context.textTheme.labelMedium ??
                                          const TextStyle())
                                      .copyWith(
                                        color: context.primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: context.l10n.close,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Editorial Expense / Income Pill Toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.surfaceVariantColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                border: Border.all(color: context.borderColor),
              ),
              child: Row(
                children: [
                  _buildTypeToggleOption(
                    type: TransactionType.expense,
                    label: context.l10n.expense,
                    icon: Icons.arrow_upward_rounded,
                    activeColor: context.expenseColor,
                    activeBg: context.surfaceColor,
                  ),
                  const SizedBox(width: 4),
                  _buildTypeToggleOption(
                    type: TransactionType.income,
                    label: context.l10n.income,
                    icon: Icons.arrow_downward_rounded,
                    activeColor: context.incomeColor,
                    activeBg: context.surfaceColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Recessed Editorial Hero Amount Stage
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              decoration: BoxDecoration(
                color: typeTint.withValues(alpha: context.isDark ? 0.45 : 0.6),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(
                  color: _amountError != null
                      ? context.overspentColor
                      : typeColor.withValues(alpha: 0.25),
                  width: _amountError != null ? 1.5 : 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        context.l10n.currencySymbol,
                        style: context.amountStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: typeColor.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          key: _amountKey,
                          focusNode: _amountFocus,
                          controller: _amountController,
                          textInputAction: TextInputAction.next,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          autofocus: widget.initialTransaction == null,
                          style: context.amountStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                            color: typeColor,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: false,
                            hintText: '0.00',
                            hintStyle: context.amountStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              color: typeColor.withValues(alpha: 0.35),
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 4,
                            ),
                            suffix: _liveExpressionPreview == null
                                ? null
                                : Container(
                                    key: const ValueKey('amount_math_preview'),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.surfaceColor,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusPill,
                                      ),
                                      border: Border.all(
                                        color: typeColor.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      '= ${_liveExpressionPreview!.toFormattedString(includeCurrency: false)}',
                                      style: context.amountStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: typeColor,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_amountError != null) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        _amountError!,
                        style: context.captionStyle(fontWeight: FontWeight.w600, color: context.overspentColor),
                      ),
                    ),
                  ] else if (_autoFilledFromCategory != null) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.l10n.autoFilledFromCategory(
                          _autoFilledFromCategory!,
                        ),
                        key: const ValueKey('amount_autofill_hint'),
                        style: context.captionStyle(
                          fontWeight: FontWeight.w600,
                          color: context.incomeColor,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Slim inline math operator pill strip
                  Row(
                    children: [
                      for (final op in const [
                        ('+', '+'),
                        ('−', '-'),
                        ('×', '*'),
                        ('÷', '/'),
                      ]) ...[
                        Expanded(
                          child: Material(
                            color: context.surfaceColor.withValues(
                              alpha: context.isDark ? 0.7 : 0.9,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusPill,
                              ),
                              side: BorderSide(
                                color: context.borderColor,
                              ),
                            ),
                            child: InkWell(
                              key: ValueKey('math_op_${op.$2}'),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusPill,
                              ),
                              onTap: () => _insertMathOperator(op.$2),
                              child: SizedBox(
                                height: 30,
                                child: Center(
                                  child: Text(
                                    op.$1,
                                    style: context.titleStyle(fontWeight: FontWeight.w700, color: context.textPrimary),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (op.$2 != '/') const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Category selector (Required for expense; optional for income)
            KeyedSubtree(
              key: _categoriesKey,
              child: categoriesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => AppErrorState.inline(
                  onRetry: () => ref.invalidate(allCategoriesProvider),
                ),
                data: (categories) {
                  // Filter categories matching current transaction type
                  final typeFiltered = categories.where((c) {
                    return _type == TransactionType.expense
                        ? c.type.isExpense
                        : c.type.isIncome;
                  }).toList();

                  final categoryType = _type == TransactionType.expense
                      ? CategoryType.expense
                      : CategoryType.income;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.overlineText(
                              _type == TransactionType.expense
                                  ? context.l10n.categoryLabelRequired
                                  : context.l10n.categoryLabelOptional,
                            ),
                            style: context.overlineStyle(
                              color: _categoryError != null
                                  ? context.overspentColor
                                  : context.textSecondary,
                              letterSpacing: 0.6,
                            ),
                          ),
                          if (_categoryError != null)
                            Flexible(
                              child: Text(
                                _categoryError!,
                                overflow: TextOverflow.ellipsis,
                                style: context.captionStyle(fontWeight: FontWeight.bold, color: context.overspentColor),
                              ),
                            )
                          else if (selectedEnvelope != null)
                            Flexible(
                              child: _buildEnvelopeCue(
                                context,
                                selectedEnvelope,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_type == TransactionType.income)
                            ChoiceChip(
                              label: Text(context.l10n.uncategorized),
                              selected: _selectedCategoryId == null,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _selectedCategoryId = null;
                                  _categoryError = null;
                                });
                              },
                            ),
                          ...typeFiltered.map((cat) {
                            final isSelected = _selectedCategoryId == cat.id;
                            return ChoiceChip(
                              label: Text(
                                context.l10n.localizedCategoryName(cat.name),
                              ),
                              selected: isSelected,
                              visualDensity: VisualDensity.compact,
                              selectedColor: typeTint,
                              side: BorderSide(
                                color: isSelected
                                    ? typeColor
                                    : context.borderColor,
                              ),
                              labelStyle: context.bodyStyle(fontSize: 13, fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500, color: isSelected
                                    ? typeColor
                                    : context.textPrimary),
                              onSelected: (selected) {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _selectedCategoryId = selected ? cat.id : null;
                                  _categoryError = null;
                                  if (selected) {
                                    _maybeAutoFillIncomeAmount(cat);
                                  }
                                });
                              },
                            );
                          }),
                          ActionChip(
                            visualDensity: VisualDensity.compact,
                            avatar: const Icon(Icons.add, size: 16),
                            label: Text(context.l10n.newLabel),
                            onPressed: () => _showQuickAddCategorySheet(
                              context,
                              categoryType,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Compact Date Header + 1-tap quick date pills
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.overlineText(context.l10n.transactionDate),
                  style: context.overlineStyle(letterSpacing: 0.6),
                ),
                Flexible(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusXs),
                    onTap: _pickDate,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Text(
                        DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.captionStyle(fontWeight: FontWeight.w600, color: context.textSecondary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildDatePill(
                  key: const ValueKey('tx_date_today'),
                  label: context.l10n.today,
                  selected: isToday,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedDate = today);
                  },
                ),
                _buildDatePill(
                  key: const ValueKey('tx_date_yesterday'),
                  label: context.l10n.yesterday,
                  selected: isYesterday,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedDate = yesterday);
                  },
                ),
                _buildDatePill(
                  key: const ValueKey('tx_date_pick'),
                  label: (!isToday && !isYesterday)
                      ? DateFormat('d MMM').format(_selectedDate)
                      : context.l10n.pickDateShort,
                  icon: Icons.calendar_today_outlined,
                  selected: !isToday && !isYesterday,
                  onTap: _pickDate,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Optional account selector (shown once user has created accounts)
            Consumer(
              builder: (context, ref, _) {
                final accounts =
                    ref.watch(activeAccountsProvider).asData?.value ?? const [];
                if (accounts.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.overlineText(context.l10n.accountLabel),
                        style: context.overlineStyle(letterSpacing: 0.6),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(context.l10n.noneAccountOption),
                              selected: _selectedAccountId == null,
                              onSelected: (_) =>
                                  setState(() => _selectedAccountId = null),
                            ),
                            ...accounts.map(
                              (acc) => Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 6,
                                ),
                                child: ChoiceChip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(acc.name),
                                  selected: _selectedAccountId == acc.id,
                                  onSelected: (_) => setState(
                                    () => _selectedAccountId = acc.id,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Note field
            TextField(
              controller: _noteController,
              textInputAction: TextInputAction.done,
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              decoration: InputDecoration(
                labelText: context.l10n.noteOptional,
                hintText: context.l10n.noteHint,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Save button
            ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () {
                      final categories = categoriesAsync.value ?? [];
                      _saveTransaction(categories);
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: isExpense
                    ? context.primaryColor
                    : context.incomeColor,
                foregroundColor: context.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: _isSaving
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: context.onPrimaryColor,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      widget.initialTransaction != null
                          ? context.l10n.updateTransactionButton
                          : context.l10n.saveTransactionButton,
                      style: context.titleStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggleOption({
    required TransactionType type,
    required String label,
    required IconData icon,
    required Color activeColor,
    required Color activeBg,
  }) {
    final selected = _type == type;
    return Expanded(
      child: AnimatedContainer(
        duration: context.motionDuration(const Duration(milliseconds: 180)),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          boxShadow: selected ? context.cardShadow : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            onTap: () {
              if (selected) return;
              HapticFeedback.selectionClick();
              setState(() {
                _type = type;
                _selectedCategoryId = null;
                _categoryError = null;
                _autoFilledFromCategory = null;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? activeColor : context.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: context.bodyStyle(fontSize: 13, fontWeight: selected ? FontWeight.w700 : FontWeight.w600, color: selected ? activeColor : context.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnvelopeCue(BuildContext context, CategoryBudget envelope) {
    final isOver = envelope.isOverspent;
    final isWarning =
        !isOver && (envelope.isNearLimit || envelope.isLimitReached);
    final color = isOver
        ? context.overspentColor
        : isWarning
            ? context.warningColor
            : context.primaryColor;
    final bg = isOver
        ? context.overspentLightColor
        : isWarning
            ? context.warningLightColor
            : context.primaryLightColor;
    final label = isOver
        ? context.l10n.envelopeOverByShort(
            Money.fromMinorUnits(-envelope.remainingAmount.inMinorUnits)
                .toFormattedString(),
          )
        : context.l10n.envelopeRemainingShort(
            envelope.remainingAmount.toFormattedString(),
          );
    return Container(
      key: const ValueKey('tx_envelope_cue'),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.captionStyle(fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildDatePill({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Material(
      color: selected ? context.primaryLightColor : context.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        side: BorderSide(
          color: selected ? context.primaryColor : context.borderColor,
        ),
      ),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected ? context.primaryColor : context.textSecondary,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: context.captionStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? context.primaryColor : context.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
