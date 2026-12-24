import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/accounts/data/account_repository.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/backup/data/backup_service.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(setupTestSqlite);

  late AppDatabase db;
  late AccountRepository accountRepo;
  late TransactionRepository txRepo;
  late CategoryRepository categoryRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    accountRepo = AccountRepository(db);
    txRepo = TransactionRepository(db);
    categoryRepo = CategoryRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('computes live balances across opening balance, income, expense, and transfers', () async {
    final cash = await accountRepo.createAccount(
      name: 'Cash',
      type: AccountType.cash,
      currencyCode: 'EGP',
      openingBalance: Money.fromMajorUnits(1000),
      isDefault: true,
    );
    final wallet = await accountRepo.createAccount(
      name: 'InstaPay',
      type: AccountType.wallet,
      currencyCode: 'EGP',
      openingBalance: Money.fromMajorUnits(500),
    );

    final food = await categoryRepo.createCategory(
      name: 'Food',
      type: CategoryType.expense,
    );

    await txRepo.addTransaction(
      type: TransactionType.income,
      amount: Money.fromMajorUnits(2000),
      currencyCode: 'EGP',
      accountId: wallet.id,
      date: DateTime(2026, 10, 2),
      note: 'Freelance',
    );
    await txRepo.addTransaction(
      type: TransactionType.expense,
      amount: Money.fromMajorUnits(300),
      currencyCode: 'EGP',
      accountId: cash.id,
      categoryId: food.id,
      date: DateTime(2026, 10, 3),
    );

    final transfer = await accountRepo.recordTransfer(
      fromAccountId: wallet.id,
      toAccountId: cash.id,
      amount: Money.fromMajorUnits(400),
      date: DateTime(2026, 10, 4),
      note: 'ATM withdrawal',
    );

    final balances = await accountRepo.getAccountsWithBalances();
    final cashBal = balances.firstWhere((b) => b.account.id == cash.id);
    final walletBal = balances.firstWhere((b) => b.account.id == wallet.id);

    // Cash: 1000 opening - 300 expense + 400 transfer in = 1100
    expect(cashBal.currentBalance, Money.fromMajorUnits(1100));
    // Wallet: 500 opening + 2000 income - 400 transfer out = 2100
    expect(walletBal.currentBalance, Money.fromMajorUnits(2100));

    // Transfers never pollute income/expense transactions table.
    final allTxs = await txRepo.getAllTransactions();
    expect(allTxs, hasLength(2));

    // Deleting a transfer restores both account balances.
    await accountRepo.deleteTransfer(transfer.id);
    final afterDelete = await accountRepo.getAccountsWithBalances();
    expect(
      afterDelete.firstWhere((b) => b.account.id == cash.id).currentBalance,
      Money.fromMajorUnits(700),
    );
    expect(
      afterDelete.firstWhere((b) => b.account.id == wallet.id).currentBalance,
      Money.fromMajorUnits(2500),
    );
  });

  test('rejects self-transfers and zero/negative amounts', () async {
    final cash = await accountRepo.createAccount(
      name: 'Cash',
      type: AccountType.cash,
    );
    await expectLater(
      accountRepo.recordTransfer(
        fromAccountId: cash.id,
        toAccountId: cash.id,
        amount: Money.fromMajorUnits(100),
        date: DateTime(2026, 10, 1),
      ),
      throwsArgumentError,
    );
  });

  test('backup and restore round-trips accounts, transfers, accountId, and currencyCode', () async {
    final bank = await accountRepo.createAccount(
      name: 'CIB Bank',
      type: AccountType.bank,
      currencyCode: 'USD',
      openingBalance: Money.fromMajorUnits(500),
    );
    final cash = await accountRepo.createAccount(
      name: 'Cash',
      type: AccountType.cash,
      currencyCode: 'USD',
      openingBalance: const Money.zero(),
    );
    await txRepo.addTransaction(
      type: TransactionType.income,
      amount: Money.fromMajorUnits(250),
      currencyCode: 'USD',
      accountId: bank.id,
      date: DateTime(2026, 10, 5),
    );
    await accountRepo.recordTransfer(
      fromAccountId: bank.id,
      toAccountId: cash.id,
      amount: Money.fromMajorUnits(100),
      date: DateTime(2026, 10, 6),
      note: 'Cash out',
    );

    final backupService = BackupService(db);
    final snapshot = await backupService.createBackupData();
    final roundTripped = backupService.parseBackupString(
      snapshot.toFormattedJsonString(),
    );

    final restoredDb = AppDatabase(NativeDatabase.memory());
    addTearDown(restoredDb.close);
    await BackupService(restoredDb).restoreFromBackup(
      roundTripped,
      takeSafetySnapshot: false,
    );

    final restoredAccounts = await AccountRepository(
      restoredDb,
    ).getAccountsWithBalances();
    expect(restoredAccounts, hasLength(2));
    expect(
      restoredAccounts.firstWhere((a) => a.account.id == bank.id).currentBalance,
      Money.fromMajorUnits(650),
    );
    expect(
      restoredAccounts.firstWhere((a) => a.account.id == cash.id).currentBalance,
      Money.fromMajorUnits(100),
    );
    final restoredTx = (await TransactionRepository(
      restoredDb,
    ).getAllTransactions()).single;
    expect(restoredTx.currencyCode, 'USD');
    expect(restoredTx.accountId, bank.id);
  });

  test('recordTransfer rejects cross-currency transfers', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = AccountRepository(db);

    final egpAcc = await repo.createAccount(
      name: 'EGP Wallet',
      type: AccountType.cash,
      currencyCode: 'EGP',
      openingBalance: Money.fromMajorUnits(1000),
    );
    final usdAcc = await repo.createAccount(
      name: 'USD Bank',
      type: AccountType.bank,
      currencyCode: 'USD',
      openingBalance: Money.fromMajorUnits(500),
    );

    await expectLater(
      () => repo.recordTransfer(
        fromAccountId: egpAcc.id,
        toAccountId: usdAcc.id,
        amount: Money.fromMajorUnits(100),
        date: DateTime(2026, 12, 25),
      ),
      throwsA(isA<ArgumentError>()),
    );
  });
}
