import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/features/budgets/data/budget_cycle_repository.dart';
import 'package:paydial/features/budgets/domain/category_budget.dart';
import 'package:paydial/features/budgets/presentation/widgets/category_budget_sheets.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import '../../../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  Widget buildHost({
    required AppDatabase db,
    required BudgetCycle cycle,
    required CategoryBudget budget,
    required Category category,
  }) {
    return ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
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
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                key: const ValueKey('open_sheet_btn'),
                onPressed: () => showEditCategoryEnvelopeSheet(
                  context,
                  cycle: cycle,
                  budget: budget,
                  category: category,
                  onRequestDelete: () {},
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'checkbox starts checked when synced, propagates to existing future cycle, and stays checked on reopen',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final catRepo = CategoryRepository(db);
      final cycleRepo = BudgetCycleRepository(db);

      final food = await catRepo.createCategory(
        name: 'Food',
        type: CategoryType.expense,
        defaultBudget: Money.fromMajorUnits(2000),
      );
      final nov = await cycleRepo.getOrCreateCycleForDate(
        DateTime(2026, 11, 25),
      );
      final dec = await cycleRepo.getOrCreateCycleForDate(
        DateTime(2026, 12, 25),
      );

      // Simulate a one-cycle custom override on Nov (budget 1500 != default 2000)
      await cycleRepo.updateCategoryBudget(
        cycleId: nov.id,
        categoryId: food.id,
        budgetAmount: Money.fromMajorUnits(1500),
        updateDefaultAllocation: false,
      );

      await tester.pumpWidget(
        buildHost(
          db: db,
          cycle: nov,
          budget: CategoryBudget(
            categoryId: food.id,
            categoryName: food.name,
            budgetedAmount: Money.fromMajorUnits(1500),
            spentAmount: const Money.zero(),
          ),
          category: food,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('open_sheet_btn')));
      await tester.pumpAndSettle();

      // Custom override opens unchecked
      final checkboxFinder = find.byKey(
        const ValueKey('update_default_allocation_checkbox'),
      );
      expect(
        tester.widget<CheckboxListTile>(checkboxFinder).value,
        isFalse,
      );

      // Update amount to 3200, check the box, and save
      await tester.enterText(
        find.byKey(const ValueKey('edit_envelope_budget_field')),
        '3200',
      );
      await tester.tap(checkboxFinder);
      await tester.pumpAndSettle();
      expect(
        tester.widget<CheckboxListTile>(checkboxFinder).value,
        isTrue,
      );

      await tester.tap(find.byKey(const ValueKey('edit_envelope_save_btn')));
      await tester.pumpAndSettle();

      // Both Nov, already-created Dec, and category default are now 3,200
      final updatedFood = (await catRepo.getCategoryById(food.id))!;
      expect(updatedFood.defaultBudget, Money.fromMajorUnits(3200));
      expect(
        (await cycleRepo.getCycleBudgets(nov.id))[food.id],
        Money.fromMajorUnits(3200),
      );
      expect(
        (await cycleRepo.getCycleBudgets(dec.id))[food.id],
        Money.fromMajorUnits(3200),
      );

      // Reopen sheet with updated budget & category -> checkbox is now checked!
      await tester.pumpWidget(
        buildHost(
          db: db,
          cycle: nov,
          budget: CategoryBudget(
            categoryId: food.id,
            categoryName: food.name,
            budgetedAmount: Money.fromMajorUnits(3200),
            spentAmount: const Money.zero(),
          ),
          category: updatedFood,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('open_sheet_btn')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CheckboxListTile>(checkboxFinder).value,
        isTrue,
      );
    },
  );

  testWidgets('hides default allocation checkbox for Savings category', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final catRepo = CategoryRepository(db);
    final cycleRepo = BudgetCycleRepository(db);

    final savings = await catRepo.createCategory(
      name: 'Savings',
      type: CategoryType.expense,
      defaultBudget: const Money.zero(),
    );
    final dec = await cycleRepo.getOrCreateCycleForDate(DateTime(2026, 12, 25));

    await tester.pumpWidget(
      buildHost(
        db: db,
        cycle: dec,
        budget: CategoryBudget(
          categoryId: savings.id,
          categoryName: savings.name,
          budgetedAmount: Money.fromMajorUnits(4000),
          spentAmount: const Money.zero(),
        ),
        category: savings,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open_sheet_btn')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('update_default_allocation_checkbox')),
      findsNothing,
    );
  });
}
