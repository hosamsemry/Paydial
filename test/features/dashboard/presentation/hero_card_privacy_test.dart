import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/features/budgets/data/budget_cycle_repository.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/dashboard/presentation/dashboard_screen.dart';
import 'package:paydial/features/dashboard/presentation/widgets/balance_hero_card.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/providers/bill_providers.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/core/providers/savings_providers.dart';
import 'package:paydial/features/bills/domain/recurring_bill.dart';
import 'package:paydial/features/bills/presentation/due_bills_card.dart';
import 'package:paydial/features/presets/data/preset_repository.dart';
import 'package:paydial/features/savings/presentation/cycle_closeout_card.dart';
import 'package:paydial/features/savings/presentation/savings_vault_card.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import '../../../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  Future<AppDatabase> createSeededDb() async {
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
    final food = await catRepo.createCategory(
      name: 'Food',
      type: CategoryType.expense,
      defaultBudget: const Money.fromMinorUnits(1000000), // 10,000 EGP
    );
    final salary = await catRepo.createCategory(
      name: 'Salary',
      type: CategoryType.income,
      defaultBudget: const Money.fromMinorUnits(2500000), // 25,000 EGP
    );

    final cycleRepo = BudgetCycleRepository(db);
    await cycleRepo.getOrCreateCycleForDate(DateTime.now());

    final txRepo = TransactionRepository(db);
    await txRepo.addTransaction(
      type: TransactionType.income,
      amount: const Money.fromMinorUnits(2500000), // 25,000 EGP income
      categoryId: salary.id,
      date: DateTime.now(),
      note: 'Monthly salary',
    );
    await txRepo.addTransaction(
      type: TransactionType.expense,
      amount: const Money.fromMinorUnits(123400), // 1,234 EGP spent today
      categoryId: food.id,
      date: DateTime.now(),
      note: 'Groceries',
    );

    return db;
  }

  testWidgets(
    'Tapping dashboard hero card masks all monetary numbers and tapping again reveals them',
    (tester) async {
      final db = await createSeededDb();
      addTearDown(db.close);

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

      final heroFinder = find.byType(BalanceHeroCard);
      expect(heroFinder, findsOneWidget);

      // Initially visible inside the hero card:
      // Remaining = +8,766 EGP, Total Budgeted = 10,000 EGP,
      // Today & Cycle Spent = 1,234 EGP (Total Income is intentionally omitted from Hero Card)
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('8,766')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('10,000')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('1,234')),
        findsNWidgets(2), // Today's spending + Cycle spent
      );
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('25,000')),
        findsNothing,
      );
      expect(
        find.descendant(
          of: heroFinder,
          matching: find.byIcon(Icons.visibility_outlined),
        ),
        findsOneWidget,
      );

      // Tapping the body of the hero card should NOT accidentally mask numbers.
      await tester.tap(find.textContaining('8,766'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('8,766')),
        findsOneWidget,
      );

      // Tap the dedicated eye toggle button to hide all money numbers
      final toggleBtn = find.byKey(const ValueKey('hero_privacy_toggle_btn'));
      expect(toggleBtn, findsOneWidget);
      await tester.tap(toggleBtn);
      await tester.pumpAndSettle();

      // None of the monetary figures should appear inside the hero card
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('8,766')),
        findsNothing,
      );
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('10,000')),
        findsNothing,
      );
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('1,234')),
        findsNothing,
      );
      // No EGP currency amounts remain inside the hero card
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('EGP')),
        findsNothing,
      );

      // Masked dots and visibility_off icon are displayed
      expect(
        find.descendant(of: heroFinder, matching: find.text('••••••')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('••••')),
        findsAtLeastNWidgets(4),
      );
      expect(
        find.descendant(
          of: heroFinder,
          matching: find.byIcon(Icons.visibility_off_rounded),
        ),
        findsOneWidget,
      );

      // Savings Vault balance is also masked
      final vaultFinder = find.byType(SavingsVaultCard);
      expect(
        find.descendant(of: vaultFinder, matching: find.text('••••••')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: vaultFinder, matching: find.textContaining('EGP')),
        findsNothing,
      );

      // Tap the eye toggle button again to reveal all numbers
      await tester.tap(toggleBtn);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('8,766')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: heroFinder, matching: find.textContaining('1,234')),
        findsNWidgets(2),
      );
    },
  );

  testWidgets(
    'Privacy mode also masks DueBillsCard, CycleCloseoutCard, and Quick Presets',
    (tester) async {
      final db = await createSeededDb();
      addTearDown(db.close);

      final presetRepo = PresetRepository(db);
      await presetRepo.createPreset(
        title: 'Coffee',
        type: TransactionType.expense,
        amount: const Money.fromMinorUnits(7500), // 75 EGP
      );

      final today = DateTime.now();
      final dueBill = BillDue(
        bill: RecurringBill(
          id: 'b1',
          title: 'Internet',
          type: TransactionType.expense,
          amount: const Money.fromMinorUnits(45000), // 450 EGP
          isVariable: false,
          frequency: BillFrequency.monthly,
          anchorDate: today,
          isActive: true,
          createdAt: today,
          updatedAt: today,
        ),
        dueDate: DateTime(today.year, today.month, today.day),
      );
      final prevCycle = BudgetCycle(
        id: 'prev',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 31),
      );
      final closeout = CycleCloseoutInfo(
        cycle: prevCycle,
        surplus: const Money.fromMinorUnits(320000), // 3,200 EGP
        summary: CycleSummary(
          cycle: prevCycle,
          totalIncome: const Money.fromMinorUnits(500000),
          totalBudgeted: const Money.fromMinorUnits(500000),
          totalSpent: const Money.fromMinorUnits(180000),
          positiveUnusedTotal: const Money.fromMinorUnits(320000),
          netRemainingTotal: const Money.fromMinorUnits(320000),
          overspentCategoriesCount: 0,
          categoryBudgets: const [],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            billsDueSoonProvider.overrideWith((_) async => [dueBill]),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: ListView(
                children: [
                  const DueBillsCard(),
                  CycleCloseoutCard(closeout: closeout),
                  SizedBox(
                    height: 600,
                    child: DashboardScreen(
                      onNavigateToTransactions: () {},
                      onNavigateToBudgets: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially visible
      expect(find.textContaining('450'), findsWidgets);
      expect(find.textContaining('3,200'), findsOneWidget);
      expect(find.textContaining('Coffee • 75'), findsOneWidget);

      // Toggle privacy mode on via provider
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DueBillsCard).first),
      );
      container.read(dashboardAmountsHiddenProvider.notifier).toggle();
      await tester.pumpAndSettle();

      expect(find.textContaining('450'), findsNothing);
      expect(find.textContaining('3,200'), findsNothing);
      expect(find.textContaining('Coffee • 75'), findsNothing);
      expect(find.textContaining('Coffee • ••••'), findsOneWidget);
    },
  );
}
