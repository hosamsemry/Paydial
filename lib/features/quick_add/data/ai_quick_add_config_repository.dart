import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:paydial/features/quick_add/domain/ai_quick_add_contract.dart';

const String aiQuickAddEnabledKey = 'quick_add_ai_enabled';
const String aiQuickAddProviderKey = 'quick_add_ai_provider';
const String quickAddSpeechLocaleKey = 'quick_add_speech_locale';

/// Supported speech recognition language modes for Voice Quick-Add.
enum QuickAddSpeechLocale {
  /// Matches Paydial's current app locale (`ar_EG` for Arabic, `en_US` for English).
  auto('auto'),
  arabicEgypt('ar_EG'),
  arabicSaudi('ar_SA'),
  englishUs('en_US');

  final String code;
  const QuickAddSpeechLocale(this.code);

  static QuickAddSpeechLocale fromCode(String? raw) {
    for (final v in values) {
      if (v.code == raw) return v;
    }
    return QuickAddSpeechLocale.auto;
  }

  /// Resolves to a concrete speech-recognizer locale ID given the app language.
  String resolveForAppLanguage(String appLanguageCode) {
    if (this == QuickAddSpeechLocale.auto) {
      return appLanguageCode == 'ar' ? 'ar_EG' : 'en_US';
    }
    return code;
  }
}

/// Snapshot of the user's Quick-Add & opt-in AI preferences.
class QuickAddConfig {
  final bool aiEnabled;
  final AiQuickAddProvider provider;
  final bool hasApiKey;
  final QuickAddSpeechLocale speechLocale;

  const QuickAddConfig({
    this.aiEnabled = false,
    this.provider = AiQuickAddProvider.gemini,
    this.hasApiKey = false,
    this.speechLocale = QuickAddSpeechLocale.auto,
  });

  /// True only when the user explicitly opted in AND the active provider has
  /// a saved API key.
  bool get isAiReady => aiEnabled && hasApiKey;

  QuickAddConfig copyWith({
    bool? aiEnabled,
    AiQuickAddProvider? provider,
    bool? hasApiKey,
    QuickAddSpeechLocale? speechLocale,
  }) {
    return QuickAddConfig(
      aiEnabled: aiEnabled ?? this.aiEnabled,
      provider: provider ?? this.provider,
      hasApiKey: hasApiKey ?? this.hasApiKey,
      speechLocale: speechLocale ?? this.speechLocale,
    );
  }
}

/// Stores Quick-Add preferences in `app_settings` and per-provider BYOK API
/// keys exclusively in [SecureCredentialStore] (Android Keystore / iOS
/// Keychain) so keys are never written to SQLite or included in backups.
class AiQuickAddConfigRepository {
  final AppDatabase db;
  final SecureCredentialStore secureStore;

  const AiQuickAddConfigRepository({
    required this.db,
    required this.secureStore,
  });

  Future<QuickAddConfig> load() async {
    final enabledSetting = await _readSetting(aiQuickAddEnabledKey);
    final providerSetting = await _readSetting(aiQuickAddProviderKey);
    final localeSetting = await _readSetting(quickAddSpeechLocaleKey);
    final provider = AiQuickAddProvider.fromCode(providerSetting);
    final apiKey = await readApiKey(provider: provider);

    return QuickAddConfig(
      aiEnabled: enabledSetting == 'true',
      provider: provider,
      hasApiKey: apiKey != null && apiKey.trim().isNotEmpty,
      speechLocale: QuickAddSpeechLocale.fromCode(localeSetting),
    );
  }

  Future<void> setAiEnabled(bool enabled) async {
    await _writeSetting(aiQuickAddEnabledKey, enabled ? 'true' : 'false');
  }

  Future<void> setProvider(AiQuickAddProvider provider) async {
    await _writeSetting(aiQuickAddProviderKey, provider.code);
  }

  Future<void> setSpeechLocale(QuickAddSpeechLocale locale) async {
    await _writeSetting(quickAddSpeechLocaleKey, locale.code);
  }

  Future<AiQuickAddProvider> readProvider() async {
    final providerSetting = await _readSetting(aiQuickAddProviderKey);
    return AiQuickAddProvider.fromCode(providerSetting);
  }

  Future<String?> readApiKey({AiQuickAddProvider? provider}) async {
    final target = provider ?? await readProvider();
    final key = await secureStore.read(target.secretStorageKey);
    if (key == null || key.trim().isEmpty) return null;
    return key.trim();
  }

  Future<void> saveApiKey(
    String apiKey, {
    AiQuickAddProvider? provider,
  }) async {
    final target = provider ?? await readProvider();
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await deleteApiKey(provider: target);
      return;
    }
    await secureStore.write(target.secretStorageKey, trimmed);
  }

  Future<void> deleteApiKey({AiQuickAddProvider? provider}) async {
    final target = provider ?? await readProvider();
    await secureStore.delete(target.secretStorageKey);
  }

  Future<String?> _readSetting(String key) async {
    final row = await (db.select(db.appSettingsTable)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> _writeSetting(String key, String value) async {
    await db.into(db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion.insert(key: key, value: value),
        );
  }
}
