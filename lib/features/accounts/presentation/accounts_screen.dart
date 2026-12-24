import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/account_providers.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  static IconData iconForType(AccountType type) {
    return switch (type) {
      AccountType.cash => Icons.payments_outlined,
      AccountType.bank => Icons.account_balance_outlined,
      AccountType.card => Icons.credit_card_outlined,
      AccountType.wallet => Icons.account_balance_wallet_outlined,
    };
  }

  static String labelForType(BuildContext context, AccountType type) {
    final l10n = context.l10n;
    return switch (type) {
      AccountType.cash => l10n.accountTypeCash,
      AccountType.bank => l10n.accountTypeBank,
      AccountType.card => l10n.accountTypeCard,
      AccountType.wallet => l10n.accountTypeWallet,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final primaryCurrency = ref.watch(primaryCurrencyProvider);
    final isAmountsHidden = ref.watch(dashboardAmountsHiddenProvider);
    final accountsAsync = ref.watch(accountsWithBalancesProvider);
    final transfersAsync = ref.watch(recentTransfersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accountsTitle),
        actions: [
          accountsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (items) => items.length >= 2
                ? TextButton.icon(
                    key: const ValueKey('accounts_transfer_btn'),
                    onPressed: () => _showTransferSheet(
                      context,
                      ref,
                      items.map((e) => e.account).toList(),
                    ),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: Text(l10n.transferBetweenAccounts),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: accountsAsync.when(
        skipLoadingOnReload: true,
        loading: () => const AppSkeletonList(itemCount: 3, itemHeight: 84),
        error: (_, _) => AppErrorState(
          onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
        ),
        data: (accounts) {
          if (accounts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 56,
                      color: context.textTertiary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.noAccountsYet,
                      style: (context.textTheme.titleLarge ?? const TextStyle()).copyWith(fontSize: 17, fontWeight: FontWeight.bold, color: context.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.noAccountsDesc,
                      textAlign: TextAlign.center,
                      style: context.bodyStyle(fontSize: 13, color: context.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      key: const ValueKey('empty_add_account_btn'),
                      onPressed: () => _showAccountFormSheet(
                        context,
                        ref,
                        defaultCurrency: primaryCurrency,
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.addAccount),
                    ),
                  ],
                ),
              ),
            );
          }

          // Group totals by currency so mixed-currency accounts never sum apples + oranges.
          final totalsByCurrency = <String, int>{};
          for (final item in accounts) {
            totalsByCurrency[item.account.currencyCode] =
                (totalsByCurrency[item.account.currencyCode] ?? 0) +
                item.currentBalance.inMinorUnits;
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              96 + MediaQuery.of(context).padding.bottom,
            ),
            children: [
              Container(
                decoration: context.editorialCardDecoration(
                  radius: AppTheme.radiusLg,
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.totalAccountsBalance,
                      style: context.captionStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...totalsByCurrency.entries.map((entry) {
                      final cur = AppCurrency.fromCode(entry.key);
                      final symbol = cur.symbol(isArabic: l10n.isArabic);
                      final formatted = isAmountsHidden
                          ? '••••'
                          : Money.fromMinorUnits(entry.value).toFormattedString(
                              currencySymbol: symbol,
                              includeCurrency: symbol.isNotEmpty,
                            );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            formatted,
                            maxLines: 1,
                            style: context.amountStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: isAmountsHidden ? 2.0 : -0.4,
                              color: entry.value < 0 && !isAmountsHidden
                                  ? context.overspentColor
                                  : context.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...accounts.map((item) {
                final acc = item.account;
                final symbol = acc.currency.symbol(isArabic: l10n.isArabic);
                final balanceText = isAmountsHidden
                    ? '••••'
                    : item.currentBalance.toFormattedString(
                        currencySymbol: symbol,
                        includeCurrency: symbol.isNotEmpty,
                      );
                return Container(
                  key: ValueKey('account_card_${acc.id}'),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: context.editorialCardDecoration(
                    radius: AppTheme.radiusMd,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: context.primaryLightColor,
                        child: Icon(
                          iconForType(acc.type),
                          color: context.primaryColor,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        acc.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.bodyStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${labelForType(context, acc.type)} · ${acc.currencyCode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.captionStyle(
                          color: context.textSecondary,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 126),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                balanceText,
                                maxLines: 1,
                                style: context.amountStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: isAmountsHidden ? 1.8 : 0,
                                  color:
                                      item.currentBalance.inMinorUnits < 0 &&
                                          !isAmountsHidden
                                      ? context.overspentColor
                                      : context.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (action) async {
                              if (action == 'edit') {
                                await _showAccountFormSheet(
                                  context,
                                  ref,
                                  existing: acc,
                                  defaultCurrency: primaryCurrency,
                                );
                              } else if (action == 'archive') {
                                await ref
                                    .read(accountRepositoryProvider)
                                    .archiveAccount(acc.id);
                                ref
                                    .read(refreshTriggerProvider.notifier)
                                    .trigger();
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(l10n.edit),
                              ),
                              PopupMenuItem(
                                value: 'archive',
                                child: Text(l10n.archiveAccount),
                              ),
                            ],
                          ),
                        ],
                      ),
                      onTap: () => _showAccountActivitySheet(
                        context,
                        ref,
                        item: item,
                        defaultCurrency: primaryCurrency,
                      ),
                    ),
                  ),
                );
              }),
              transfersAsync.when(
                skipLoadingOnReload: true,
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (transfers) {
                  if (transfers.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        l10n.recentTransfers,
                        style: context.titleStyle(fontSize: 15, fontWeight: FontWeight.bold, color: context.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: ListView.separated(
                          primary: false,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: transfers.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final tr = transfers[index];
                            final sym = AppCurrency.fromCode(
                              tr.currencyCode,
                            ).symbol(isArabic: l10n.isArabic);
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: context.surfaceVariantColor,
                                child: Icon(
                                  Icons.swap_horiz_rounded,
                                  size: 16,
                                  color: context.primaryColor,
                                ),
                              ),
                              title: Text(
                                '${tr.fromAccountName} → ${tr.toAccountName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textPrimary),
                              ),
                              subtitle: Text(
                                tr.note != null && tr.note!.isNotEmpty
                                    ? '${DateFormat('d MMM').format(tr.date)} · ${tr.note}'
                                    : DateFormat('d MMM').format(tr.date),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.captionStyle(color: context.textSecondary),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 112,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: Text(
                                        isAmountsHidden
                                            ? '••••'
                                            : tr.amount.toFormattedString(
                                                currencySymbol: sym,
                                                includeCurrency: sym.isNotEmpty,
                                              ),
                                        maxLines: 1,
                                        style: context.amountStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: isAmountsHidden
                                              ? 1.5
                                              : 0,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: context.overspentColor,
                                    ),
                                    tooltip: l10n.delete,
                                    onPressed: () async {
                                      await ref
                                          .read(accountRepositoryProvider)
                                          .deleteTransfer(tr.id);
                                      ref
                                          .read(refreshTriggerProvider.notifier)
                                          .trigger();
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
      floatingActionButton:
          (accountsAsync.asData?.value.isNotEmpty ?? false)
              ? FloatingActionButton(
                  heroTag: 'accounts_add_fab',
                  onPressed: () => _showAccountFormSheet(
                    context,
                    ref,
                    defaultCurrency: primaryCurrency,
                  ),
                  child: const Icon(Icons.add),
                )
              : null,
    );
  }

  Future<void> _showAccountFormSheet(
    BuildContext context,
    WidgetRef ref, {
    Account? existing,
    required AppCurrency defaultCurrency,
  }) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final openingController = TextEditingController(
      text: existing != null && existing.openingBalance.inMinorUnits != 0
          ? existing.openingBalance.toFormattedString(includeCurrency: false)
          : '',
    );
    var selectedType = existing?.type ?? AccountType.cash;
    var selectedCurrency = existing != null
        ? AppCurrency.fromCode(existing.currencyCode)
        : defaultCurrency;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final l10n = ctx.l10n;
          final keyboardBottom = MediaQuery.viewInsetsOf(ctx).bottom;
          final systemBottom = MediaQuery.viewPaddingOf(ctx).bottom;
          final bottomPad =
              20 +
              (keyboardBottom > systemBottom ? keyboardBottom : systemBottom);
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, bottomPad),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null ? l10n.addAccount : l10n.editAccount,
                    style: (ctx.textTheme.titleLarge ?? const TextStyle()).copyWith(fontSize: 18, fontWeight: FontWeight.bold, color: ctx.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('account_name_field'),
                    controller: nameController,
                    autofocus: existing == null,
                    decoration: InputDecoration(
                      labelText: l10n.accountNameLabel,
                      errorText: error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.accountTypeLabel,
                    style: ctx.captionStyle(fontWeight: FontWeight.w600, color: ctx.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AccountType.values.map((t) {
                      return ChoiceChip(
                        avatar: Icon(iconForType(t), size: 16),
                        label: Text(labelForType(ctx, t)),
                        selected: selectedType == t,
                        onSelected: (_) =>
                            setModalState(() => selectedType = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<AppCurrency>(
                    initialValue: selectedCurrency == AppCurrency.none
                        ? AppCurrency.egp
                        : selectedCurrency,
                    decoration: InputDecoration(labelText: l10n.currencyLabel),
                    items: AppCurrency.values
                        .where((c) => c != AppCurrency.none)
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.displayLabel(isArabic: l10n.isArabic)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedCurrency = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('account_opening_balance_field'),
                    controller: openingController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.openingBalanceLabel,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('account_save_btn'),
                    onPressed: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        setModalState(() => error = l10n.enterAccountName);
                        return;
                      }
                      final opening = openingController.text.trim().isEmpty
                          ? const Money.zero()
                          : (Money.tryParse(openingController.text.trim()) ??
                                const Money.zero());
                      final repo = ref.read(accountRepositoryProvider);
                      if (existing == null) {
                        await repo.createAccount(
                          name: name,
                          type: selectedType,
                          currencyCode: selectedCurrency.code,
                          openingBalance: opening,
                        );
                      } else {
                        await repo.updateAccount(
                          id: existing.id,
                          name: name,
                          type: selectedType,
                          currencyCode: selectedCurrency.code,
                          openingBalance: opening,
                        );
                      }
                      HapticFeedback.mediumImpact();
                      ref.read(refreshTriggerProvider.notifier).trigger();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    nameController.dispose();
    openingController.dispose();
  }

  Future<void> _showTransferSheet(
    BuildContext context,
    WidgetRef ref,
    List<Account> accounts,
  ) async {
    var fromId = accounts.first.id;
    var toId = accounts.length > 1 ? accounts[1].id : accounts.first.id;
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final l10n = ctx.l10n;
          final keyboardBottom = MediaQuery.viewInsetsOf(ctx).bottom;
          final systemBottom = MediaQuery.viewPaddingOf(ctx).bottom;
          final bottomPad =
              20 +
              (keyboardBottom > systemBottom ? keyboardBottom : systemBottom);
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, bottomPad),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.transferBetweenAccounts,
                    style: (ctx.textTheme.titleLarge ?? const TextStyle()).copyWith(fontSize: 18, fontWeight: FontWeight.bold, color: ctx.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: fromId,
                    decoration: InputDecoration(
                      labelText: l10n.fromAccountLabel,
                    ),
                    items: accounts
                        .map(
                          (a) => DropdownMenuItem(
                            value: a.id,
                            child: Text(a.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => fromId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: toId,
                    decoration: InputDecoration(labelText: l10n.toAccountLabel),
                    items: accounts
                        .map(
                          (a) => DropdownMenuItem(
                            value: a.id,
                            child: Text(a.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => toId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('transfer_amount_field'),
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.amountLabel,
                      errorText: error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(labelText: l10n.noteOptional),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('transfer_submit_btn'),
                    onPressed: () async {
                      if (fromId == toId) {
                        setModalState(
                          () => error = l10n.sameAccountTransferError,
                        );
                        return;
                      }
                      final fromAccount = accounts.firstWhere(
                        (a) => a.id == fromId,
                      );
                      final toAccount = accounts.firstWhere(
                        (a) => a.id == toId,
                      );
                      if (fromAccount.currencyCode.toUpperCase() !=
                          toAccount.currencyCode.toUpperCase()) {
                        setModalState(
                          () => error = l10n.differentCurrencyTransferError,
                        );
                        return;
                      }
                      final parsed = Money.tryParse(
                        amountController.text.trim(),
                      );
                      if (parsed == null || parsed.inMinorUnits <= 0) {
                        setModalState(() => error = l10n.enterValidAmount);
                        return;
                      }
                      await ref
                          .read(accountRepositoryProvider)
                          .recordTransfer(
                            fromAccountId: fromId,
                            toAccountId: toId,
                            amount: parsed,
                            date: DateTime.now(),
                            note: noteController.text,
                          );
                      HapticFeedback.mediumImpact();
                      ref.read(refreshTriggerProvider.notifier).trigger();
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.transferRecordedNotice)),
                        );
                      }
                    },
                    child: Text(l10n.confirm),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    amountController.dispose();
    noteController.dispose();
  }

  Future<void> _showAccountActivitySheet(
    BuildContext context,
    WidgetRef ref, {
    required AccountWithBalance item,
    required AppCurrency defaultCurrency,
  }) async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _AccountActivitySheet(
        item: item,
        onEdit: () {
          Navigator.pop(context);
          _showAccountFormSheet(
            context,
            ref,
            existing: item.account,
            defaultCurrency: defaultCurrency,
          );
        },
      ),
    );
  }
}

class _AccountActivitySheet extends ConsumerWidget {
  final AccountWithBalance item;
  final VoidCallback onEdit;

  const _AccountActivitySheet({required this.item, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final acc = item.account;
    final symbol = acc.currency.symbol(isArabic: l10n.isArabic);
    final isAmountsHidden = ref.watch(dashboardAmountsHiddenProvider);
    final activityAsync = ref.watch(accountActivityProvider(acc.id));
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 16;

    final balanceText = isAmountsHidden
        ? '••••'
        : item.currentBalance.toFormattedString(
            currencySymbol: symbol,
            includeCurrency: symbol.isNotEmpty,
          );

    return ConstrainedBox(
      key: ValueKey('account_activity_sheet_${acc.id}'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: context.primaryLightColor,
                  child: Icon(
                    AccountsScreen.iconForType(acc.type),
                    color: context.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        acc.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.titleStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '${AccountsScreen.labelForType(context, acc.type)} · $balanceText',
                          maxLines: 1,
                          style: context.amountStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color:
                                item.currentBalance.inMinorUnits < 0 &&
                                    !isAmountsHidden
                                ? context.overspentColor
                                : context.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: ValueKey('account_activity_edit_${acc.id}'),
                  tooltip: l10n.edit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: l10n.close,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: activityAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    l10n.noTransactionsFound,
                    style: context.bodyStyle(color: context.textSecondary),
                  ),
                ),
              ),
              data: (entries) {
                if (entries.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20, 28, 20, bottomPadding + 8),
                    child: Center(
                      child: Text(
                        l10n.noTransactionsFound,
                        style: context.bodyStyle(color: context.textSecondary),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(12, 8, 12, bottomPadding),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final entrySym = entry.currencyCode != null
                        ? AppCurrency.fromCode(
                            entry.currencyCode,
                          ).symbol(isArabic: l10n.isArabic)
                        : symbol;

                    final String title;
                    if (entry.isTransfer) {
                      final other = entry.counterpartyAccountName ?? '';
                      title = entry.isInflow
                          ? '$other → ${acc.name}'
                          : '${acc.name} → $other';
                    } else if (entry.note != null &&
                        entry.note!.trim().isNotEmpty) {
                      title = entry.note!.trim();
                    } else if (entry.categoryName != null &&
                        entry.categoryName!.isNotEmpty) {
                      title = l10n.localizedCategoryName(entry.categoryName);
                    } else {
                      title = entry.isInflow ? l10n.income : l10n.expense;
                    }

                    final dateStr = DateFormat('d MMM yyyy').format(entry.date);
                    final subtitle =
                        entry.isTransfer &&
                            entry.note != null &&
                            entry.note!.trim().isNotEmpty
                        ? '$dateStr · ${entry.note!.trim()}'
                        : (!entry.isTransfer &&
                                  entry.note != null &&
                                  entry.note!.trim().isNotEmpty &&
                                  entry.categoryName != null &&
                                  entry.categoryName!.isNotEmpty
                              ? '${l10n.localizedCategoryName(entry.categoryName)} · $dateStr'
                              : dateStr);

                    final amountStr = isAmountsHidden
                        ? '••••'
                        : '${entry.isInflow ? '+' : '-'}${entry.amount.toFormattedString(currencySymbol: entrySym, includeCurrency: entrySym.isNotEmpty)}';

                    final iconData = entry.isTransfer
                        ? Icons.swap_horiz_rounded
                        : (entry.isInflow
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded);
                    final badgeColor = entry.isTransfer
                        ? context.primaryColor
                        : (entry.isInflow
                              ? context.incomeColor
                              : context.expenseColor);
                    final badgeBg = entry.isTransfer
                        ? context.primaryLightColor
                        : (entry.isInflow
                              ? context.incomeLightColor
                              : context.expenseLightColor);

                    return ListTile(
                      dense: true,
                      onTap: entry.transaction == null
                          ? null
                          : () {
                              Navigator.pop(context);
                              AddEditTransactionDialog.show(
                                context,
                                transaction: entry.transaction,
                              );
                            },
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: badgeBg,
                        child: Icon(iconData, size: 15, color: badgeColor),
                      ),
                      title: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.bodyStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.captionStyle(
                          color: context.textSecondary,
                        ),
                      ),
                      trailing: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 118),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            amountStr,
                            maxLines: 1,
                            style: context.amountStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: isAmountsHidden ? 1.5 : 0,
                              color: isAmountsHidden
                                  ? context.textPrimary
                                  : (entry.isInflow
                                        ? context.incomeColor
                                        : context.textPrimary),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
