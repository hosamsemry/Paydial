import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

class DashboardRecentTransactionsSection extends ConsumerWidget {
  final bool isAmountsHidden;
  final VoidCallback onNavigateToTransactions;

  const DashboardRecentTransactionsSection({
    super.key,
    required this.isAmountsHidden,
    required this.onNavigateToTransactions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentTxsAsync = ref.watch(recentTransactionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                context.l10n.recentTransactions,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: onNavigateToTransactions,
              child: Text(context.l10n.viewAll),
            ),
          ],
        ),
        const SizedBox(height: 8),
        recentTxsAsync.when(
          skipLoadingOnReload: true,
          loading: () => const AppSkeletonBox(height: 150, borderRadius: 16),
          error: (e, s) => AppErrorState.inline(
            onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
          ),
          data: (txs) {
            if (txs.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: context.textTertiary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.noTransactionsYet,
                          style: TextStyle(color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Card(
              child: ListView.separated(
                primary: false,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: txs.length,
                separatorBuilder: (c, i) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final tx = txs[index];
                  final isIncome = tx.isIncome;

                  return ListTile(
                    dense: true,
                    onTap: () => AddEditTransactionDialog.show(
                      context,
                      transaction: tx,
                    ),
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: isIncome
                          ? context.incomeLightColor
                          : context.expenseLightColor,
                      child: Icon(
                        isIncome
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        size: 16,
                        color: isIncome
                            ? context.incomeColor
                            : context.expenseColor,
                      ),
                    ),
                    title: Text(
                      (tx.categoryName != null && tx.categoryName!.isNotEmpty)
                          ? context.l10n.localizedCategoryName(tx.categoryName)
                          : (isIncome
                                ? context.l10n.income
                                : context.l10n.expense),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: context.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      tx.note != null && tx.note!.trim().isNotEmpty
                          ? '${DateFormat('d MMM').format(tx.date)} · ${tx.note!.trim()}'
                          : DateFormat('d MMM').format(tx.date),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                    trailing: Text(
                      isAmountsHidden
                          ? '••••'
                          : '${isIncome ? '+' : '-'}${tx.amount.toFormattedString(includeCurrency: false)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isIncome
                            ? context.incomeColor
                            : context.textPrimary,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
