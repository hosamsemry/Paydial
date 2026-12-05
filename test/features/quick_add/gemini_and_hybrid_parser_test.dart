import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/data/ai_quick_add_config_repository.dart';
import 'package:paydial/features/quick_add/domain/ai_quick_add_contract.dart';
import 'package:paydial/features/quick_add/domain/gemini_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/hybrid_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/openai_compatible_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

import '../../test_helper.dart';

void main() {
  setUpAll(() => setupTestSqlite());

  final now = DateTime(2026, 12, 5);
  final created = DateTime(2026, 1, 1);

  final categories = [
    Category(
      id: 'cat_home',
      name: 'Home Maintenance',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_food',
      name: 'Food',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_savings',
      name: 'Savings',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
  ];

  final accounts = [
    Account(
      id: 'acc_cash',
      name: 'Cash',
      type: AccountType.cash,
      currencyCode: 'EGP',
      openingBalance: Money.fromMajorUnits(99999),
      isDefault: true,
      createdAt: created,
      updatedAt: created,
    ),
    Account(
      id: 'acc_cib',
      name: 'CIB',
      type: AccountType.bank,
      currencyCode: 'EGP',
      openingBalance: Money.fromMajorUnits(123456),
      createdAt: created,
      updatedAt: created,
    ),
  ];

  QuickAddParseContext makeContext(String raw) => QuickAddParseContext(
        rawInput: raw,
        now: now,
        languageCode: 'ar',
        categories: categories,
        accounts: accounts,
        defaultCurrency: AppCurrency.egp,
      );

  group('GeminiQuickAddParser privacy & validation', () {
    test('sends ONLY sanitized payload, API key in header, never balances or IDs', () async {
      late http.Request captured;
      final client = MockClient((req) async {
        captured = req;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {
                        'text': jsonEncode({
                          'type': 'expense',
                          'amount': '250',
                          'currencyCode': 'EGP',
                          'categoryName': 'Home Maintenance',
                          'accountName': 'Cash',
                          'dateIso': '2026-12-03',
                          'note': 'سباك',
                        }),
                      },
                    ],
                  },
                },
              ],
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final parser = GeminiQuickAddParser(
        apiKeyProvider: () async => 'secret-test-key',
        client: client,
      );

      final draft = await parser.parse(
        makeContext('دفعت ميتين وخمسين للسباك كاش اول امبارح'),
      );

      // Key is sent via header, never in query string.
      expect(captured.headers['x-goog-api-key'], 'secret-test-key');
      expect(captured.url.queryParameters, isEmpty);

      // Privacy boundary: no opening balances, no internal IDs, no Savings category.
      expect(captured.body, isNot(contains('99999')));
      expect(captured.body, isNot(contains('123456')));
      expect(captured.body, isNot(contains('cat_home')));
      expect(captured.body, isNot(contains('acc_cib')));
      expect(captured.body, isNot(contains('"Savings"')));

      // Validated output: "Cash" resolves to None (null accountId).
      expect(draft.source, QuickAddParseSource.ai);
      expect(draft.type, TransactionType.expense);
      expect(draft.amount, Money.fromMajorUnits(250));
      expect(draft.categoryId, 'cat_home');
      expect(draft.accountId, isNull);
      expect(draft.date, DateTime(2026, 12, 3));
      expect(draft.note, 'سباك');
    });

    test('rejects hallucinated category name and invalid amount safely', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'type': 'expense',
                        'amount': 'not-a-number',
                        'categoryName': 'Hallucinated Category',
                        'accountName': 'Unknown Bank',
                        'dateIso': 'bad-date',
                        'note': 'test',
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final parser = GeminiQuickAddParser(
        apiKeyProvider: () async => 'k',
        client: client,
      );
      final draft = await parser.parse(makeContext('something vague'));

      expect(draft.amount, isNull);
      expect(draft.categoryId, isNull);
      expect(draft.accountId, isNull); // falls back to None
      expect(draft.date, DateTime(2026, 12, 5)); // falls back to today
    });
  });

  group('HybridQuickAddParser fallback & gating', () {
    test('does not call network when AI is disabled', () async {
      var called = false;
      final client = MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      });

      final hybrid = HybridQuickAddParser(
        aiParser: GeminiQuickAddParser(
          apiKeyProvider: () async => 'k',
          client: client,
        ),
        isAiEnabled: () async => false,
      );

      final draft = await hybrid.parse(makeContext('300 mystery thing'));
      expect(called, isFalse);
      expect(draft.source, QuickAddParseSource.offline);
      expect(draft.amount, Money.fromMajorUnits(300));
    });

    test('skips network when offline confidence is already high', () async {
      var called = false;
      final client = MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      });

      final hybrid = HybridQuickAddParser(
        aiParser: GeminiQuickAddParser(
          apiKeyProvider: () async => 'k',
          client: client,
        ),
        isAiEnabled: () async => true,
      );

      final draft = await hybrid.parse(makeContext('85 food'));
      expect(called, isFalse);
      expect(draft.source, QuickAddParseSource.offline);
      expect(draft.categoryId, 'cat_food');
    });

    test('falls back cleanly to offline draft on HTTP 401 or timeout', () async {
      final authClient = MockClient((_) async => http.Response('denied', 401));
      final hybridAuth = HybridQuickAddParser(
        aiParser: GeminiQuickAddParser(
          apiKeyProvider: () async => 'bad-key',
          client: authClient,
        ),
        isAiEnabled: () async => true,
      );

      final authFallback = await hybridAuth.parse(makeContext('250 mystery'));
      expect(authFallback.source, QuickAddParseSource.offline);
      expect(authFallback.amount, Money.fromMajorUnits(250));
      expect(authFallback.fallbackReason, 'auth');

      final slowClient = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      });
      final hybridTimeout = HybridQuickAddParser(
        aiParser: GeminiQuickAddParser(
          apiKeyProvider: () async => 'k',
          client: slowClient,
          timeout: const Duration(milliseconds: 20),
        ),
        isAiEnabled: () async => true,
      );

      final timeoutFallback =
          await hybridTimeout.parse(makeContext('250 mystery'));
      expect(timeoutFallback.source, QuickAddParseSource.offline);
      expect(timeoutFallback.amount, Money.fromMajorUnits(250));
      expect(timeoutFallback.fallbackReason, 'timeout');
    });
  });

  group('AiQuickAddConfigRepository storage isolation', () {
    test('keeps API key strictly in SecureCredentialStore and never in SQLite', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final secure = InMemorySecureCredentialStore();
      final repo = AiQuickAddConfigRepository(db: db, secureStore: secure);

      await repo.saveApiKey('my-secret-gemini-key');
      await repo.setAiEnabled(true);
      await repo.setSpeechLocale(QuickAddSpeechLocale.arabicEgypt);

      final cfg = await repo.load();
      expect(cfg.isAiReady, isTrue);
      expect(cfg.speechLocale, QuickAddSpeechLocale.arabicEgypt);
      expect(await repo.readApiKey(), 'my-secret-gemini-key');

      // Verify SQLite app_settings table does NOT contain the API key.
      final rows = await db.select(db.appSettingsTable).get();
      for (final r in rows) {
        expect(r.key, isNot(contains('api_key')));
        expect(r.value, isNot(contains('my-secret-gemini-key')));
      }

      await repo.deleteApiKey();
      expect((await repo.load()).hasApiKey, isFalse);
    });

    test('isolates API keys per provider (Gemini, OpenAI, DeepSeek, Groq)', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final secure = InMemorySecureCredentialStore();
      final repo = AiQuickAddConfigRepository(db: db, secureStore: secure);

      await repo.saveApiKey('gem-key', provider: AiQuickAddProvider.gemini);
      await repo.saveApiKey('ds-key', provider: AiQuickAddProvider.deepseek);
      await repo.saveApiKey('groq-key', provider: AiQuickAddProvider.groq);

      await repo.setProvider(AiQuickAddProvider.deepseek);
      expect((await repo.load()).provider, AiQuickAddProvider.deepseek);
      expect((await repo.load()).hasApiKey, isTrue);
      expect(await repo.readApiKey(), 'ds-key');

      await repo.setProvider(AiQuickAddProvider.openai);
      expect((await repo.load()).hasApiKey, isFalse);

      await repo.setProvider(AiQuickAddProvider.groq);
      expect(await repo.readApiKey(), 'groq-key');
    });
  });

  group('OpenAI, DeepSeek & Groq parsers', () {
    for (final entry in [
      (
        name: 'OpenAI',
        host: 'api.openai.com',
        path: '/v1/chat/completions',
        model: 'gpt-4o-mini',
        build: (http.Client c) => OpenAiCompatibleQuickAddParser.openai(
              apiKeyProvider: () async => 'sk-test',
              client: c,
            ),
      ),
      (
        name: 'DeepSeek',
        host: 'api.deepseek.com',
        path: '/chat/completions',
        model: 'deepseek-chat',
        build: (http.Client c) => OpenAiCompatibleQuickAddParser.deepseek(
              apiKeyProvider: () async => 'sk-test',
              client: c,
            ),
      ),
      (
        name: 'Groq',
        host: 'api.groq.com',
        path: '/openai/v1/chat/completions',
        model: 'llama-3.3-70b-versatile',
        build: (http.Client c) => OpenAiCompatibleQuickAddParser.groq(
              apiKeyProvider: () async => 'sk-test',
              client: c,
            ),
      ),
    ]) {
      test('${entry.name} uses Bearer auth, privacy-sanitized payload, and Money validation', () async {
        late http.Request captured;
        final client = MockClient((req) async {
          captured = req;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'choices': [
                  {
                    'message': {
                      'content': jsonEncode({
                        'type': 'expense',
                        'amount': '315.50',
                        'currencyCode': 'EGP',
                        'categoryName': 'Food',
                        'accountName': 'CIB',
                        'dateIso': '2026-12-04',
                        'note': 'غداء',
                      }),
                    },
                  },
                ],
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final parser = entry.build(client);
        final draft = await parser.parse(makeContext('دفعت ٣١٥ ونص غداء من CIB امبارح'));

        expect(captured.url.host, entry.host);
        expect(captured.url.path, entry.path);
        expect(captured.headers['Authorization'], 'Bearer sk-test');
        expect(jsonDecode(captured.body)['model'], entry.model);

        // Privacy boundary preserved identically across all providers.
        expect(captured.body, isNot(contains('99999')));
        expect(captured.body, isNot(contains('123456')));
        expect(captured.body, isNot(contains('cat_food')));
        expect(captured.body, isNot(contains('"Savings"')));

        expect(draft.source, QuickAddParseSource.ai);
        expect(draft.amount, Money.parse('315.50'));
        expect(draft.categoryId, 'cat_food');
        expect(draft.accountId, 'acc_cib');
        expect(draft.date, DateTime(2026, 12, 4));
        expect(draft.note, 'غداء');
      });
    }
  });
}
