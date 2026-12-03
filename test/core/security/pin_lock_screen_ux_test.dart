import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/database/app_database.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/core/security/presentation/pin_lock_screen.dart';
import 'package:money_tracker/core/security/security_service.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(() => setupTestSqlite());

  testWidgets('PinLockScreen keypad uses circular Material ripples, tooltips, and stable dot layout on error', (tester) async {
    tester.view.physicalSize = const Size(400, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final security = SecurityService(db, iterations: 1000, runInBackground: false);
    await security.setPin('1234');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          securityServiceProvider.overrideWithValue(security),
        ],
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
          home: const PinLockScreen(mode: PinMode.unlock),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Circular Material wraps keypad InkWell so touch ripples paint properly
    final digitOneMaterial = tester.widget<Material>(
      find.ancestor(of: find.text('1'), matching: find.byType(Material)).first,
    );
    expect(digitOneMaterial.shape, const CircleBorder());

    // Backspace has localized tooltip
    expect(find.byTooltip('Delete digit'), findsOneWidget);

    // Measure vertical center of PIN dots before wrong PIN
    final dotBefore = tester.getCenter(find.byType(AnimatedContainer).first).dy;

    // Enter wrong PIN (0000)
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('0'));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.textContaining('Incorrect PIN'), findsOneWidget);
    final dotAfter = tester.getCenter(find.byType(AnimatedContainer).first).dy;
    expect(dotAfter, closeTo(dotBefore, 0.5));
  });
}
