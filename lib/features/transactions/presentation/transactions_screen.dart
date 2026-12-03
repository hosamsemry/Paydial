import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/app/widgets/app_error_state.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/daily_spending_provider.dart';
import 'package:money_tracker/core/providers/transaction_providers.dart';
import 'package:money_tracker/features/categories/domain/category.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';
import 'add_edit_transaction_dialog.dart';
import 'widgets/transactions_filter_sheet.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(noteSearchQueryProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _deleteTransactionWithUndo(
    BuildContext context,
    TransactionModel tx,
  ) async {
    HapticFeedback.lightImpact();
    final container = ProviderScope.containerOf(context, listen: false);
    final txService = container.read(transactionServiceProvider);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final accentColor = context.accentColor;

    await txService.delete(tx);
    container.read(refreshTriggerProvider.notifier).trigger();

    if (!context.mounted) return;
    final name = (tx.categoryName != null && tx.categoryName!.isNotEmpty)
        ? l10n.localizedCategoryName(tx.categoryName)
        : (tx.isIncome ? l10n.income : l10n.expense);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.deletedTransactionNotice(name, tx.amount.toFormattedString()),
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
          textColor: accentColor,
          onPressed: () async {
            HapticFeedback.lightImpact();
            await txService.restore(tx);
            container.read(refreshTriggerProvider.notifier).trigger();
          },
        ),
      ),
    );
  }

  void _clearAllFiltersWithUndo(BuildContext context) {
    HapticFeedback.lightImpact();
    final container = ProviderScope.containerOf(context, listen: false);
    final prevType = container.read(transactionTypeFilterProvider);
    final prevCat = container.read(categoryFilterProvider);
    final prevRange = container.read(dateRangeFilterProvider);
    final prevSort = container.read(transactionSortOrderProvider);
    final prevSearch = container.read(noteSearchQueryProvider);

    container.read(transactionTypeFilterProvider.notifier).set(null);
    container.read(categoryFilterProvider.notifier).set(null);
    container.read(dateRangeFilterProvider.notifier).set(null);
    container
        .read(transactionSortOrderProvider.notifier)
        .set(TransactionSortOrder.newestFirst);
    container.read(noteSearchQueryProvider.notifier).set('');
    _searchController.clear();

    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final accentColor = context.accentColor;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.filtersCleared),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
          textColor: accentColor,
          onPressed: () {
            HapticFeedback.lightImpact();
            container
                .read(transactionTypeFilterProvider.notifier)
                .set(prevType);
            container.read(categoryFilterProvider.notifier).set(prevCat);
            container.read(dateRangeFilterProvider.notifier).set(prevRange);
            container
                .read(transactionSortOrderProvider.notifier)
                .set(prevSort);
            container.read(noteSearchQueryProvider.notifier).set(prevSearch);
          },
        ),
      ),
    );
  }

  String _formatDayHeader(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final d = DateTime(date.year, date.month, date.day);

    if (d == today) {
      return context.l10n.today;
    } else if (d == yesterday) {
      return context.l10n.yesterday;
    } else {
      return DateFormat('EEE, d MMM').format(date);
    }
  }

  String _formatDateRangeLabel(BuildContext context, DateTimeRange range) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;
    if (sameDay(range.start, today) && sameDay(range.end, today)) {
      return context.l10n.today;
    }
    if (sameDay(range.start, range.end)) {
      return DateFormat('d MMM').format(range.start);
    }
    return '${DateFormat('d MMM').format(range.start)} – ${DateFormat('d MMM').format(range.end)}';
  }

  String _formatSortLabel(BuildContext context, TransactionSortOrder order) {
    final l10n = context.l10n;
    return switch (order) {
      TransactionSortOrder.newestFirst => l10n.sortNewest,
      TransactionSortOrder.oldestFirst => l10n.sortOldest,
      TransactionSortOrder.highestAmount => l10n.sortHighestAmount,
      TransactionSortOrder.lowestAmount => l10n.sortLowestAmount,
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String>(noteSearchQueryProvider, (_, next) {
      if (_searchController.text != next) {
        _searchController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });

    final currentCycleAsync = ref.watch(currentCycleProvider);
    final selectedCycle = ref.watch(selectedCycleProvider);
    final allCyclesAsync = ref.watch(allCyclesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    final activeCycle = selectedCycle ?? currentCycleAsync.value;

    final typeFilter = ref.watch(transactionTypeFilterProvider);
    final categoryFilter = ref.watch(categoryFilterProvider);
    final searchQuery = ref.watch(noteSearchQueryProvider);
    final dateRange = ref.watch(dateRangeFilterProvider);
    final sortOrder = ref.watch(transactionSortOrderProvider);

    final activeFilterCount = (typeFilter != null ? 1 : 0) +
        (categoryFilter != null ? 1 : 0) +
        (dateRange != null ? 1 : 0) +
        (sortOrder != TransactionSortOrder.newestFirst ? 1 : 0);
    final hasAnyFiltering = activeFilterCount > 0 || searchQuery.isNotEmpty;

    final categories = categoriesAsync.asData?.value ?? const <Category>[];
    final selectedCategory = categoryFilter == null
        ? null
        : categories.where((c) => c.id == categoryFilter).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navTransactions),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: context.l10n.addTransaction,
            onPressed: () => AddEditTransactionDialog.show(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Cycle Selector Header
          allCyclesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, s) => const SizedBox.shrink(),
            data: (cycles) {
              if (cycles.isEmpty) return const SizedBox.shrink();
              final current = (activeCycle != null &&
                      cycles.any((c) => c.id == activeCycle.id))
                  ? activeCycle
                  : cycles.first;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                color: context.isDark
                    ? context.surfaceColor
                    : context.backgroundColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.cycleLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                    ),
                    DropdownButton<String>(
                      value: current.id,
                      underline: const SizedBox.shrink(),
                      icon: const Icon(Icons.keyboard_arrow_down),
                      items: cycles.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            c.formattedRange,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        final found = cycles.firstWhere((c) => c.id == id);
                        ref.read(selectedCycleProvider.notifier).select(found);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(height: 1),

          // Unified Search + Filter Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('transactions_search_field'),
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: InputDecoration(
                      hintText: context.l10n.searchNotesHint,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              tooltip: context.l10n.clearSearch,
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(noteSearchQueryProvider.notifier)
                                    .set('');
                              },
                            )
                          : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                    ),
                    onChanged: (val) {
                      ref.read(noteSearchQueryProvider.notifier).set(val);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: activeFilterCount > 0
                      ? context.primaryLightColor
                      : context.surfaceColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    side: BorderSide(
                      color: activeFilterCount > 0
                          ? context.primaryColor
                          : context.borderColor,
                    ),
                  ),
                  child: IconButton(
                    key: const ValueKey('transactions_open_filter_sheet_btn'),
                    tooltip: context.l10n.filterOptions,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Badge(
                      isLabelVisible: activeFilterCount > 0,
                      label: Text('$activeFilterCount'),
                      child: Icon(
                        Icons.tune_rounded,
                        color: activeFilterCount > 0
                            ? context.primaryColor
                            : context.textSecondary,
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      FocusManager.instance.primaryFocus?.unfocus();
                      showTransactionsFilterSheet(
                        context,
                        activeCycle: activeCycle,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Active Filter Pills (only shown when at least 1 sheet filter is active)
          if (activeFilterCount > 0)
            SizedBox(
              height: 44,
              child: ListView(
                key: const ValueKey('active_filter_pills_bar'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  if (typeFilter != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        key: const ValueKey('active_pill_type'),
                        label: Text(
                          typeFilter == TransactionType.expense
                              ? context.l10n.expenses
                              : context.l10n.income,
                        ),
                        selected: true,
                        showCheckmark: false,
                        onDeleted: () {
                          HapticFeedback.selectionClick();
                          ref
                              .read(transactionTypeFilterProvider.notifier)
                              .set(null);
                        },
                      ),
                    ),
                  if (categoryFilter != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        key: const ValueKey('active_pill_category'),
                        label: Text(
                          selectedCategory != null
                              ? context.l10n.localizedCategoryName(
                                  selectedCategory.name,
                                )
                              : context.l10n.categoryLabelOptional,
                        ),
                        selected: true,
                        showCheckmark: false,
                        onDeleted: () {
                          HapticFeedback.selectionClick();
                          ref.read(categoryFilterProvider.notifier).set(null);
                        },
                      ),
                    ),
                  if (dateRange != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        key: const ValueKey('active_pill_date'),
                        label: Text(_formatDateRangeLabel(context, dateRange)),
                        selected: true,
                        showCheckmark: false,
                        onDeleted: () {
                          HapticFeedback.selectionClick();
                          ref.read(dateRangeFilterProvider.notifier).set(null);
                        },
                      ),
                    ),
                  if (sortOrder != TransactionSortOrder.newestFirst)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: InputChip(
                        key: const ValueKey('active_pill_sort'),
                        avatar: const Icon(Icons.sort_rounded, size: 16),
                        label: Text(_formatSortLabel(context, sortOrder)),
                        selected: true,
                        showCheckmark: false,
                        onDeleted: () {
                          HapticFeedback.selectionClick();
                          ref
                              .read(transactionSortOrderProvider.notifier)
                              .set(TransactionSortOrder.newestFirst);
                        },
                      ),
                    ),
                  ActionChip(
                    key: const ValueKey('active_pill_clear_all'),
                    label: Text(
                      context.l10n.clearAllFilters,
                      style: TextStyle(
                        color: context.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => _clearAllFiltersWithUndo(context),
                  ),
                ],
              ),
            ),

          // Transactions List (+ live filtered summary when filtered/searched)
          Expanded(
            child: activeCycle == null
                ? const Center(child: CircularProgressIndicator())
                : Consumer(
                    builder: (context, ref, child) {
                      final txsAsync = ref.watch(
                        transactionsForCycleProvider(activeCycle),
                      );

                      return txsAsync.when(
                        skipLoadingOnReload: true,
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (err, stack) => AppErrorState(
                          onRetry: () => ref
                              .read(refreshTriggerProvider.notifier)
                              .trigger(),
                        ),
                        data: (transactions) {
                          if (transactions.isEmpty) {
                            return _buildEmptyState(
                              context,
                              hasAnyFiltering: hasAnyFiltering,
                            );
                          }

                          final isAmountSort =
                              sortOrder == TransactionSortOrder.highestAmount ||
                                  sortOrder ==
                                      TransactionSortOrder.lowestAmount;

                          return Column(
                            children: [
                              if (hasAnyFiltering)
                                _FilteredSummaryBar(transactions: transactions),
                              Expanded(
                                child: isAmountSort
                                    ? _buildFlatSortedList(
                                        context,
                                        transactions,
                                      )
                                    : _buildDayGroupedList(
                                        context,
                                        transactions,
                                        descending: sortOrder ==
                                            TransactionSortOrder.newestFirst,
                                      ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'transactions_add_fab',
        onPressed: () => AddEditTransactionDialog.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required bool hasAnyFiltering,
  }) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasAnyFiltering
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_outlined,
              size: 56,
              color: context.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noTransactionsFound,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (hasAnyFiltering) ...[
              const SizedBox(height: 6),
              Text(
                l10n.noMatchingTransactionsHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const ValueKey('empty_clear_filters_btn'),
                onPressed: () => _clearAllFiltersWithUndo(context),
                icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                label: Text(l10n.clearAllFilters),
              ),
            ] else ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => AddEditTransactionDialog.show(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.addTransaction),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFlatSortedList(
    BuildContext context,
    List<TransactionModel> transactions,
  ) {
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        96 + MediaQuery.of(context).padding.bottom,
      ),
      itemCount: transactions.length,
      itemBuilder: (context, index) => _buildTransactionRow(
        context,
        transactions[index],
        showDateInSubtitle: true,
      ),
    );
  }

  Widget _buildDayGroupedList(
    BuildContext context,
    List<TransactionModel> transactions, {
    required bool descending,
  }) {
    final dayGroups = groupTransactionsByDay(
      transactions,
      descending: descending,
    );

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        // Room to scroll the last row clear of the add button.
        96 + MediaQuery.of(context).padding.bottom,
      ),
      itemCount: dayGroups.length,
      itemBuilder: (context, groupIndex) {
        final group = dayGroups[groupIndex];
        final hasExpenses = group.totalSpent.inMinorUnits > 0;
        final hasIncome = group.totalIncome.inMinorUnits > 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                4,
                groupIndex == 0 ? 4 : 16,
                4,
                8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: context.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatDayHeader(context, group.date),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                          color: context.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat('d MMM yyyy').format(group.date),
                        style: TextStyle(
                          fontSize: 11,
                          color: context.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  if (hasExpenses)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.surfaceVariantColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        context.l10n.spentPrefix(
                          group.totalSpent.toFormattedString(
                            includeCurrency: false,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
                      ),
                    )
                  else if (hasIncome)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.incomeLightColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        context.l10n.incomePrefix(
                          group.totalIncome.toFormattedString(
                            includeCurrency: false,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: context.incomeColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            ...group.transactions.map(
              (tx) => _buildTransactionRow(context, tx),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTransactionRow(
    BuildContext context,
    TransactionModel tx, {
    bool showDateInSubtitle = false,
  }) {
    final isIncome = tx.isIncome;
    final hasNote = tx.note != null && tx.note!.isNotEmpty;
    final dateText = showDateInSubtitle ? DateFormat('d MMM').format(tx.date) : null;
    final subtitleText = [
      ?dateText,
      if (hasNote) tx.note!,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('tx_${tx.id}'),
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
        onDismissed: (_) => _deleteTransactionWithUndo(context, tx),
        child: Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            onTap: () => AddEditTransactionDialog.show(context, transaction: tx),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            leading: CircleAvatar(
              backgroundColor: isIncome
                  ? context.incomeLightColor
                  : context.expenseLightColor,
              child: Icon(
                isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: isIncome ? context.incomeColor : context.expenseColor,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    (tx.categoryName != null && tx.categoryName!.isNotEmpty)
                        ? context.l10n.localizedCategoryName(tx.categoryName)
                        : (isIncome
                              ? context.l10n.income
                              : context.l10n.expense),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${isIncome ? '+' : '-'}${tx.amount.toFormattedString(includeCurrency: false)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isIncome ? context.incomeColor : context.textPrimary,
                  ),
                ),
              ],
            ),
            subtitle: subtitleText.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  )
                : null,
            trailing: IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 20,
                color: context.overspentColor,
              ),
              tooltip: context.l10n.delete,
              onPressed: () => _deleteTransactionWithUndo(context, tx),
            ),
          ),
        ),
      ),
    );
  }
}

/// Live summary strip shown above the list whenever search or filters are active.
class _FilteredSummaryBar extends StatelessWidget {
  final List<TransactionModel> transactions;

  const _FilteredSummaryBar({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    var expenseMinor = 0;
    var incomeMinor = 0;
    for (final tx in transactions) {
      if (tx.isIncome) {
        incomeMinor += tx.amount.inMinorUnits;
      } else {
        expenseMinor += tx.amount.inMinorUnits;
      }
    }

    return Container(
      key: const ValueKey('filtered_summary_bar'),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.surfaceVariantColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.matchingTransactionsCount(transactions.length),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: context.textSecondary,
              ),
            ),
          ),
          if (incomeMinor > 0) ...[
            Text(
              '+${Money.fromMinorUnits(incomeMinor).toFormattedString(currencySymbol: l10n.currencySymbol)}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: context.incomeColor,
              ),
            ),
            if (expenseMinor > 0) const SizedBox(width: 10),
          ],
          if (expenseMinor > 0)
            Text(
              '-${Money.fromMinorUnits(expenseMinor).toFormattedString(currencySymbol: l10n.currencySymbol)}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
