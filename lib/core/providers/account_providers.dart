import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/features/accounts/data/account_repository.dart';
import 'package:paydial/features/accounts/domain/account.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(ref.watch(databaseProvider));
});

final activeAccountsProvider = FutureProvider<List<Account>>((ref) async {
  ref.watch(refreshTriggerProvider);
  return ref.watch(accountRepositoryProvider).getAccounts();
});

final accountsWithBalancesProvider = FutureProvider<List<AccountWithBalance>>((
  ref,
) async {
  ref.watch(refreshTriggerProvider);
  return ref.watch(accountRepositoryProvider).getAccountsWithBalances();
});

final recentTransfersProvider = FutureProvider<List<AccountTransfer>>((
  ref,
) async {
  ref.watch(refreshTriggerProvider);
  return ref.watch(accountRepositoryProvider).getRecentTransfers();
});

final accountActivityProvider =
    FutureProvider.family<List<AccountActivityItem>, String>((
      ref,
      accountId,
    ) async {
      ref.watch(refreshTriggerProvider);
      return ref
          .watch(accountRepositoryProvider)
          .getAccountActivity(accountId);
    });
