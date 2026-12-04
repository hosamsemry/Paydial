import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/database/app_database.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/core/providers/transaction_providers.dart';
import 'package:money_tracker/features/bills/data/recurring_bill_repository.dart';
import 'package:money_tracker/features/bills/domain/recurring_bill.dart';
import 'package:money_tracker/features/budgets/data/budget_cycle_repository.dart';
import 'package:money_tracker/features/categories/data/category_repository.dart';
import 'package:money_tracker/features/categories/domain/category.dart';
import 'package:money_tracker/features/dashboard/presentation/dashboard_screen.dart';
import 'package:money_tracker/features/dashboard/presentation/widgets/near_limit_alert_card.dart';
import 'package:money_tracker/features/dashboard/presentation/widgets/overspent_alert_card.dart';
import 'package:money_tracker/features/transactions/data/transaction_repository.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';
import 'package:money_tracker/features/transactions/presentation/add_edit_transaction_dialog.dart';
import '../../../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  testWidgets(
    'OverspentAlertCard opens interactive breakdown sheet and recent transactions open edit sheet on tap',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.into(db.appSettingsTable).insert(
            AppSettingsTableCompanion.insert(key: 'app_language', value: 'en'),
          );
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
        defaultBudget: const Money.fromMinorUnits(100000), // 1,000
      );

      final cycleRepo = BudgetCycleRepository(db);
      await cycleRepo.getOrCreateCycleForDate(DateTime.now());

      // Spend 1,250 against 1,000 budget -> overspent by 250
      final txRepo = TransactionRepository(db);
      await txRepo.addTransaction(
        type: TransactionType.expense,
        amount: const Money.fromMinorUnits(125000),
        categoryId: food.id,
        date: DateTime.now(),
        note: 'Big Grocery Haul',
      );

      var navigatedToTransactions = false;
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: DashboardScreen(
              onNavigateToTransactions: () => navigatedToTransactions = true,
              onNavigateToBudgets: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. OverspentAlertCard renders with category name and opens breakdown sheet on tap
      final overspentFinder = find.byType(OverspentAlertCard);
      expect(overspentFinder, findsOneWidget);
      await tester.ensureVisible(overspentFinder);
      await tester.pumpAndSettle();
      await tester.tap(overspentFinder);
      await tester.pumpAndSettle();

      expect(find.text('Overspent Categories'), findsOneWidget);
      expect(find.text('250.00 Over'), findsOneWidget);

      await tester.tap(find.text('View Transactions'));
      await tester.pumpAndSettle();
      expect(navigatedToTransactions, isTrue);
      expect(container.read(categoryFilterProvider), food.id);

      // 2. Scroll to Category Budget Progress row and tap -> filters transactions by category
      navigatedToTransactions = false;
      container.read(categoryFilterProvider.notifier).set(null);
      final budgetRow = find.byKey(ValueKey('dashboard_budget_row_${food.id}'));
      await tester.scrollUntilVisible(
        budgetRow,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(budgetRow);
      await tester.pumpAndSettle();
      expect(navigatedToTransactions, isTrue);
      expect(container.read(categoryFilterProvider), food.id);

      // 3. Scroll to Recent Transactions: note is shown in subtitle, tap opens edit sheet
      await tester.scrollUntilVisible(
        find.text('-1,250.00'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Big Grocery Haul'), findsOneWidget);
      await tester.tap(find.text('-1,250.00'));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditTransactionDialog), findsOneWidget);
      expect(find.text('Edit Transaction'), findsOneWidget);
    },
  );

  testWidgets(
    'Dashboard hides Rent and bill-linked categories from over-budget and near-limit alert cards',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.into(db.appSettingsTable).insert(
            AppSettingsTableCompanion.insert(key: 'app_language', value: 'en'),
          );
      await db.into(db.appSettingsTable).insert(
            AppSettingsTableCompanion.insert(
              key: 'budget_cycle_start_day',
              value: '1',
            ),
          );

      final catRepo = CategoryRepository(db);
      final rent = await catRepo.createCategory(
        name: 'Rent',
        type: CategoryType.expense,
        defaultBudget: Money.fromMajorUnits(5000),
      );
      final club = await catRepo.createCategory(
        name: 'Club',
        type: CategoryType.expense,
        defaultBudget: Money.fromMajorUnits(1000),
      );

      final billRepo = RecurringBillRepository(db);
      await billRepo.createBill(
        title: 'Club Membership',
        type: TransactionType.expense,
        categoryId: club.id,
        amount: Money.fromMajorUnits(850),
        isVariable: false,
        frequency: BillFrequency.monthly,
        anchorDate: DateTime.now(),
      );

      final cycleRepo = BudgetCycleRepository(db);
      await cycleRepo.getOrCreateCycleForDate(DateTime.now());

      final txRepo = TransactionRepository(db);
      // Rent reaches 100% of its budget
      await txRepo.addTransaction(
        type: TransactionType.expense,
        amount: Money.fromMajorUnits(5000),
        categoryId: rent.id,
        date: DateTime.now(),
        note: 'Monthly rent',
      );
      // Bill-linked custom category reaches 85% (near limit)
      await txRepo.addTransaction(
        type: TransactionType.expense,
        amount: Money.fromMajorUnits(850),
        categoryId: club.id,
        date: DateTime.now(),
        note: 'Club bill',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: DashboardScreen(
              onNavigateToTransactions: () {},
              onNavigateToBudgets: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OverspentAlertCard), findsNothing);
      expect(find.byType(NearLimitAlertCard), findsNothing);
    },
  );
}
