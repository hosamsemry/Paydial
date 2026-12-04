import 'package:flutter/material.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

/// Live summary strip shown above the list whenever search or filters are active.
class FilteredSummaryBar extends StatelessWidget {
  final List<TransactionModel> transactions;

  const FilteredSummaryBar({super.key, required this.transactions});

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
