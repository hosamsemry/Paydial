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
import 'package:paydial/features/transactions/domain/transaction_model.dart';

class AddEditTransactionDialog extends ConsumerStatefulWidget {
  final TransactionModel? initialTransaction;
  final TransactionPreset? initialPreset;
  final TransactionType defaultType;

  const AddEditTransactionDialog({
    super.key,
    this.initialTransaction,
    this.initialPreset,
    this.defaultType = TransactionType.expense,
  });

  static Future<void> show(
    BuildContext context, {
    TransactionModel? transaction,
    TransactionPreset? preset,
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

  static final RegExp _operatorPattern = RegExp(r'[+\-*/×÷]');

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    final preset = widget.initialPreset;
    _type = tx?.type ?? preset?.type ?? widget.defaultType;
    _amountController = TextEditingController(
      text: tx != null
          ? tx.amount.toFormattedString(includeCurrency: false)
          : preset != null
          ? preset.amount.toFormattedString(includeCurrency: false)
          : '',
    );
    _amountController.addListener(_onAmountChanged);
    _noteController = TextEditingController(
      text: tx?.note ?? preset?.note ?? '',
    );
    _selectedAccountId = tx?.accountId;
    _selectedCategoryId = tx?.categoryId ?? preset?.categoryId;
    _selectedDate = tx?.date ?? DateTime.now();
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
    if (next != _liveExpressionPreview) {
      setState(() => _liveExpressionPreview = next);
    }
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
        if (categoryType.isIncome &&
            _amountController.text.trim().isEmpty &&
            created.defaultBudget.inMinorUnits > 0) {
          _amountController.text = created.defaultBudget.toFormattedString(
            includeCurrency: false,
          );
        }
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
    final activeSummary = currentCycle != null
        ? ref.watch(cycleSummaryProvider(currentCycle)).asData?.value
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

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            20,
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.initialTransaction != null
                        ? context.l10n.editTransaction
                        : context.l10n.addTransaction,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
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
            const SizedBox(height: 12),

            // Segmented toggle: Expense / Income
            SegmentedButton<TransactionType>(
              segments: [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text(context.l10n.expense),
                  icon: const Icon(Icons.arrow_upward, size: 18),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text(context.l10n.income),
                  icon: const Icon(Icons.arrow_downward, size: 18),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (set) {
                HapticFeedback.selectionClick();
                final newType = set.first;
                setState(() {
                  _type = newType;
                  _selectedCategoryId =
                      null; // Clear category when toggling type
                  _categoryError = null;
                });
              },
            ),
            const SizedBox(height: 16),

            // Amount field with live math preview + compact operator buttons
            TextField(
              key: _amountKey,
              focusNode: _amountFocus,
              controller: _amountController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: widget.initialTransaction == null,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: context.l10n.amountLabelWithCurrency,
                prefixText: '${context.l10n.currencySymbol} ',
                prefixStyle: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: context.primaryColor,
                ),
                suffix: _liveExpressionPreview == null
                    ? null
                    : Container(
                        key: const ValueKey('amount_math_preview'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.primaryLightColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '= ${_liveExpressionPreview!.toFormattedString(includeCurrency: false)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.primaryColor,
                          ),
                        ),
                      ),
                errorText: _amountError,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final op in const [
                  ('+', '+'),
                  ('−', '-'),
                  ('×', '*'),
                  ('÷', '/'),
                ]) ...[
                  Material(
                    color: context.surfaceVariantColor,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      key: ValueKey('math_op_${op.$2}'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _insertMathOperator(op.$2),
                      child: SizedBox(
                        width: 48,
                        height: 36,
                        child: Center(
                          child: Text(
                            op.$1,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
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
                            _type == TransactionType.expense
                                ? context.l10n.categoryLabelRequired
                                : context.l10n.categoryLabelOptional,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _categoryError != null
                                  ? context.overspentColor
                                  : context.textSecondary,
                            ),
                          ),
                          if (_categoryError != null)
                            Flexible(
                              child: Text(
                                _categoryError!,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.overspentColor,
                                  fontWeight: FontWeight.bold,
                                ),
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
                              label: Text(context.l10n.localizedCategoryName(cat.name)),
                              selected: isSelected,
                              selectedColor:
                                  context.primaryColor.withValues(alpha: 0.18),
                              labelStyle: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? context.primaryColor
                                    : context.textPrimary,
                              ),
                              onSelected: (selected) {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _selectedCategoryId = selected ? cat.id : null;
                                  _categoryError = null;
                                  if (selected &&
                                      cat.type.isIncome &&
                                      _amountController.text.trim().isEmpty &&
                                      cat.defaultBudget.inMinorUnits > 0) {
                                    _amountController.text = cat.defaultBudget
                                        .toFormattedString(
                                          includeCurrency: false,
                                        );
                                  }
                                });
                              },
                            );
                          }),
                          ActionChip(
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

            // 1-tap quick date pills + Date picker field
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
            const SizedBox(height: 10),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: context.l10n.transactionDate,
                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
                ),
                child: Text(
                  DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 16),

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
                        context.l10n.accountLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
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
              ),
            ),
            const SizedBox(height: 24),

            // Save button
            ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () {
                      final categories = categoriesAsync.value ?? [];
                      _saveTransaction(categories);
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: _type == TransactionType.expense
                    ? context.primaryColor
                    : context.incomeColor,
                foregroundColor: context.onPrimaryColor,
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
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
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
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        side: BorderSide(
          color: selected ? context.primaryColor : context.borderColor,
        ),
      ),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? context.primaryColor : context.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
