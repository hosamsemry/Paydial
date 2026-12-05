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
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/presets/data/preset_repository.dart';
import 'package:paydial/features/presets/presentation/presets_management_screen.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(() => setupTestSqlite());

  testWidgets('PresetsManagementScreen creates and edits presets via bottom sheet with category chips', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final catRepo = CategoryRepository(db);
    await catRepo.createCategory(
      name: 'Transport',
      type: CategoryType.expense,
      defaultBudget: Money.fromMajorUnits(500),
    );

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
          home: const PresetsManagementScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Empty state shows only the centered CTA (no duplicate FAB)
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text('Create First Preset'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    final sheet = find.byKey(const ValueKey('preset_form_sheet'));
    expect(sheet, findsOneWidget);

    final fields = find.descendant(of: sheet, matching: find.byType(TextField));
    await tester.enterText(fields.at(0), 'Metro');
    await tester.enterText(fields.at(1), '15');

    // Select Transport via ChoiceChip
    await tester.tap(find.widgetWithText(ChoiceChip, 'Transport'));
    await tester.pumpAndSettle();

    final saveBtn = find.widgetWithText(ElevatedButton, 'Save');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    final presets = await PresetRepository(db).getAllPresets();
    expect(presets, hasLength(1));
    expect(presets.first.title, 'Metro');
    expect(presets.first.amount, Money.fromMajorUnits(15));
    expect(presets.first.categoryName, 'Transport');

    // Edit existing preset via bottom sheet
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('preset_form_sheet')), findsOneWidget);

    final editFields = find.descendant(
      of: find.byKey(const ValueKey('preset_form_sheet')),
      matching: find.byType(TextField),
    );
    await tester.enterText(editFields.at(1), '20');
    final updateBtn = find.widgetWithText(ElevatedButton, 'Update');
    await tester.ensureVisible(updateBtn);
    await tester.tap(updateBtn);
    await tester.pumpAndSettle();

    final updated = await PresetRepository(db).getAllPresets();
    expect(updated.first.amount, Money.fromMajorUnits(20));
  });
}
