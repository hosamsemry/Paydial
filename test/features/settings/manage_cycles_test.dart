import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/date/budget_cycle_calculator.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/features/accounts/data/account_repository.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/budgets/data/budget_cycle_repository.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/savings/data/savings_vault_repository.dart';
import 'package:paydial/features/settings/presentation/pages/budget_money_settings_page.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  Future<
    ({
      AppDatabase db,
      BudgetCycleRepository cycleRepo,
      TransactionRepository txRepo,
      AccountRepository accountRepo,
      SavingsVaultRepository vaultRepo,
      BudgetCycle currentCycle,
      BudgetCycle pastCycle,
      Category food,
    })
  >
  seedTwoCycles() async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.into(db.appSettingsTable).insert(
          AppSettingsTableCompanion.insert(
            key: 'budget_cycle_start_day',
            value: '1',
          ),
        );

    final catRepo = CategoryRepository(db);
    final food = await catRepo.createCategory(
      name: 'Food',
      type: CategoryType.expense,
      defaultBudget: const Money.fromMinorUnits(300000), // 3,000 EGP
    );
    final salary = await catRepo.createCategory(
      name: 'Salary',
      type: CategoryType.income,
      defaultBudget: const Money.fromMinorUnits(1500000),
    );

    final accountRepo = AccountRepository(db);
    final cash = await accountRepo.createAccount(
      name: 'Cash',
      type: AccountType.cash,
      openingBalance: const Money.fromMinorUnits(500000),
      isDefault: true,
    );
    final bank = await accountRepo.createAccount(
      name: 'Bank',
      type: AccountType.bank,
      openingBalance: const Money.fromMinorUnits(1000000),
    );

    const calc = BudgetCycleCalculator(startDay: 1);
    final cycleRepo = BudgetCycleRepository(db, calculator: calc);
    final today = DateTime.now();
    final currentCycle = await cycleRepo.getOrCreateCycleForDate(today);
    final prevDay = currentCycle.startDate.subtract(const Duration(days: 5));
    final pastCycle = await cycleRepo.getOrCreateCycleForDate(prevDay);

    final txRepo = TransactionRepository(db);
    final vaultRepo = SavingsVaultRepository(db);

    // Populate past cycle: 2 transactions, 1 transfer, 1 skipped bill occurrence,
    // 1 savings sweep, 1 notification event, and custom budget override.
    await txRepo.addTransaction(
      type: TransactionType.income,
      amount: const Money.fromMinorUnits(1000000),
      categoryId: salary.id,
      accountId: bank.id,
      date: pastCycle.startDate.add(const Duration(days: 1)),
      note: 'Past salary',
    );
    await txRepo.addTransaction(
      type: TransactionType.expense,
      amount: const Money.fromMinorUnits(40000),
      categoryId: food.id,
      accountId: cash.id,
      date: pastCycle.startDate.add(const Duration(days: 2)),
      note: 'Past lunch',
    );
    await accountRepo.recordTransfer(
      fromAccountId: bank.id,
      toAccountId: cash.id,
      amount: const Money.fromMinorUnits(50000),
      date: pastCycle.startDate.add(const Duration(days: 3)),
      note: 'ATM withdrawal',
    );

    final nowIso = DateTime.now().toIso8601String();
    await db.into(db.recurringBillsTable).insert(
          RecurringBillsTableCompanion.insert(
            id: 'bill-1',
            title: 'Internet',
            type: 'expense',
            amountMinor: 35000,
            categoryId: Value(food.id),
            frequency: 'monthly',
            anchorDate: BudgetCycleCalculator.formatDate(
              pastCycle.startDate.add(const Duration(days: 4)),
            ),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        );
    await db.into(db.billOccurrencesTable).insert(
          BillOccurrencesTableCompanion.insert(
            id: 'occ-past',
            billId: 'bill-1',
            dueDate: BudgetCycleCalculator.formatDate(
              pastCycle.startDate.add(const Duration(days: 4)),
            ),
            status: 'skipped',
            createdAt: nowIso,
          ),
        );
    await vaultRepo.sweepSurplus(
      cycleId: pastCycle.id,
      amount: const Money.fromMinorUnits(100000),
      allocation: {null: const Money.fromMinorUnits(100000)},
    );
    await db.into(db.notificationEventsTable).insert(
          NotificationEventsTableCompanion.insert(
            id: 'notif-past',
            cycleId: pastCycle.id,
            categoryId: food.id,
            eventType: 'reached_80_percent',
            createdAt: nowIso,
          ),
        );
    await cycleRepo.updateCategoryBudget(
      cycleId: pastCycle.id,
      categoryId: food.id,
      budgetAmount: const Money.fromMinorUnits(450000),
    );

    // Populate current cycle: 1 transaction + custom budget override.
    await txRepo.addTransaction(
      type: TransactionType.expense,
      amount: const Money.fromMinorUnits(25000),
      categoryId: food.id,
      accountId: cash.id,
      date: currentCycle.startDate,
      note: 'Current coffee',
    );
    await cycleRepo.updateCategoryBudget(
      cycleId: currentCycle.id,
      categoryId: food.id,
      budgetAmount: const Money.fromMinorUnits(600000), // overridden from 3,000
    );

    return (
      db: db,
      cycleRepo: cycleRepo,
      txRepo: txRepo,
      accountRepo: accountRepo,
      vaultRepo: vaultRepo,
      currentCycle: currentCycle,
      pastCycle: pastCycle,
      food: food,
    );
  }

  test(
    'deleteCycleData removes past cycle completely without affecting current cycle',
    () async {
      final env = await seedTwoCycles();
      addTearDown(env.db.close);

      final counts = await env.cycleRepo.getCycleDataCounts(env.pastCycle);
      expect(counts.transactionsCount, 2);
      expect(counts.transfersCount, 1);
      expect(counts.billOccurrencesCount, 1);
      expect(counts.savingsSweepsCount, 1);
      expect(counts.totalIncome, const Money.fromMinorUnits(1000000));
      expect(counts.totalExpenses, const Money.fromMinorUnits(40000));

      await env.cycleRepo.deleteCycleData(env.pastCycle, keepCycleShell: false);

      // Past cycle row and all related records are gone.
      final remainingCycles = await env.cycleRepo.getAllCycles();
      expect(remainingCycles.map((c) => c.id), [env.currentCycle.id]);
      expect(
        await env.txRepo.getTransactionsForCycle(env.pastCycle),
        isEmpty,
      );
      expect(await env.accountRepo.getRecentTransfers(), isEmpty);
      expect(
        await env.db.select(env.db.billOccurrencesTable).get(),
        isEmpty,
      );
      expect(
        await env.db.select(env.db.savingsMovementsTable).get(),
        isEmpty,
      );
      expect(await env.vaultRepo.isCycleSwept(env.pastCycle.id), isFalse);
      expect(
        await env.db.select(env.db.notificationEventsTable).get(),
        isEmpty,
      );

      // Current cycle data remains intact.
      final currentTxs = await env.txRepo.getTransactionsForCycle(
        env.currentCycle,
      );
      expect(currentTxs, hasLength(1));
      final currentBudgets = await env.cycleRepo.getCycleBudgets(
        env.currentCycle.id,
      );
      expect(currentBudgets[env.food.id], const Money.fromMinorUnits(600000));
    },
  );

  test(
    'deleteCycleData with keepCycleShell=true clears current cycle and resets budgets to defaults',
    () async {
      final env = await seedTwoCycles();
      addTearDown(env.db.close);

      await env.cycleRepo.deleteCycleData(
        env.currentCycle,
        keepCycleShell: true,
      );

      // Cycle row still exists, transactions cleared, Food budget reset to default 3,000 EGP.
      final remainingCycles = await env.cycleRepo.getAllCycles();
      expect(
        remainingCycles.map((c) => c.id),
        contains(env.currentCycle.id),
      );
      expect(
        await env.txRepo.getTransactionsForCycle(env.currentCycle),
        isEmpty,
      );
      final budgets = await env.cycleRepo.getCycleBudgets(env.currentCycle.id);
      expect(budgets[env.food.id], const Money.fromMinorUnits(300000));

      // Past cycle untouched.
      final pastTxs = await env.txRepo.getTransactionsForCycle(env.pastCycle);
      expect(pastTxs, hasLength(2));
    },
  );

  testWidgets(
    'Budget & Money settings opens Manage Cycles and deletes past cycle / clears current cycle',
    (tester) async {
      final env = await seedTwoCycles();
      addTearDown(env.db.close);

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(env.db)],
      );
      addTearDown(container.dispose);

      // Pre-select the past cycle to confirm deletion clears stale selection.
      container.read(selectedCycleProvider.notifier).select(env.pastCycle);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const BudgetMoneySettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Manage Cycles from Budget & Money settings
      final tile = find.byKey(const ValueKey('manage_cycles_settings_tile'));
      expect(tile, findsOneWidget);
      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(find.text('Manage Cycles'), findsOneWidget);
      expect(
        find.byKey(ValueKey('manage_cycle_card_${env.currentCycle.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('manage_cycle_card_${env.pastCycle.id}')),
        findsOneWidget,
      );
      // Income & Expenses totals are shown on the cycle card before deleting.
      expect(find.text('10,000.00 EGP'), findsOneWidget);
      expect(find.text('400.00 EGP'), findsOneWidget);

      // Tap Delete on past cycle -> shows confirmation dialog
      await tester.tap(
        find.byKey(ValueKey('remove_cycle_button_${env.pastCycle.id}')),
      );
      await tester.pumpAndSettle();

      // Confirmation dialog asks if user is sure and shows breakdown
      expect(find.text('Delete cycle?'), findsOneWidget);
      expect(find.textContaining('Are you sure you want to delete'), findsOneWidget);
      expect(find.text('2 transactions'), findsOneWidget);
      expect(find.text('1 transfer'), findsOneWidget);
      expect(find.text('1 savings sweep'), findsOneWidget);

      // Canceling keeps the cycle untouched
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey('manage_cycle_card_${env.pastCycle.id}')),
        findsOneWidget,
      );
      // Income & Expenses totals are shown on the cycle card before deleting.
      expect(find.text('10,000.00 EGP'), findsOneWidget);
      expect(find.text('400.00 EGP'), findsOneWidget);

      // Tap Delete again and confirm
      await tester.tap(
        find.byKey(ValueKey('remove_cycle_button_${env.pastCycle.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm_remove_cycle_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(ValueKey('manage_cycle_card_${env.pastCycle.id}')),
        findsNothing,
      );
      expect(container.read(selectedCycleProvider), isNull);

      // Tap Clear data on current cycle
      await tester.tap(
        find.byKey(ValueKey('remove_cycle_button_${env.currentCycle.id}')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Clear current cycle?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm_remove_cycle_button')));
      await tester.pumpAndSettle();

      // Current cycle stays listed, now showing no activity
      expect(
        find.byKey(ValueKey('manage_cycle_card_${env.currentCycle.id}')),
        findsOneWidget,
      );
      expect(find.text('No activity recorded'), findsOneWidget);
    },
  );
}
