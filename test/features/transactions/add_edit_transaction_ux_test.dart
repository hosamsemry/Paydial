import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/features/budgets/data/budget_cycle_repository.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(() => setupTestSqlite());

  Future<(AppDatabase, ProviderContainer)> setupSeeded() async {
    final db = AppDatabase(NativeDatabase.memory());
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
    await catRepo.createCategory(
      name: 'Groceries',
      type: CategoryType.expense,
      defaultBudget: Money.fromMajorUnits(1000),
    );
    await BudgetCycleRepository(db).getOrCreateCycleForDate(DateTime.now());
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    return (db, container);
  }

  Widget buildHost(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => AddEditTransactionDialog.show(ctx),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('live math preview, operator strip, envelope cue, and 1-tap Yesterday pill work end to end', (tester) async {
    final (db, container) = await setupSeeded();
    addTearDown(container.dispose);
    addTearDown(db.close);

    await tester.pumpWidget(buildHost(container));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // 1. Type "45", tap '+' operator pill, type "30" -> shows live preview "= 75"
    final amountField = find.byType(TextField).first;
    await tester.enterText(amountField, '45');
    await tester.pump();
    expect(find.byKey(const ValueKey('amount_math_preview')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('math_op_+')));
    await tester.pump();
    final ctrl = tester.widget<TextField>(amountField).controller!;
    expect(ctrl.text, '45+');

    await tester.enterText(amountField, '45+30');
    await tester.pump();
    expect(find.byKey(const ValueKey('amount_math_preview')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('amount_math_preview')),
        matching: find.textContaining('75'),
      ),
      findsOneWidget,
    );

    // 2. Select Groceries -> shows inline remaining envelope cue (1,000 left)
    await tester.tap(find.widgetWithText(ChoiceChip, 'Groceries'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tx_envelope_cue')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tx_envelope_cue')),
        matching: find.textContaining('1,000'),
      ),
      findsOneWidget,
    );

    // 3. Tap Yesterday 1-tap date pill
    final yesterdayBtn = find.byKey(const ValueKey('tx_date_yesterday'));
    await tester.ensureVisible(yesterdayBtn);
    await tester.tap(yesterdayBtn);
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final expectedYesterday = DateTime(now.year, now.month, now.day - 1);
    expect(
      find.text(DateFormat('EEEE, d MMMM yyyy').format(expectedYesterday)),
      findsOneWidget,
    );

    // 4. Save -> evaluates 45+30 = 75 and stores with yesterday's date
    final saveBtn = find.widgetWithText(ElevatedButton, 'Save Transaction');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    final txs = await TransactionRepository(db).getAllTransactions();
    expect(txs, hasLength(1));
    expect(txs.first.amount, Money.fromMajorUnits(75));
    expect(txs.first.date.year, expectedYesterday.year);
    expect(txs.first.date.month, expectedYesterday.month);
    expect(txs.first.date.day, expectedYesterday.day);
  });

  testWidgets('quick-add category chip opens bottom sheet instead of AlertDialog', (tester) async {
    final (db, container) = await setupSeeded();
    addTearDown(container.dispose);
    addTearDown(db.close);

    await tester.pumpWidget(buildHost(container));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, 'New'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(const ValueKey('add_category_sheet')), findsOneWidget);

    final fields = find.descendant(
      of: find.byKey(const ValueKey('add_category_sheet')),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Coffee');
    await tester.enterText(fields.at(1), '300');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'Coffee'), findsOneWidget);
    final coffeeChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Coffee'),
    );
    expect(coffeeChip.selected, isTrue);
  });

  testWidgets('tapping income category auto-fills default amount and shows hint', (tester) async {
    final (db, container) = await setupSeeded();
    addTearDown(container.dispose);
    addTearDown(db.close);

    final catRepo = CategoryRepository(db);
    await catRepo.createCategory(
      name: 'Salary',
      type: CategoryType.income,
      defaultBudget: Money.fromMajorUnits(15000),
    );
    await catRepo.createCategory(
      name: 'Bonus',
      type: CategoryType.income,
      defaultBudget: Money.fromMajorUnits(2000),
    );

    await tester.pumpWidget(buildHost(container));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Switch to Income
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();

    // Tap Salary -> auto-fills 15,000 and shows hint
    await tester.tap(find.widgetWithText(ChoiceChip, 'Salary'));
    await tester.pumpAndSettle();

    final amountField = tester.widget<TextField>(find.byType(TextField).first);
    expect(amountField.controller!.text, '15,000.00');
    expect(find.byKey(const ValueKey('amount_autofill_hint')), findsOneWidget);
    expect(find.text('Auto-filled from Salary · tap to edit'), findsOneWidget);

    // Switching to another income source while untouched updates the auto-fill
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bonus'));
    await tester.pumpAndSettle();
    expect(amountField.controller!.text, '2,000.00');
    expect(find.text('Auto-filled from Bonus · tap to edit'), findsOneWidget);

    // Manually editing clears the hint and prevents overwriting on later taps
    await tester.enterText(find.byType(TextField).first, '2500');
    await tester.pump();
    expect(find.byKey(const ValueKey('amount_autofill_hint')), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Salary'));
    await tester.pumpAndSettle();
    expect(amountField.controller!.text, '2500');
    expect(find.byKey(const ValueKey('amount_autofill_hint')), findsNothing);
  });
}
