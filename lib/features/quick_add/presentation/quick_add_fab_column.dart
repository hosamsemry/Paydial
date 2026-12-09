import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

/// Single `+` FAB placed on Dashboard and Transactions:
/// - Tap opens [AddEditTransactionDialog] (which includes the Voice pill in English).
/// - Long-press in English jumps directly into [QuickAddSheet] for hands-free voice entry.
class QuickAddFabColumn extends StatelessWidget {
  final String heroPrefix;

  const QuickAddFabColumn({
    super.key,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final fab = FloatingActionButton(
      key: ValueKey('${heroPrefix}_add_fab'),
      heroTag: '${heroPrefix}_add_fab',
      // Omit Tooltip in English so its built-in long-press recognizer does not
      // intercept the GestureDetector long-press shortcut to Voice Quick Add.
      tooltip: isEnglish ? null : context.l10n.addTransaction,
      onPressed: () => AddEditTransactionDialog.show(context),
      child: const Icon(Icons.add),
    );

    if (!isEnglish) return fab;

    return Semantics(
      label: context.l10n.addTransaction,
      child: GestureDetector(
        onLongPress: () {
          HapticFeedback.mediumImpact();
          QuickAddSheet.show(context);
        },
        child: fab,
      ),
    );
  }
}
