import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/features/accounts/data/account_repository.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/accounts/presentation/accounts_screen.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  testWidgets(
    'tapping an account opens activity sheet with transactions & transfers and respects privacy mode',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final catRepo = CategoryRepository(db);
      final food = await catRepo.createCategory(
        name: 'Food',
        type: CategoryType.expense,
        defaultBudget: const Money.fromMinorUnits(300000),
      );

      final accRepo = AccountRepository(db);
      final cash = await accRepo.createAccount(
        name: 'Daily Cash Wallet',
        type: AccountType.cash,
        openingBalance: const Money.fromMinorUnits(500000), // 5,000 EGP
        isDefault: true,
      );
      final bank = await accRepo.createAccount(
        name: 'Main Bank Account',
        type: AccountType.bank,
        openingBalance: const Money.fromMinorUnits(2000000), // 20,000 EGP
      );

      final txRepo = TransactionRepository(db);
      await txRepo.addTransaction(
        type: TransactionType.expense,
        amount: const Money.fromMinorUnits(12500), // 125 EGP
        categoryId: food.id,
        accountId: cash.id,
        date: DateTime(2026, 12, 10),
        note: 'Morning coffee',
      );
      await accRepo.recordTransfer(
        fromAccountId: bank.id,
        toAccountId: cash.id,
        amount: const Money.fromMinorUnits(100000), // 1,000 EGP
        date: DateTime(2026, 12, 11),
        note: 'ATM top-up',
      );

      // Verify repository merges transactions & transfers newest-first
      final activity = await accRepo.getAccountActivity(cash.id);
      expect(activity, hasLength(2));
      expect(activity[0].isTransfer, isTrue);
      expect(activity[0].isInflow, isTrue);
      expect(activity[1].isTransfer, isFalse);
      expect(activity[1].isInflow, isFalse);

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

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
            home: const Center(
              child: SizedBox(width: 320, child: AccountsScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Daily Cash Wallet'), findsOneWidget);
      expect(find.text('5,875.00 EGP'), findsOneWidget);

      // Tap account card -> opens Account Activity sheet
      await tester.tap(find.byKey(ValueKey('account_card_${cash.id}')));
      await tester.pumpAndSettle();

      final sheet = find.byKey(ValueKey('account_activity_sheet_${cash.id}'));
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.text('Morning coffee')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: sheet,
          matching: find.text('Main Bank Account → Daily Cash Wallet'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('account_activity_edit_${cash.id}')),
        findsOneWidget,
      );

      // Close sheet and enable privacy mode
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      container.read(dashboardAmountsHiddenProvider.notifier).setHidden(true);
      await tester.pumpAndSettle();

      expect(find.text('5,875.00 EGP'), findsNothing);
      expect(find.text('••••'), findsWidgets);
    },
  );

  testWidgets('add account sheet clears bottom system navigation safe area', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    const navBarHeight = 48.0;
    const screenHeight = 800.0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, screenHeight),
            padding: EdgeInsets.only(bottom: navBarHeight),
            viewPadding: EdgeInsets.only(bottom: navBarHeight),
          ),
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
            home: const AccountsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('empty_add_account_btn')));
    await tester.pumpAndSettle();

    final saveBtnRect = tester.getRect(
      find.byKey(const ValueKey('account_save_btn')),
    );
    expect(
      saveBtnRect.bottom,
      lessThanOrEqualTo(screenHeight - navBarHeight),
    );
  });
}
