import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/app/widgets/app_error_state.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/preset_providers.dart';
import 'package:money_tracker/features/presets/domain/transaction_preset.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

class PresetsManagementScreen extends ConsumerStatefulWidget {
  const PresetsManagementScreen({super.key});

  @override
  ConsumerState<PresetsManagementScreen> createState() =>
      _PresetsManagementScreenState();
}

class _PresetsManagementScreenState
    extends ConsumerState<PresetsManagementScreen> {
  void _showAddEditPresetSheet([TransactionPreset? preset]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _PresetFormSheet(preset: preset),
    );
  }

  Future<void> _deletePresetWithUndo(TransactionPreset preset) async {
    HapticFeedback.lightImpact();
    final repo = ref.read(presetRepositoryProvider);
    await repo.deletePreset(preset.id);
    ref.read(refreshTriggerProvider.notifier).trigger();

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.deletedPresetNotice(preset.title)),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () async {
            HapticFeedback.lightImpact();
            await repo.createPreset(
              title: preset.title,
              type: preset.type,
              amount: preset.amount,
              categoryId: preset.categoryId,
              note: preset.note,
            );
            ref.read(refreshTriggerProvider.notifier).trigger();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final presetsAsync = ref.watch(allPresetsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.quickTransactionPresets)),
      floatingActionButton: FloatingActionButton(
        heroTag: 'presets_add_fab',
        tooltip: context.l10n.addPresetTooltip,
        onPressed: () => _showAddEditPresetSheet(),
        child: const Icon(Icons.add),
      ),
      body: presetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorState(
          onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
        ),
        data: (presets) {
          if (presets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flash_on_outlined,
                      size: 48,
                      color: context.textTertiary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.noPresetsCreatedYet,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.presetsDescription,
                      style: TextStyle(
                        color: context.textSecondary,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showAddEditPresetSheet(),
                      icon: const Icon(Icons.add),
                      label: Text(context.l10n.createFirstPreset),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              80 + MediaQuery.of(context).padding.bottom,
            ),
            itemCount: presets.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final p = presets[index];
              final isIncome = p.type == TransactionType.income;

              return Dismissible(
                key: ValueKey('preset_${p.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsetsDirectional.only(end: 20),
                  decoration: BoxDecoration(
                    color: context.overspentColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.delete_outline, color: context.onOverspentColor),
                      const SizedBox(width: 8),
                      Text(
                        context.l10n.delete,
                        style: TextStyle(
                          color: context.onOverspentColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                onDismissed: (_) => _deletePresetWithUndo(p),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: isIncome
                          ? context.incomeLightColor
                          : context.surfaceVariantColor,
                      child: Icon(
                        isIncome
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        color: isIncome
                            ? context.incomeColor
                            : context.textPrimary,
                      ),
                    ),
                    title: Text(
                      p.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${(p.categoryName != null && p.categoryName!.isNotEmpty) ? context.l10n.localizedCategoryName(p.categoryName) : (isIncome ? context.l10n.income : context.l10n.expense)} • ${p.amount.toFormattedString(includeCurrency: false)}',
                      style: TextStyle(color: context.textSecondary),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          tooltip: context.l10n.edit,
                          onPressed: () => _showAddEditPresetSheet(p),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: context.overspentColor,
                          ),
                          tooltip: context.l10n.delete,
                          onPressed: () => _deletePresetWithUndo(p),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _PresetFormSheet extends ConsumerStatefulWidget {
  final TransactionPreset? preset;
  const _PresetFormSheet({this.preset});

  @override
  ConsumerState<_PresetFormSheet> createState() => _PresetFormSheetState();
}

class _PresetFormSheetState extends ConsumerState<_PresetFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  String? _selectedCategoryId;
  String? _titleError;
  String? _amountError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.preset;
    _titleController = TextEditingController(text: p?.title ?? '');
    _amountController = TextEditingController(
      text: p != null
          ? p.amount.toFormattedString(includeCurrency: false)
          : '',
    );
    _noteController = TextEditingController(text: p?.note ?? '');
    _type = p?.type ?? TransactionType.expense;
    _selectedCategoryId = p?.categoryId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _titleError = null;
      _amountError = null;
    });

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = context.l10n.titleRequired);
      return;
    }

    final amount = Money.tryParse(_amountController.text.trim());
    if (amount == null || amount.inMinorUnits <= 0) {
      setState(() => _amountError = context.l10n.enterAmountGreaterThanZero);
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(presetRepositoryProvider);
      if (widget.preset == null) {
        await repo.createPreset(
          title: title,
          type: _type,
          categoryId: _selectedCategoryId,
          amount: amount,
          note: _noteController.text,
        );
      } else {
        await repo.updatePreset(
          id: widget.preset!.id,
          title: title,
          type: _type,
          categoryId: _selectedCategoryId,
          amount: amount,
          note: _noteController.text,
        );
      }
      ref.read(refreshTriggerProvider.notifier).trigger();
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _titleError = context.l10n.failedToSave(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final bottomInset =
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      key: const ValueKey('preset_form_sheet'),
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
                  widget.preset != null
                      ? context.l10n.editQuickPreset
                      : context.l10n.newQuickPreset,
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
          const SizedBox(height: 12),
          SegmentedButton<TransactionType>(
            segments: [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text(context.l10n.expense),
                icon: const Icon(Icons.arrow_upward, size: 16),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text(context.l10n.income),
                icon: const Icon(Icons.arrow_downward, size: 16),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (set) {
              HapticFeedback.selectionClick();
              setState(() {
                _type = set.first;
                _selectedCategoryId = null;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            autofocus: widget.preset == null,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: InputDecoration(
              labelText: context.l10n.presetTitleLabel,
              hintText: context.l10n.presetTitleHint,
              errorText: _titleError,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            textInputAction: TextInputAction.next,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.l10n.amountLabelWithCurrency,
              prefixText: '${context.l10n.currencySymbol} ',
              errorText: _amountError,
            ),
          ),
          const SizedBox(height: 16),
          categoriesAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => AppErrorState.inline(
              onRetry: () => ref.invalidate(allCategoriesProvider),
            ),
            data: (cats) {
              final filtered = cats
                  .where(
                    (c) => _type == TransactionType.expense
                        ? c.type.isExpense
                        : c.type.isIncome,
                  )
                  .toList();

              final validCategoryId = filtered.any(
                (c) => c.id == _selectedCategoryId,
              )
                  ? _selectedCategoryId
                  : null;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.categoryLabelOptional,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(context.l10n.noCategory),
                        selected: validCategoryId == null,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedCategoryId = null);
                        },
                      ),
                      for (final c in filtered)
                        ChoiceChip(
                          label: Text(context.l10n.localizedCategoryName(c.name)),
                          selected: validCategoryId == c.id,
                          selectedColor: context.primaryLightColor,
                          labelStyle: TextStyle(
                            fontWeight: validCategoryId == c.id
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: validCategoryId == c.id
                                ? context.primaryColor
                                : context.textPrimary,
                          ),
                          onSelected: (selected) {
                            HapticFeedback.selectionClick();
                            setState(
                              () => _selectedCategoryId = selected ? c.id : null,
                            );
                          },
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: InputDecoration(
              labelText: context.l10n.defaultNoteOptional,
              hintText: context.l10n.dailyCommuteHint,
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
                    widget.preset != null
                        ? context.l10n.update
                        : context.l10n.save,
                  ),
          ),
        ],
      ),
    );
  }
}
