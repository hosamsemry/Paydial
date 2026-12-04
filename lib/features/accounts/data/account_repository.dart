import 'package:drift/drift.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/date/budget_cycle_calculator.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:uuid/uuid.dart';

class AccountRepository {
  final AppDatabase db;
  final Uuid _uuid;

  AccountRepository(this.db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  Account _mapAccount(AccountEntry entry) => Account(
    id: entry.id,
    name: entry.name,
    type: AccountType.fromString(entry.type),
    currencyCode: entry.currencyCode,
    openingBalance: Money.fromMinorUnits(entry.openingBalanceMinor),
    icon: entry.icon,
    isDefault: entry.isDefault,
    isArchived: entry.isArchived,
    createdAt: DateTime.parse(entry.createdAt),
    updatedAt: DateTime.parse(entry.updatedAt),
  );

  Future<List<Account>> getAccounts({bool includeArchived = false}) async {
    final query = db.select(db.accountsTable)
      ..orderBy([
        (t) => OrderingTerm.desc(t.isDefault),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    final rows = await query.get();
    return rows.map(_mapAccount).toList();
  }

  Future<Account?> getAccountById(String id) async {
    final row = await (db.select(
      db.accountsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapAccount(row);
  }

  Future<Account> createAccount({
    required String name,
    required AccountType type,
    String currencyCode = 'EGP',
    Money openingBalance = const Money.zero(),
    String? icon,
    bool isDefault = false,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Account name cannot be empty');
    }

    final id = _uuid.v4();
    final now = DateTime.now().toIso8601String();

    await db.transaction(() async {
      if (isDefault) {
        await (db.update(db.accountsTable)..where((t) => t.isDefault.equals(true)))
            .write(const AccountsTableCompanion(isDefault: Value(false)));
      }
      await db.into(db.accountsTable).insert(
        AccountsTableCompanion.insert(
          id: id,
          name: trimmed,
          type: type.toDbString(),
          currencyCode: Value(currencyCode),
          openingBalanceMinor: Value(openingBalance.inMinorUnits),
          icon: Value(icon),
          isDefault: Value(isDefault),
          createdAt: now,
          updatedAt: now,
        ),
      );
    });

    return (await getAccountById(id))!;
  }

  Future<Account> updateAccount({
    required String id,
    String? name,
    AccountType? type,
    String? currencyCode,
    Money? openingBalance,
    bool? isDefault,
    bool? isArchived,
  }) async {
    final existing = await getAccountById(id);
    if (existing == null) {
      throw StateError('Account "$id" not found');
    }
    final targetName = name != null ? name.trim() : existing.name;
    if (targetName.isEmpty) {
      throw ArgumentError('Account name cannot be empty');
    }

    final now = DateTime.now().toIso8601String();
    await db.transaction(() async {
      if (isDefault == true) {
        await (db.update(db.accountsTable)..where((t) => t.isDefault.equals(true)))
            .write(const AccountsTableCompanion(isDefault: Value(false)));
      }
      await (db.update(db.accountsTable)..where((t) => t.id.equals(id))).write(
        AccountsTableCompanion(
          name: Value(targetName),
          type: Value((type ?? existing.type).toDbString()),
          currencyCode: Value(currencyCode ?? existing.currencyCode),
          openingBalanceMinor: Value(
            (openingBalance ?? existing.openingBalance).inMinorUnits,
          ),
          isDefault: Value(isDefault ?? existing.isDefault),
          isArchived: Value(isArchived ?? existing.isArchived),
          updatedAt: Value(now),
        ),
      );
    });

    return (await getAccountById(id))!;
  }

  Future<void> archiveAccount(String id) async {
    await (db.update(db.accountsTable)..where((t) => t.id.equals(id))).write(
      AccountsTableCompanion(
        isArchived: const Value(true),
        isDefault: const Value(false),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// Computes live balances across opening balance, linked transactions, and
  /// account-to-account transfers (which do not affect income/expense budgets).
  Future<List<AccountWithBalance>> getAccountsWithBalances({
    bool includeArchived = false,
  }) async {
    final accounts = await getAccounts(includeArchived: includeArchived);
    if (accounts.isEmpty) return const [];

    final inflowByAccount = <String, int>{};
    final outflowByAccount = <String, int>{};

    final txs = await (db.select(
      db.transactionsTable,
    )..where((t) => t.accountId.isNotNull())).get();
    for (final tx in txs) {
      final accId = tx.accountId;
      if (accId == null) continue;
      if (tx.type == 'income') {
        inflowByAccount[accId] = (inflowByAccount[accId] ?? 0) + tx.amountMinor;
      } else {
        outflowByAccount[accId] =
            (outflowByAccount[accId] ?? 0) + tx.amountMinor;
      }
    }

    final transfers = await db.select(db.accountTransfersTable).get();
    for (final tr in transfers) {
      outflowByAccount[tr.fromAccountId] =
          (outflowByAccount[tr.fromAccountId] ?? 0) + tr.amountMinor;
      inflowByAccount[tr.toAccountId] =
          (inflowByAccount[tr.toAccountId] ?? 0) + tr.amountMinor;
    }

    return accounts.map((acc) {
      final inflow = inflowByAccount[acc.id] ?? 0;
      final outflow = outflowByAccount[acc.id] ?? 0;
      final balanceMinor = acc.openingBalance.inMinorUnits + inflow - outflow;
      return AccountWithBalance(
        account: acc,
        currentBalance: Money.fromMinorUnits(balanceMinor),
        totalInflow: Money.fromMinorUnits(inflow),
        totalOutflow: Money.fromMinorUnits(outflow),
      );
    }).toList();
  }

  Future<AccountTransfer> recordTransfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    String? currencyCode,
    required DateTime date,
    String? note,
  }) async {
    if (fromAccountId == toAccountId) {
      throw ArgumentError('Cannot transfer to the same account');
    }
    if (amount.inMinorUnits <= 0) {
      throw ArgumentError('Transfer amount must be greater than zero');
    }

    final fromAcc = await getAccountById(fromAccountId);
    final toAcc = await getAccountById(toAccountId);
    if (fromAcc == null || toAcc == null) {
      throw StateError('Both source and destination accounts must exist');
    }

    final id = _uuid.v4();
    final now = DateTime.now();
    final nowIso = now.toIso8601String();
    final resolvedCurrency = currencyCode ?? fromAcc.currencyCode;
    final cleanNote = note?.trim().isEmpty == true ? null : note?.trim();

    await db.into(db.accountTransfersTable).insert(
      AccountTransfersTableCompanion.insert(
        id: id,
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amountMinor: amount.inMinorUnits,
        currencyCode: Value(resolvedCurrency),
        transferDate: BudgetCycleCalculator.formatDate(date),
        note: Value(cleanNote),
        createdAt: nowIso,
        updatedAt: nowIso,
      ),
    );

    return AccountTransfer(
      id: id,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      fromAccountName: fromAcc.name,
      toAccountName: toAcc.name,
      amount: amount,
      currencyCode: resolvedCurrency,
      date: date,
      note: cleanNote,
      createdAt: now,
    );
  }

  Future<List<AccountTransfer>> getRecentTransfers({int limit = 25}) async {
    final rows =
        await (db.select(db.accountTransfersTable)
              ..orderBy([
                (t) => OrderingTerm.desc(t.transferDate),
                (t) => OrderingTerm.desc(t.createdAt),
              ])
              ..limit(limit))
            .get();
    if (rows.isEmpty) return const [];

    final allAccounts = await getAccounts(includeArchived: true);
    final nameById = {for (final a in allAccounts) a.id: a.name};

    return rows.map((r) {
      return AccountTransfer(
        id: r.id,
        fromAccountId: r.fromAccountId,
        toAccountId: r.toAccountId,
        fromAccountName: nameById[r.fromAccountId] ?? '',
        toAccountName: nameById[r.toAccountId] ?? '',
        amount: Money.fromMinorUnits(r.amountMinor),
        currencyCode: r.currencyCode,
        date: BudgetCycleCalculator.parseDate(r.transferDate),
        note: r.note,
        createdAt: DateTime.parse(r.createdAt),
      );
    }).toList();
  }

  Future<void> deleteTransfer(String id) async {
    await (db.delete(
      db.accountTransfersTable,
    )..where((t) => t.id.equals(id))).go();
  }
}
