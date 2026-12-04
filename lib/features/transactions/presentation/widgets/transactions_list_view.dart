import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/daily_spending_provider.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

class TransactionsEmptyState extends StatelessWidget {
  final bool hasAnyFiltering;
  final VoidCallback onClearFilters;

  const TransactionsEmptyState({
    super.key,
    required this.hasAnyFiltering,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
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
                onPressed: onClearFilters,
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
}

class TransactionsListView extends StatelessWidget {
  final List<TransactionModel> transactions;
  final TransactionSortOrder sortOrder;
  final ValueChanged<TransactionModel> onDelete;

  const TransactionsListView({
    super.key,
    required this.transactions,
    required this.sortOrder,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isAmountSort =
        sortOrder == TransactionSortOrder.highestAmount ||
        sortOrder == TransactionSortOrder.lowestAmount;

    if (isAmountSort) {
      return ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          96 + MediaQuery.of(context).padding.bottom,
        ),
        itemCount: transactions.length,
        itemBuilder: (context, index) => _TransactionRow(
          tx: transactions[index],
          showDateInSubtitle: true,
          onDelete: () => onDelete(transactions[index]),
        ),
      );
    }

    final dayGroups = groupTransactionsByDay(
      transactions,
      descending: sortOrder == TransactionSortOrder.newestFirst,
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
                          fontSize: 12,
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
                          fontSize: 12,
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
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: context.incomeColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            ...group.transactions.map(
              (tx) => _TransactionRow(tx: tx, onDelete: () => onDelete(tx)),
            ),
          ],
        );
      },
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
}

class _TransactionRow extends StatelessWidget {
  final TransactionModel tx;
  final bool showDateInSubtitle;
  final VoidCallback onDelete;

  const _TransactionRow({
    required this.tx,
    this.showDateInSubtitle = false,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.isIncome;
    final hasNote = tx.note != null && tx.note!.isNotEmpty;
    final dateText = showDateInSubtitle
        ? DateFormat('d MMM').format(tx.date)
        : null;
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
        onDismissed: (_) => onDelete(),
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
              onPressed: onDelete,
            ),
          ),
        ),
      ),
    );
  }
}
