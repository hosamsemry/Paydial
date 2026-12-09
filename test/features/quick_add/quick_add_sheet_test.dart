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
import 'package:paydial/core/providers/quick_add_providers.dart';
import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:paydial/features/budgets/data/budget_cycle_repository.dart';
import 'package:paydial/features/categories/data/category_repository.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/data/speech_capture_service.dart';
import 'package:paydial/features/quick_add/presentation/quick_add_sheet.dart';
import 'package:paydial/features/transactions/data/transaction_repository.dart';
import 'package:paydial/features/transactions/presentation/add_edit_transaction_dialog.dart';

import '../../test_helper.dart';

class _FakeSpeechService implements SpeechCaptureService {
  bool denyPermission = false;
  String? scriptedTranscript;

  bool _listening = false;

  _FakeSpeechService({
    this.scriptedTranscript,
  });

  @override
  bool get isListening => _listening;

  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String errorMessage)? onError,
  }) async {
    if (denyPermission) {
      onError?.call('error_permission');
      return false;
    }
    return true;
  }

  @override
  Future<bool> startListening({
    required String localeId,
    required void Function(SpeechTranscriptEvent event) onResult,
  }) async {
    if (denyPermission) return false;
    _listening = true;
    if (scriptedTranscript != null) {
      onResult(SpeechTranscriptEvent(text: scriptedTranscript!, isFinal: true));
      _listening = false;
    }
    return true;
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
  }

  @override
  Future<void> cancel() async {
    _listening = false;
  }
}

void main() {
  setUpAll(() => setupTestSqlite());

  Future<(AppDatabase, ProviderContainer)> setupSeeded({
    SpeechCaptureService? speech,
  }) async {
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
      name: 'Transport',
      type: CategoryType.expense,
      defaultBudget: Money.fromMajorUnits(1000),
    );
    await catRepo.createCategory(
      name: 'Food',
      type: CategoryType.expense,
      defaultBudget: Money.fromMajorUnits(2000),
    );
    await BudgetCycleRepository(db).getOrCreateCycleForDate(DateTime.now());

    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        secureCredentialStoreProvider
            .overrideWithValue(InMemorySecureCredentialStore()),
        if (speech != null)
          speechCaptureServiceProvider.overrideWithValue(speech),
      ],
    );
    return (db, container);
  }

  Widget buildHost(
    ProviderContainer container, {
    Locale locale = const Locale('en'),
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: ElevatedButton(
                onPressed: () => QuickAddSheet.show(ctx),
                child: const Text('Open Quick Add'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('typing natural language updates preview and 1-tap Save persists + Undo deletes', (tester) async {
    final (db, container) = await setupSeeded(speech: _FakeSpeechService());
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(buildHost(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Quick Add'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('quick_add_input')),
      '180 uber yesterday',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quick_add_preview_card')), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quick_add_save_btn')));
    await tester.pumpAndSettle();

    final txRepo = TransactionRepository(db);
    var txs = await txRepo.getRecentTransactions(limit: 10);
    expect(txs, hasLength(1));
    expect(txs.first.amount, Money.fromMajorUnits(180));

    // Tap Undo in SnackBar and verify deletion.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    txs = await txRepo.getRecentTransactions(limit: 10);
    expect(txs, isEmpty);
  });

  testWidgets('Edit details hands off parsed draft to AddEditTransactionDialog', (tester) async {
    final (db, container) = await setupSeeded(speech: _FakeSpeechService());
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(buildHost(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Quick Add'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('quick_add_input')),
      'coffee 85',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quick_add_edit_details_btn')));
    await tester.pumpAndSettle();

    expect(find.byType(AddEditTransactionDialog), findsOneWidget);
    expect(find.text('85.00'), findsOneWidget);
    expect(find.text('coffee'), findsOneWidget);
  });

  testWidgets('voice capture populates field and mic denial degrades gracefully to typing', (tester) async {
    final fakeVoice = _FakeSpeechService(scriptedTranscript: '95 coffee');
    final (db, container) = await setupSeeded(speech: fakeVoice);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(buildHost(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Quick Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quick_add_mic_button')));
    await tester.pumpAndSettle();

    expect(find.text('95 coffee'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);

    // Now simulate permission denied.
    fakeVoice.denyPermission = true;
    await tester.tap(find.byKey(const ValueKey('quick_add_mic_button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Microphone permission denied — you can still type naturally.'),
      findsOneWidget,
    );
  });

  testWidgets('hides voice controls when app language is Arabic while keeping text quick-add', (tester) async {
    final (db, container) = await setupSeeded(speech: _FakeSpeechService());
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(buildHost(container, locale: const Locale('ar')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Quick Add'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quick_add_mic_button')), findsNothing);
    expect(
      find.byKey(const ValueKey('quick_add_speech_lang_toggle')),
      findsNothing,
    );

    // Natural-language typing still works cleanly in Arabic.
    await tester.enterText(
      find.byKey(const ValueKey('quick_add_input')),
      '180 uber',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quick_add_preview_card')), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
  });

  test('resolveSpeechLocale preserves requested Arabic locale when Android only lists en_US', () {
    expect(
      SpeechToTextCaptureService.resolveSpeechLocale(
        requested: 'ar_EG',
        availableLocales: const ['en_US'],
      ),
      'ar-EG',
    );
    expect(
      SpeechToTextCaptureService.resolveSpeechLocale(
        requested: 'ar_EG',
        availableLocales: const ['en_US', 'ar_SA'],
      ),
      'ar_SA',
    );
    expect(
      SpeechToTextCaptureService.resolveSpeechLocale(
        requested: 'ar_EG',
        availableLocales: const ['en_US', 'ar-EG'],
      ),
      'ar-EG',
    );
  });
}
