import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/transaction_providers.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

/// Opens the structured Transactions filter bottom sheet for [activeCycle].
Future<void> showTransactionsFilterSheet(
  BuildContext context, {
  required BudgetCycle? activeCycle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TransactionsFilterSheet(activeCycle: activeCycle),
  );
}

enum _DatePreset { fullCycle, today, last7Days, custom }

/// Modern filter bottom sheet with Type segmented toggle, Category chip grid,
/// 1-tap Date presets, Sort order, and a live matching-transactions CTA.
class TransactionsFilterSheet extends ConsumerStatefulWidget {
  final BudgetCycle? activeCycle;

  const TransactionsFilterSheet({super.key, required this.activeCycle});

  @override
  ConsumerState<TransactionsFilterSheet> createState() =>
      _TransactionsFilterSheetState();
}

class _TransactionsFilterSheetState
    extends ConsumerState<TransactionsFilterSheet> {
  TransactionType? _draftType;
  String? _draftCategoryId;
  DateTimeRange? _draftDateRange;
  late TransactionSortOrder _draftSort;

  @override
  void initState() {
    super.initState();
    _draftType = ref.read(transactionTypeFilterProvider);
    _draftCategoryId = ref.read(categoryFilterProvider);
    _draftDateRange = ref.read(dateRangeFilterProvider);
    _draftSort = ref.read(transactionSortOrderProvider);
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _cycleIncludesToday {
    final c = widget.activeCycle;
    if (c == null) return true;
    final s = DateTime(c.startDate.year, c.startDate.month, c.startDate.day);
    final e = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
    return !_today.isBefore(s) && !_today.isAfter(e);
  }

  DateTimeRange _todayRange() => DateTimeRange(start: _today, end: _today);

  DateTimeRange _last7DaysRange() {
    var start = DateTime(_today.year, _today.month, _today.day - 6);
    final c = widget.activeCycle;
    if (c != null) {
      final cs = DateTime(c.startDate.year, c.startDate.month, c.startDate.day);
      if (start.isBefore(cs)) start = cs;
    }
    return DateTimeRange(start: start, end: _today);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  _DatePreset get _activeDatePreset {
    final r = _draftDateRange;
    if (r == null) return _DatePreset.fullCycle;
    if (_cycleIncludesToday && _sameDay(r.start, _today) && _sameDay(r.end, _today)) {
      return _DatePreset.today;
    }
    if (_cycleIncludesToday) {
      final last7 = _last7DaysRange();
      if (_sameDay(r.start, last7.start) && _sameDay(r.end, last7.end)) {
        return _DatePreset.last7Days;
      }
    }
    return _DatePreset.custom;
  }

  bool get _hasAnyDraftFilter =>
      _draftType != null ||
      _draftCategoryId != null ||
      _draftDateRange != null ||
      _draftSort != TransactionSortOrder.newestFirst;

  void _resetDraft() {
    HapticFeedback.selectionClick();
    setState(() {
      _draftType = null;
      _draftCategoryId = null;
      _draftDateRange = null;
      _draftSort = TransactionSortOrder.newestFirst;
    });
  }

  Future<void> _pickCustomRange() async {
    final c = widget.activeCycle;
    final initial = _draftDateRange ??
        (c != null
            ? DateTimeRange(start: c.startDate, end: c.endDate)
            : null);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: initial,
    );
    if (picked != null && mounted) {
      setState(() => _draftDateRange = picked);
    }
  }

  void _apply() {
    HapticFeedback.selectionClick();
    ref.read(transactionTypeFilterProvider.notifier).set(_draftType);
    ref.read(categoryFilterProvider.notifier).set(_draftCategoryId);
    ref.read(dateRangeFilterProvider.notifier).set(_draftDateRange);
    ref.read(transactionSortOrderProvider.notifier).set(_draftSort);
    Navigator.pop(context);
  }

  int? _computeLiveCount(List<TransactionModel>? rawTxs, String searchQuery) {
    if (rawTxs == null) return null;
    final q = searchQuery.trim().toLowerCase();
    var count = 0;
    for (final tx in rawTxs) {
      if (_draftType != null && tx.type != _draftType) continue;
      if (_draftCategoryId != null && tx.categoryId != _draftCategoryId) continue;
      if (q.isNotEmpty) {
        final note = (tx.note ?? '').toLowerCase();
        if (!note.contains(q)) continue;
      }
      if (_draftDateRange != null) {
        final d = DateTime(tx.date.year, tx.date.month, tx.date.day);
        final rs = DateTime(
          _draftDateRange!.start.year,
          _draftDateRange!.start.month,
          _draftDateRange!.start.day,
        );
        final re = DateTime(
          _draftDateRange!.end.year,
          _draftDateRange!.end.month,
          _draftDateRange!.end.day,
        );
        if (d.isBefore(rs) || d.isAfter(re)) continue;
      }
      count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categoriesAsync = ref.watch(categoriesProvider);
    final searchQuery = ref.watch(noteSearchQueryProvider);
    final rawTxsAsync = widget.activeCycle != null
        ? ref.watch(rawCycleTransactionsProvider(widget.activeCycle!))
        : null;
    final liveCount = _computeLiveCount(rawTxsAsync?.asData?.value, searchQuery);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final datePreset = _activeDatePreset;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.filtersSheetTitle,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('filter_sheet_reset_btn'),
                  onPressed: _hasAnyDraftFilter ? _resetDraft : null,
                  child: Text(l10n.reset),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Type
                    _SectionTitle(l10n.filterTypeSection),
                    const SizedBox(height: 8),
                    SegmentedButton<TransactionType?>(
                      key: const ValueKey('filter_sheet_type_segment'),
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment<TransactionType?>(
                          value: null,
                          label: Text(l10n.all),
                        ),
                        ButtonSegment<TransactionType?>(
                          value: TransactionType.expense,
                          label: Text(l10n.expenses),
                        ),
                        ButtonSegment<TransactionType?>(
                          value: TransactionType.income,
                          label: Text(l10n.income),
                        ),
                      ],
                      selected: {_draftType},
                      onSelectionChanged: (selection) {
                        HapticFeedback.selectionClick();
                        final nextType = selection.first;
                        setState(() {
                          _draftType = nextType;
                          // Drop selected category if it no longer matches the chosen type.
                          final cats = categoriesAsync.asData?.value;
                          if (cats != null &&
                              _draftCategoryId != null &&
                              nextType != null) {
                            final match = cats
                                .where((c) => c.id == _draftCategoryId)
                                .firstOrNull;
                            if (match != null) {
                              final valid = nextType == TransactionType.expense
                                  ? match.type.isExpense
                                  : match.type.isIncome;
                              if (!valid) _draftCategoryId = null;
                            }
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // 2. Date presets
                    _SectionTitle(l10n.filterDateSection),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          key: const ValueKey('filter_date_full_cycle'),
                          label: Text(l10n.datePresetFullCycle),
                          selected: datePreset == _DatePreset.fullCycle,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _draftDateRange = null);
                          },
                        ),
                        if (_cycleIncludesToday) ...[
                          ChoiceChip(
                            key: const ValueKey('filter_date_today'),
                            label: Text(l10n.today),
                            selected: datePreset == _DatePreset.today,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _draftDateRange = _todayRange());
                            },
                          ),
                          ChoiceChip(
                            key: const ValueKey('filter_date_last_7'),
                            label: Text(l10n.datePresetLast7Days),
                            selected: datePreset == _DatePreset.last7Days,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(
                                () => _draftDateRange = _last7DaysRange(),
                              );
                            },
                          ),
                        ],
                        ChoiceChip(
                          key: const ValueKey('filter_date_custom'),
                          avatar: const Icon(Icons.date_range_rounded, size: 16),
                          label: Text(
                            datePreset == _DatePreset.custom &&
                                    _draftDateRange != null
                                ? '${DateFormat('d MMM').format(_draftDateRange!.start)} – ${DateFormat('d MMM').format(_draftDateRange!.end)}'
                                : l10n.datePresetCustom,
                          ),
                          selected: datePreset == _DatePreset.custom,
                          onSelected: (_) => _pickCustomRange(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 3. Category chips
                    _SectionTitle(l10n.filterCategorySection),
                    const SizedBox(height: 8),
                    categoriesAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (categories) {
                        final filtered = categories.where((c) {
                          if (_draftType == null) return true;
                          return _draftType == TransactionType.expense
                              ? c.type.isExpense
                              : c.type.isIncome;
                        }).toList();

                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('filter_cat_all'),
                              label: Text(l10n.allCategories),
                              selected: _draftCategoryId == null,
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setState(() => _draftCategoryId = null);
                              },
                            ),
                            ...filtered.map((c) {
                              final selected = _draftCategoryId == c.id;
                              return ChoiceChip(
                                key: ValueKey('filter_cat_${c.id}'),
                                label: Text(l10n.localizedCategoryName(c.name)),
                                selected: selected,
                                onSelected: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _draftCategoryId = v ? c.id : null,
                                  );
                                },
                              );
                            }),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // 4. Sort order
                    _SectionTitle(l10n.filterSortSection),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildSortChip(
                          key: const ValueKey('filter_sort_newest'),
                          order: TransactionSortOrder.newestFirst,
                          label: l10n.sortNewest,
                        ),
                        _buildSortChip(
                          key: const ValueKey('filter_sort_oldest'),
                          order: TransactionSortOrder.oldestFirst,
                          label: l10n.sortOldest,
                        ),
                        _buildSortChip(
                          key: const ValueKey('filter_sort_highest'),
                          order: TransactionSortOrder.highestAmount,
                          label: l10n.sortHighestAmount,
                        ),
                        _buildSortChip(
                          key: const ValueKey('filter_sort_lowest'),
                          order: TransactionSortOrder.lowestAmount,
                          label: l10n.sortLowestAmount,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            Divider(height: 16, color: context.dividerColor),
            ElevatedButton(
              key: const ValueKey('filter_sheet_apply_btn'),
              onPressed: _apply,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(
                liveCount != null
                    ? l10n.showMatchingTransactions(liveCount)
                    : l10n.confirm,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortChip({
    required Key key,
    required TransactionSortOrder order,
    required String label,
  }) {
    return ChoiceChip(
      key: key,
      label: Text(label),
      selected: _draftSort == order,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _draftSort = order);
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: context.textSecondary,
      ),
    );
  }
}
