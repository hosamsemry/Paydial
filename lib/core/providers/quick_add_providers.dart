import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:paydial/features/quick_add/data/ai_quick_add_config_repository.dart';
import 'package:paydial/features/quick_add/data/speech_capture_service.dart';
import 'package:paydial/features/quick_add/domain/ai_quick_add_contract.dart';
import 'package:paydial/features/quick_add/domain/gemini_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/hybrid_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/local_category_predictor.dart';
import 'package:paydial/features/quick_add/domain/offline_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/openai_compatible_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';

final aiQuickAddConfigRepositoryProvider =
    Provider<AiQuickAddConfigRepository>((ref) {
  return AiQuickAddConfigRepository(
    db: ref.watch(databaseProvider),
    secureStore: ref.watch(secureCredentialStoreProvider),
  );
});

class QuickAddConfigNotifier extends AsyncNotifier<QuickAddConfig> {
  @override
  Future<QuickAddConfig> build() async {
    return ref.watch(aiQuickAddConfigRepositoryProvider).load();
  }

  Future<void> setAiEnabled(bool enabled) async {
    final repo = ref.read(aiQuickAddConfigRepositoryProvider);
    await repo.setAiEnabled(enabled);
    final current = state.asData?.value ?? await repo.load();
    state = AsyncData(current.copyWith(aiEnabled: enabled));
  }

  Future<void> setProvider(AiQuickAddProvider provider) async {
    final repo = ref.read(aiQuickAddConfigRepositoryProvider);
    await repo.setProvider(provider);
    final loaded = await repo.load();
    // If switching to a provider without a key yet, turn AI off until a key is saved.
    if (loaded.aiEnabled && !loaded.hasApiKey) {
      await repo.setAiEnabled(false);
      state = AsyncData(loaded.copyWith(aiEnabled: false));
      return;
    }
    state = AsyncData(loaded);
  }

  Future<void> setSpeechLocale(QuickAddSpeechLocale locale) async {
    final repo = ref.read(aiQuickAddConfigRepositoryProvider);
    await repo.setSpeechLocale(locale);
    final current = state.asData?.value ?? await repo.load();
    state = AsyncData(current.copyWith(speechLocale: locale));
  }

  Future<void> saveApiKey(String key) async {
    final repo = ref.read(aiQuickAddConfigRepositoryProvider);
    final current = state.asData?.value ?? await repo.load();
    await repo.saveApiKey(key, provider: current.provider);
    final hasKey = key.trim().isNotEmpty;
    state = AsyncData(current.copyWith(hasApiKey: hasKey));
  }

  Future<void> deleteApiKey() async {
    final repo = ref.read(aiQuickAddConfigRepositoryProvider);
    final current = state.asData?.value ?? await repo.load();
    await repo.deleteApiKey(provider: current.provider);
    await repo.setAiEnabled(false);
    state = AsyncData(current.copyWith(hasApiKey: false, aiEnabled: false));
  }
}

final quickAddConfigProvider =
    AsyncNotifierProvider<QuickAddConfigNotifier, QuickAddConfig>(
  QuickAddConfigNotifier.new,
);

/// Builds a lightweight local category predictor from the user's most recent
/// 300 transactions (only note, categoryId, and type are read).
final localCategoryPredictorProvider =
    FutureProvider<LocalCategoryPredictor>((ref) async {
  ref.watch(refreshTriggerProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);
  final recent = await txRepo.getRecentTransactions(limit: 300);
  final samples = recent
      .where((tx) =>
          tx.categoryId != null &&
          tx.categoryId!.isNotEmpty &&
          tx.note != null &&
          tx.note!.trim().isNotEmpty)
      .map(
        (tx) => CategoryHistorySample(
          note: tx.note!,
          categoryId: tx.categoryId!,
          type: tx.type,
        ),
      )
      .toList(growable: false);
  return LocalCategoryPredictor.fromSamples(samples);
});

final offlineQuickAddParserProvider = Provider<OfflineQuickAddParser>(
  (ref) => const OfflineQuickAddParser(),
);

/// Creates the concrete [AiQuickAddParser] for a specific [AiQuickAddProvider].
AiQuickAddParser buildAiQuickAddParser({
  required AiQuickAddProvider provider,
  required AiQuickAddConfigRepository configRepo,
}) {
  Future<String?> readKey() => configRepo.readApiKey(provider: provider);
  return switch (provider) {
    AiQuickAddProvider.gemini => GeminiQuickAddParser(apiKeyProvider: readKey),
    AiQuickAddProvider.openai =>
      OpenAiCompatibleQuickAddParser.openai(apiKeyProvider: readKey),
    AiQuickAddProvider.deepseek =>
      OpenAiCompatibleQuickAddParser.deepseek(apiKeyProvider: readKey),
    AiQuickAddProvider.groq =>
      OpenAiCompatibleQuickAddParser.groq(apiKeyProvider: readKey),
  };
}

/// Delegates parsing and key testing to whichever [AiQuickAddProvider] is
/// currently configured in [AiQuickAddConfigRepository].
class _ActiveProviderAiParser implements AiQuickAddParser {
  final AiQuickAddConfigRepository configRepo;

  const _ActiveProviderAiParser(this.configRepo);

  @override
  Future<QuickAddDraft> parse(QuickAddParseContext context) async {
    final provider = await configRepo.readProvider();
    return buildAiQuickAddParser(provider: provider, configRepo: configRepo)
        .parse(context);
  }

  @override
  Future<bool> testApiKey(String apiKey) async {
    final provider = await configRepo.readProvider();
    return buildAiQuickAddParser(provider: provider, configRepo: configRepo)
        .testApiKey(apiKey);
  }
}

final activeAiQuickAddParserProvider = Provider<AiQuickAddParser>((ref) {
  final configRepo = ref.watch(aiQuickAddConfigRepositoryProvider);
  return _ActiveProviderAiParser(configRepo);
});

final hybridQuickAddParserProvider = Provider<HybridQuickAddParser>((ref) {
  final configRepo = ref.watch(aiQuickAddConfigRepositoryProvider);
  return HybridQuickAddParser(
    offlineParser: ref.watch(offlineQuickAddParserProvider),
    aiParser: ref.watch(activeAiQuickAddParserProvider),
    isAiEnabled: () async => (await configRepo.load()).isAiReady,
  );
});

final speechCaptureServiceProvider = Provider<SpeechCaptureService>(
  (ref) => SpeechToTextCaptureService(),
);
