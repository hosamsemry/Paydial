import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/main_navigation_shell.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/app/widgets/app_skeleton.dart';
import 'package:money_tracker/app/widgets/cycle_selector_bar.dart';
import 'package:money_tracker/core/database/app_database.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/features/budgets/data/budget_cycle_repository.dart';
import 'package:money_tracker/features/categories/data/category_repository.dart';
import 'package:money_tracker/features/categories/domain/category.dart';
import 'package:money_tracker/features/transactions/data/transaction_repository.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';
import '../test_helper.dart';

void main() {
  setUpAll(() => setupTestSqlite());
  final cycles = [
    BudgetCycle(
      id: 'c3',
      startDate: DateTime(2026, 3, 1),
      endDate: DateTime(2026, 3, 31),
    ),
    BudgetCycle(
      id: 'c2',
      startDate: DateTime(2026, 2, 1),
      endDate: DateTime(2026, 2, 28),
    ),
    BudgetCycle(
      id: 'c1',
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 1, 31),
    ),
  ];

  testWidgets('CycleSelectorBar steps prev/next and picks from bottom sheet', (tester) async {
    BudgetCycle selected = cycles.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: StatefulBuilder(
          builder: (ctx, setState) => Scaffold(
            body: CycleSelectorBar(
              cycles: cycles,
              selectedCycle: selected,
              currentCycleId: 'c3',
              onCycleSelected: (c) => setState(() => selected = c),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Next is disabled at newest cycle
    final nextBtn = tester.widget<IconButton>(
      find.byKey(const ValueKey('cycle_selector_next')),
    );
    expect(nextBtn.onPressed, isNull);

    // Step to previous cycle (c2)
    await tester.tap(find.byKey(const ValueKey('cycle_selector_prev')));
    await tester.pumpAndSettle();
    expect(selected.id, 'c2');

    // Open picker sheet and select c1
    await tester.tap(find.byKey(const ValueKey('cycle_selector_pill')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cycle_picker_sheet')), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);

    await tester.tap(find.text(cycles.last.formattedRange));
    await tester.pumpAndSettle();
    expect(selected.id, 'c1');
  });

  testWidgets('CycleSelectorBar mirrors chevrons in Arabic RTL', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: CycleSelectorBar(
            cycles: cycles,
            selectedCycle: cycles[1],
            currentCycleId: 'c3',
            onCycleSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final prevIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('cycle_selector_prev')),
        matching: find.byType(Icon),
      ),
    );
    final nextIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('cycle_selector_next')),
        matching: find.byType(Icon),
      ),
    );
    expect(prevIcon.icon, Icons.chevron_right_rounded);
    expect(nextIcon.icon, Icons.chevron_left_rounded);
  });

  testWidgets('AppSkeletonList renders cleanly under reduced motion', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(body: AppSkeletonList()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppSkeletonBox), findsNWidgets(4));
  });

  testWidgets('MainNavigationShell re-tapping active Dashboard tab scrolls back to top', (tester) async {
    tester.view.physicalSize = const Size(400, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.into(db.appSettingsTable).insert(
      AppSettingsTableCompanion.insert(key: 'app_language', value: 'en'),
    );
    await db.into(db.appSettingsTable).insert(
      AppSettingsTableCompanion.insert(key: 'budget_cycle_start_day', value: '1'),
    );
    final cat = await CategoryRepository(db).createCategory(
      name: 'Food',
      type: CategoryType.expense,
      defaultBudget: Money.fromMajorUnits(500),
    );
    await BudgetCycleRepository(db).getOrCreateCycleForDate(DateTime.now());
    final txRepo = TransactionRepository(db);
    for (var i = 0; i < 6; i++) {
      await txRepo.addTransaction(
        type: TransactionType.expense,
        amount: Money.fromMajorUnits(50 + i),
        categoryId: cat.id,
        date: DateTime.now(),
        note: 'Meal $i',
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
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
          home: const MainNavigationShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Scroll Dashboard down
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -350));
    await tester.pumpAndSettle();
    final state = tester.state<ScrollableState>(scrollable);
    expect(state.position.pixels, greaterThan(100));

    // Re-tap active Dashboard tab in bottom nav -> scrolls smoothly back to 0
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(state.position.pixels, closeTo(0, 1.0));
  });
}
