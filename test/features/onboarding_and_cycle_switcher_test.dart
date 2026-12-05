import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/date/budget_cycle_calculator.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/features/budgets/data/budget_cycle_repository.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/dashboard/presentation/dashboard_screen.dart';
import 'package:paydial/features/dashboard/presentation/widgets/balance_hero_card.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import 'package:paydial/main.dart';
import '../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  tearDown(() {
    Money.applyCurrency(AppCurrency.egp, isArabic: false);
  });

  testWidgets(
    'First-time onboarding lets user pick primary currency and persists it into Dashboard',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MoneyTrackerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Select English language
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Confirm & Continue'),
      );
      await tester.pumpAndSettle();

      // Step 2: Select Calendar Month + USD primary currency
      await tester.tap(find.text('Calendar Month'));
      await tester.pumpAndSettle();

      final usdChip = find.byKey(const ValueKey('onboarding_currency_USD'));
      await tester.ensureVisible(usdChip);
      await tester.pumpAndSettle();
      await tester.tap(usdChip);
      await tester.pumpAndSettle();

      final confirmBtn = find.widgetWithText(
        ElevatedButton,
        'Confirm & Continue',
      );
      await tester.ensureVisible(confirmBtn);
      await tester.pumpAndSettle();
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Skip the skippable first-time guide
      expect(find.byKey(const ValueKey('guide_skip_btn')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('guide_skip_btn')));
      await tester.pumpAndSettle();

      // Verify persisted in app_settings
      final savedCurrency = await (db.select(db.appSettingsTable)
            ..where((tbl) => tbl.key.equals(primaryCurrencyKey)))
          .getSingle();
      expect(savedCurrency.value, 'USD');

      // Dashboard Hero Card immediately reflects USD
      expect(find.text('of 0.00 USD'), findsOneWidget);
    },
  );

  testWidgets(
    'Inline Hero Card cycle switcher lets user glance at previous cycle and return to current cycle',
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
        defaultBudget: const Money.fromMinorUnits(100000), // 1,000.00
      );

      final now = DateTime.now();
      final lastMonthDate = DateTime(now.year, now.month - 1, 15);

      // Match the start day saved above (the repository defaults to 25),
      // otherwise these cycles disagree with the dashboard's on some dates.
      final cycleRepo = BudgetCycleRepository(
        db,
        calculator: const BudgetCycleCalculator(startDay: 1),
      );
      final prevCycle = await cycleRepo.getOrCreateCycleForDate(lastMonthDate);
      final currentCycle = await cycleRepo.getOrCreateCycleForDate(now);

      final txRepo = TransactionRepository(db);
      // Previous cycle: 400.00 spent
      await txRepo.addTransaction(
        type: TransactionType.expense,
        amount: const Money.fromMinorUnits(40000),
        categoryId: food.id,
        date: lastMonthDate,
        note: 'Last month groceries',
      );
      // Current cycle: 100.00 spent
      await txRepo.addTransaction(
        type: TransactionType.expense,
        amount: const Money.fromMinorUnits(10000),
        categoryId: food.id,
        date: now,
        note: 'This month groceries',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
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
              onNavigateToTransactions: () {},
              onNavigateToBudgets: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially showing current cycle with unified CycleSelectorBar pinned
      // ABOVE the Hero Card and NO redundant cycle range inside the Hero Card
      final switcherFinder = find.byKey(const ValueKey('cycle_selector_bar'));
      final heroFinder = find.byType(BalanceHeroCard);
      expect(switcherFinder, findsOneWidget);
      expect(
        tester.getTopLeft(switcherFinder).dy,
        lessThan(tester.getTopLeft(heroFinder).dy),
      );
      expect(
        find.descendant(
          of: switcherFinder,
          matching: find.text(currentCycle.formattedRange),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: heroFinder,
          matching: find.text(currentCycle.formattedRange),
        ),
        findsNothing,
      );
      expect(find.text('+900.00 EGP'), findsOneWidget);
      expect(find.text('Total Income'), findsNothing);
      expect(find.byKey(const ValueKey('cycle_selector_prev')), findsOneWidget);
      expect(find.byKey(const ValueKey('cycle_selector_next')), findsOneWidget);

      // Tap < arrow in switcher above card to glance at previous cycle
      await tester.tap(find.byKey(const ValueKey('cycle_selector_prev')));
      await tester.pumpAndSettle();

      // Now showing historical cycle summary
      expect(
        find.descendant(
          of: switcherFinder,
          matching: find.text(prevCycle.formattedRange),
        ),
        findsOneWidget,
      );
      expect(find.text('+600.00 EGP'), findsOneWidget);
      expect(find.text('400.00 EGP'), findsOneWidget);
      expect(find.text('AVG / DAY'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      // Tap > arrow to return to current cycle
      await tester.tap(find.byKey(const ValueKey('cycle_selector_next')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: switcherFinder,
          matching: find.text(currentCycle.formattedRange),
        ),
        findsOneWidget,
      );
      expect(find.text('+900.00 EGP'), findsOneWidget);
    },
  );
}
