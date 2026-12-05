import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/widgets/floating_dock_nav_bar.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/providers/guide_provider.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/onboarding/presentation/first_time_guide_screen.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import 'package:paydial/main.dart';

import '../../test_helper.dart';

Future<void> _seedCompletedSetup(
  AppDatabase db, {
  String language = 'en',
  String? guideState,
}) async {
  await db.into(db.appSettingsTable).insert(
        AppSettingsTableCompanion.insert(key: 'app_language', value: language),
      );
  await db.into(db.appSettingsTable).insert(
        AppSettingsTableCompanion.insert(
          key: 'budget_cycle_start_day',
          value: '1',
        ),
      );
  if (guideState != null) {
    await db.into(db.appSettingsTable).insert(
          AppSettingsTableCompanion.insert(
            key: onboardingGuideStateKey,
            value: guideState,
          ),
        );
  }
}

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  testWidgets(
    'New user can step through all 4 slides and complete the first-time guide',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await _seedCompletedSetup(db, guideState: 'pending');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MoneyTrackerApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FirstTimeGuideScreen), findsOneWidget);
      expect(find.text('1 of 4'), findsOneWidget);
      expect(find.byKey(const ValueKey('guide_preview_cycle')), findsOneWidget);
      expect(find.byKey(const ValueKey('guide_back_btn')), findsNothing);

      // Advance slide 1 -> 2 -> 3 -> 4, testing Back and tappable progress dots
      await tester.tap(find.byKey(const ValueKey('guide_next_btn')));
      await tester.pumpAndSettle();
      expect(find.text('2 of 4'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('guide_preview_logging')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('guide_back_btn')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('guide_back_btn')));
      await tester.pumpAndSettle();
      expect(find.text('1 of 4'), findsOneWidget);

      // Jump directly to slide 3 via tappable dot, then advance to slide 4
      await tester.tap(find.byKey(const ValueKey('guide_dot_2')));
      await tester.pumpAndSettle();
      expect(find.text('3 of 4'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('guide_preview_manage')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('guide_next_btn')));
      await tester.pumpAndSettle();
      expect(find.text('4 of 4'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('guide_preview_insights')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('guide_done_btn')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('guide_done_btn')));
      await tester.pumpAndSettle();

      // Now inside MainNavigationShell with contextual Dashboard tip visible
      expect(find.byType(FirstTimeGuideScreen), findsNothing);
      expect(
        find.byKey(const ValueKey('guide_tip_card_dashboard')),
        findsOneWidget,
      );

      final saved = await (db.select(db.appSettingsTable)
            ..where((t) => t.key.equals(onboardingGuideStateKey)))
          .getSingle();
      expect(saved.value, 'completed');
    },
  );

  testWidgets(
    'Skipping guide immediately enters app and contextual tips dismiss persistently',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await _seedCompletedSetup(db, guideState: 'pending');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MoneyTrackerApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('guide_skip_btn')));
      await tester.pumpAndSettle();

      final savedState = await (db.select(db.appSettingsTable)
            ..where((t) => t.key.equals(onboardingGuideStateKey)))
          .getSingle();
      expect(savedState.value, 'skipped');

      // Dashboard tip appears and can be dismissed
      expect(
        find.byKey(const ValueKey('guide_tip_card_dashboard')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('dismiss_tip_dashboard')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('guide_tip_card_dashboard')),
        findsNothing,
      );

      // Navigate to Manage tab — Manage tip is still visible independently
      await tester.tap(
        find.descendant(
          of: find.byType(FloatingDockNavBar),
          matching: find.text('Manage'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('guide_tip_card_manage')),
        findsOneWidget,
      );

      final savedDismissals = await (db.select(db.appSettingsTable)
            ..where((t) => t.key.equals(dismissedGuideTipsKey)))
          .getSingle();
      expect(savedDismissals.value, 'dashboard');
    },
  );

  testWidgets(
    'Existing users without guide state skip intro and can replay guide from Settings',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await _seedCompletedSetup(db); // No guideState row -> legacy/existing user

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MoneyTrackerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Straight into Dashboard with no forced guide or first-time tip
      expect(find.byType(FirstTimeGuideScreen), findsNothing);
      expect(
        find.byKey(const ValueKey('guide_tip_card_dashboard')),
        findsNothing,
      );

      // Open Settings and replay App Guide
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final guideTile = find.byKey(const ValueKey('settings_nav_guide'));
      await tester.scrollUntilVisible(
        guideTile,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(guideTile);
      await tester.pumpAndSettle();

      expect(find.byType(FirstTimeGuideScreen), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('guide_reset_tips_btn')),
        findsOneWidget,
      );

      // Restore tab tips from replay guide and verify Dashboard tip now shows
      await tester.tap(find.byKey(const ValueKey('guide_reset_tips_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('guide_skip_btn')));
      await tester.pumpAndSettle();

      // Back in Settings cleanly
      expect(find.byType(FirstTimeGuideScreen), findsNothing);
      expect(find.byKey(const ValueKey('settings_nav_guide')), findsOneWidget);

      // Pop back to Dashboard -> restored tip is now visible
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('guide_tip_card_dashboard')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Dashboard contextual tip auto-hides once the user logs a transaction',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await _seedCompletedSetup(db, guideState: 'completed');

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MoneyTrackerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tip + action button visible before any transactions exist
      expect(
        find.byKey(const ValueKey('guide_tip_card_dashboard')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('guide_tip_action_dashboard')),
        findsOneWidget,
      );

      // Log a transaction against the seeded Food category and trigger refresh
      final catRepo = CategoryRepository(db);
      final categories = await catRepo.getAllCategories();
      final food = categories.firstWhere(
        (c) => c.type == CategoryType.expense && c.name == 'Food',
      );
      await TransactionRepository(db).addTransaction(
        type: TransactionType.expense,
        amount: const Money.fromMinorUnits(5000),
        date: DateTime.now(),
        categoryId: food.id,
      );
      container.read(refreshTriggerProvider.notifier).trigger();
      await tester.pumpAndSettle();

      // Dashboard tip auto-hides cleanly without manual dismissal
      expect(
        find.byKey(const ValueKey('guide_tip_card_dashboard')),
        findsNothing,
      );
    },
  );

  testWidgets('First-time guide renders cleanly in Arabic RTL', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await _seedCompletedSetup(db, language: 'ar', guideState: 'pending');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MoneyTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FirstTimeGuideScreen), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('guide_skip_btn')));
    await tester.pumpAndSettle();

    expect(find.byType(FirstTimeGuideScreen), findsNothing);
  });
}
