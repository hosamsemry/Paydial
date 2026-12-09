import 'package:flutter/material.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

/// Stacked FAB pair placed on Dashboard and Transactions:
/// - Compact Mic FAB directly above `+` for 1-tap Voice & Text Quick Add.
/// - Standard `+` FAB preserving existing manual-entry muscle memory.
class QuickAddFabColumn extends StatelessWidget {
  final String heroPrefix;

  const QuickAddFabColumn({
    super.key,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton.small(
          key: ValueKey('${heroPrefix}_quick_add_fab'),
          heroTag: '${heroPrefix}_quick_add_fab',
          tooltip: context.l10n.quickAddFabTooltip,
          backgroundColor: context.surfaceColor,
          foregroundColor: context.primaryColor,
          elevation: 2,
          onPressed: () => QuickAddSheet.show(context),
          child: Icon(isEnglish ? Icons.mic_rounded : Icons.bolt_rounded),
        ),
        const SizedBox(height: 10),
        FloatingActionButton(
          key: ValueKey('${heroPrefix}_add_fab'),
          heroTag: '${heroPrefix}_add_fab',
          tooltip: context.l10n.addTransaction,
          onPressed: () => AddEditTransactionDialog.show(context),
          child: const Icon(Icons.add),
        ),
      ],
    );
  }
}
