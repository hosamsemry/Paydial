import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  test(
    'dashboardAmountsHiddenProvider persists across app restarts',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      // Session 1: user enables hide balances
      final firstSession = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      await firstSession
          .read(dashboardAmountsHiddenProvider.notifier)
          .ensureLoaded();
      expect(firstSession.read(dashboardAmountsHiddenProvider), isFalse);

      firstSession.read(dashboardAmountsHiddenProvider.notifier).toggle();
      expect(firstSession.read(dashboardAmountsHiddenProvider), isTrue);

      // Wait briefly for the async SQLite write to flush before simulating exit.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      firstSession.dispose();

      // Session 2: fresh ProviderContainer simulating app restart
      final secondSession = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      await secondSession
          .read(dashboardAmountsHiddenProvider.notifier)
          .ensureLoaded();
      expect(secondSession.read(dashboardAmountsHiddenProvider), isTrue);

      // User disables hide balances
      secondSession.read(dashboardAmountsHiddenProvider.notifier).setHidden(false);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      secondSession.dispose();

      // Session 3: stays visible on next launch
      final thirdSession = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(thirdSession.dispose);
      await thirdSession
          .read(dashboardAmountsHiddenProvider.notifier)
          .ensureLoaded();
      expect(thirdSession.read(dashboardAmountsHiddenProvider), isFalse);
    },
  );
}
