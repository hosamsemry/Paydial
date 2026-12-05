import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/app/widgets/cycle_selector_bar.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/guide_provider.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/onboarding/presentation/widgets/contextual_tip_card.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import 'add_edit_transaction_dialog.dart';
import 'widgets/filtered_summary_bar.dart';
import 'widgets/transactions_filter_sheet.dart';
import 'widgets/transactions_list_view.dart';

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
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.filtersCleared),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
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
      ),
      body: Column(
        children: [
          // Cycle Selector Header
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

          ContextualTipCard(
            tipId: GuideTipId.transactions,
            icon: Icons.filter_list_rounded,
            title: context.l10n.guideTipTransactionsTitle,
            body: context.l10n.guideTipTransactionsBody,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          ),

          // Transactions List (+ live filtered summary when filtered/searched)
          Expanded(
            child: activeCycle == null
                ? const AppSkeletonList(itemCount: 5, itemHeight: 68)
                : Consumer(
                    builder: (context, ref, child) {
                      final txsAsync = ref.watch(
                        transactionsForCycleProvider(activeCycle),
                      );

                      return txsAsync.when(
                        skipLoadingOnReload: true,
                        loading: () =>
                            const AppSkeletonList(itemCount: 5, itemHeight: 68),
                        error: (err, stack) => AppErrorState(
                          onRetry: () => ref
                              .read(refreshTriggerProvider.notifier)
                              .trigger(),
                        ),
                        data: (transactions) {
                          if (transactions.isEmpty) {
                            return TransactionsEmptyState(
                              hasAnyFiltering: hasAnyFiltering,
                              onClearFilters: () =>
                                  _clearAllFiltersWithUndo(context),
                            );
                          }

                          return Column(
                            children: [
                              if (hasAnyFiltering)
                                FilteredSummaryBar(transactions: transactions),
                              Expanded(
                                child: TransactionsListView(
                                  transactions: transactions,
                                  sortOrder: sortOrder,
                                  onDelete: (tx) =>
                                      _deleteTransactionWithUndo(context, tx),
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
}
