import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/preset_providers.dart';
import 'package:paydial/core/providers/transaction_providers.dart';
import 'package:paydial/features/presets/domain/transaction_preset.dart';
import 'package:paydial/features/presets/presentation/presets_management_screen.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

class DashboardQuickPresetsSection extends ConsumerWidget {
  final bool isAmountsHidden;

  const DashboardQuickPresetsSection({
    super.key,
    required this.isAmountsHidden,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presetsAsync = ref.watch(allPresetsProvider);
    return presetsAsync.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (err, stack) => const SizedBox.shrink(),
      data: (presets) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.quickPresets,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: context.textSecondary,
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PresetsManagementScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Text(
                      context.l10n.manage,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: presets.length + 1,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == presets.length) {
                    return ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: Text(context.l10n.newLabel),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PresetsManagementScreen(),
                          ),
                        );
                      },
                    );
                  }
                  final p = presets[index];
                  final isIncome = p.isIncome;
                  return ActionChip(
                    avatar: Icon(
                      isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      size: 14,
                      color: isIncome
                          ? context.incomeColor
                          : context.primaryColor,
                    ),
                    tooltip: context.l10n.tapToRecordInstantly,
                    label: Text(
                      '${p.title} • ${isAmountsHidden ? '••••' : p.amount.toFormattedString(includeCurrency: false)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _executeQuickPreset(context, ref, p),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Future<void> _executeQuickPreset(
    BuildContext context,
    WidgetRef ref,
    TransactionPreset preset,
  ) async {
    HapticFeedback.lightImpact();
    if (preset.type == TransactionType.expense &&
        (preset.categoryId == null || preset.categoryId!.isEmpty)) {
      AddEditTransactionDialog.show(context, preset: preset);
      return;
    }

    try {
      final txService = ref.read(transactionServiceProvider);
      final addedTx = await txService.add(
        type: preset.type,
        amount: preset.amount,
        categoryId: preset.categoryId,
        date: DateTime.now(),
        note: preset.note ?? '',
      );

      ref.read(refreshTriggerProvider.notifier).trigger();

      if (context.mounted) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            persist: false,
            duration: const Duration(seconds: 3),
            content: Text(
              context.l10n.addedPresetNotice(
                preset.title,
                preset.amount.toFormattedString(),
              ),
            ),
            action: SnackBarAction(
              label: context.l10n.undo,
              onPressed: () async {
                HapticFeedback.lightImpact();
                await txService.delete(addedTx);
                ref.read(refreshTriggerProvider.notifier).trigger();
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.failedToAddPreset(e.toString()))),
        );
      }
    }
  }
}
