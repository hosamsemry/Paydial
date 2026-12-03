import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/transaction_providers.dart';
import 'package:money_tracker/features/categories/domain/category.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';
import 'package:money_tracker/features/transactions/presentation/transactions_screen.dart';
import 'package:money_tracker/features/transactions/presentation/widgets/transactions_filter_sheet.dart';

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const _locales = [Locale('en'), Locale('ar')];

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final cycle = BudgetCycle(
    id: 'active_cycle',
    startDate: DateTime(today.year, today.month, 1),
    endDate: DateTime(today.year, today.month + 1, 0),
  );

  final foodCat = Category(
    id: 'food',
    name: 'Food',
    type: CategoryType.expense,
    createdAt: today,
    updatedAt: today,
  );
  final salaryCat = Category(
    id: 'salary',
    name: 'Salary',
    type: CategoryType.income,
    createdAt: today,
    updatedAt: today,
  );

  final txSmall = TransactionModel(
    id: 'tx1',
    type: TransactionType.expense,
    amount: Money.fromMajorUnits(50),
    categoryId: 'food',
    categoryName: 'Food',
    note: 'Coffee',
    date: today,
    createdAt: today,
    updatedAt: today,
  );
  final txBig = TransactionModel(
    id: 'tx2',
    type: TransactionType.expense,
    amount: Money.fromMajorUnits(400),
    categoryId: 'food',
    categoryName: 'Food',
    note: 'Groceries',
    date: cycle.startDate,
    createdAt: cycle.startDate,
    updatedAt: cycle.startDate,
  );
  final txIncome = TransactionModel(
    id: 'tx3',
    type: TransactionType.income,
    amount: Money.fromMajorUnits(5000),
    categoryId: 'salary',
    categoryName: 'Salary',
    note: 'Paycheck',
    date: cycle.startDate,
    createdAt: cycle.startDate,
    updatedAt: cycle.startDate,
  );
  final allTxs = [txSmall, txBig, txIncome];

  group('sortTransactions', () {
    test('sorts by newest, oldest, highest amount, and lowest amount', () {
      expect(
        sortTransactions(allTxs, TransactionSortOrder.highestAmount)
            .map((t) => t.id)
            .toList(),
        ['tx3', 'tx2', 'tx1'],
      );
      expect(
        sortTransactions(allTxs, TransactionSortOrder.lowestAmount)
            .map((t) => t.id)
            .toList(),
        ['tx1', 'tx2', 'tx3'],
      );
      expect(
        sortTransactions([txBig, txSmall], TransactionSortOrder.newestFirst)
            .first
            .id,
        'tx1',
      );
      expect(
        sortTransactions([txSmall, txBig], TransactionSortOrder.oldestFirst)
            .first
            .id,
        'tx2',
      );
    });
  });

  group('TransactionsFilterSheet', () {
    testWidgets('updates live count dynamically and applies selected filters', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          categoriesProvider.overrideWith((ref) async => [foodCat, salaryCat]),
          rawCycleTransactionsProvider(cycle).overrideWith((ref) async => allTxs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('en'),
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => showTransactionsFilterSheet(
                    context,
                    activeCycle: cycle,
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Initially all 3 match.
      expect(find.text('Show 3 transactions'), findsOneWidget);

      // Select Expenses -> 2 match.
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();
      expect(find.text('Show 2 transactions'), findsOneWidget);

      // Select Highest amount sort and apply.
      await tester.ensureVisible(find.byKey(const ValueKey('filter_sort_highest')));
      await tester.tap(find.byKey(const ValueKey('filter_sort_highest')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('filter_sheet_apply_btn')));
      await tester.pumpAndSettle();

      expect(container.read(transactionTypeFilterProvider), TransactionType.expense);
      expect(
        container.read(transactionSortOrderProvider),
        TransactionSortOrder.highestAmount,
      );
    });
  });

  group('TransactionsScreen filter UX', () {
    testWidgets('shows active pills, live filtered summary, and clears filters in Arabic RTL', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          currentCycleProvider.overrideWith((ref) async => cycle),
          allCyclesProvider.overrideWith((ref) async => [cycle]),
          categoriesProvider.overrideWith((ref) async => [foodCat, salaryCat]),
          rawCycleTransactionsProvider(cycle).overrideWith((ref) async => allTxs),
          transactionsForCycleProvider(cycle).overrideWith((ref) async {
            final type = ref.watch(transactionTypeFilterProvider);
            final sort = ref.watch(transactionSortOrderProvider);
            final filtered = type == null
                ? allTxs
                : allTxs.where((t) => t.type == type).toList();
            return sortTransactions(filtered, sort);
          }),
        ],
      );
      addTearDown(container.dispose);

      // Activate Expense filter + Highest sort.
      container
          .read(transactionTypeFilterProvider.notifier)
          .set(TransactionType.expense);
      container
          .read(transactionSortOrderProvider.notifier)
          .set(TransactionSortOrder.highestAmount);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('ar'),
            home: const TransactionsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('active_filter_pills_bar')), findsOneWidget);
      expect(find.byKey(const ValueKey('filtered_summary_bar')), findsOneWidget);
      expect(find.text('معاملتين'), findsOneWidget);
      expect(find.textContaining('450'), findsOneWidget);

      // Tapping Clear All resets everything cleanly.
      await tester.tap(find.byKey(const ValueKey('active_pill_clear_all')));
      await tester.pumpAndSettle();

      expect(container.read(transactionTypeFilterProvider), isNull);
      expect(
        container.read(transactionSortOrderProvider),
        TransactionSortOrder.newestFirst,
      );
      expect(find.byKey(const ValueKey('active_filter_pills_bar')), findsNothing);
    });
  });
}
