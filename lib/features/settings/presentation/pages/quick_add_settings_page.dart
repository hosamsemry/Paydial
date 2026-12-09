import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/quick_add_providers.dart';
import 'package:paydial/features/quick_add/data/ai_quick_add_config_repository.dart';
import 'package:paydial/features/quick_add/domain/ai_quick_add_contract.dart';
import 'package:paydial/features/settings/presentation/widgets/settings_page_scaffold.dart';

class QuickAddSettingsPage extends ConsumerStatefulWidget {
  const QuickAddSettingsPage({super.key});

  @override
  ConsumerState<QuickAddSettingsPage> createState() =>
      _QuickAddSettingsPageState();
}

class _QuickAddSettingsPageState extends ConsumerState<QuickAddSettingsPage> {
  final _keyController = TextEditingController();
  bool _obscureKey = true;
  bool _isTesting = false;
  bool _isSavingKey = false;
  bool? _lastTestOk;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _selectProvider(AiQuickAddProvider provider) async {
    _keyController.clear();
    setState(() => _lastTestOk = null);
    await ref.read(quickAddConfigProvider.notifier).setProvider(provider);
  }

  Future<void> _saveApiKey() async {
    final key = _keyController.text.trim();
    if (key.isEmpty || _isSavingKey) return;
    setState(() {
      _isSavingKey = true;
      _lastTestOk = null;
    });
    try {
      await ref.read(quickAddConfigProvider.notifier).saveApiKey(key);
      _keyController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(context.l10n.quickAddSettingsApiKeySaved),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSavingKey = false);
    }
  }

  Future<void> _testApiKey(AiQuickAddProvider provider) async {
    if (_isTesting) return;
    setState(() {
      _isTesting = true;
      _lastTestOk = null;
    });
    try {
      var candidate = _keyController.text.trim();
      if (candidate.isEmpty) {
        candidate = await ref
                .read(aiQuickAddConfigRepositoryProvider)
                .readApiKey(provider: provider) ??
            '';
      }
      final ok = await ref
          .read(activeAiQuickAddParserProvider)
          .testApiKey(candidate);
      if (!mounted) return;
      setState(() => _lastTestOk = ok);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            ok
                ? context.l10n.quickAddSettingsTestSuccess(provider.displayName)
                : context.l10n.quickAddSettingsTestFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  Future<void> _removeApiKey() async {
    await ref.read(quickAddConfigProvider.notifier).deleteApiKey();
    _keyController.clear();
    if (!mounted) return;
    setState(() => _lastTestOk = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(context.l10n.quickAddSettingsKeyRemoved),
      ),
    );
  }

  String _speechLocaleLabel(BuildContext context, QuickAddSpeechLocale locale) {
    final l10n = context.l10n;
    return switch (locale) {
      QuickAddSpeechLocale.auto => l10n.quickAddSpeechLocaleAuto,
      QuickAddSpeechLocale.arabicEgypt => l10n.quickAddSpeechLocaleArEg,
      QuickAddSpeechLocale.arabicSaudi => l10n.quickAddSpeechLocaleArSa,
      QuickAddSpeechLocale.englishUs => l10n.quickAddSpeechLocaleEnUs,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isArabic = l10n.isArabic;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final configAsync = ref.watch(quickAddConfigProvider);
    final config = configAsync.asData?.value ?? const QuickAddConfig();
    final provider = config.provider;

    return SettingsPageScaffold(
      title: l10n.settingsQuickAddTitle,
      children: [
        // Section 1: Voice recognition language (English app language only)
        if (isEnglish) ...[
          Text(
            l10n.quickAddSettingsSpeechSection,
            style: context
                .captionStyle(color: context.textSecondary)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.quickAddSettingsSpeechLanguage,
                    style: (context.textTheme.titleSmall ?? const TextStyle())
                        .copyWith(color: context.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final locale in QuickAddSpeechLocale.values)
                        ChoiceChip(
                          label: Text(_speechLocaleLabel(context, locale)),
                          selected: config.speechLocale == locale,
                          onSelected: (_) {
                            ref
                                .read(quickAddConfigProvider.notifier)
                                .setSpeechLocale(locale);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Section 2: Opt-in BYOK Cloud AI
        Text(
          l10n.quickAddSettingsAiSection,
          style: context
              .captionStyle(color: context.textSecondary)
              .copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Provider picker
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.quickAddSettingsProviderLabel,
                      style: (context.textTheme.titleSmall ?? const TextStyle())
                          .copyWith(color: context.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in AiQuickAddProvider.values)
                          ChoiceChip(
                            key: ValueKey('quick_add_provider_${p.code}'),
                            label: Text(p.displayName),
                            selected: provider == p,
                            onSelected: (_) => _selectProvider(p),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const ValueKey('quick_add_ai_toggle'),
                secondary: Icon(
                  Icons.auto_awesome_rounded,
                  color: config.isAiReady
                      ? context.primaryColor
                      : context.textSecondary,
                ),
                title: Text(
                  l10n.quickAddSettingsAiToggleTitle(provider.displayName),
                ),
                subtitle: Text(l10n.quickAddSettingsAiToggleSubtitle),
                value: config.aiEnabled,
                onChanged: config.hasApiKey
                    ? (val) {
                        ref
                            .read(quickAddConfigProvider.notifier)
                            .setAiEnabled(val);
                      }
                    : null,
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Privacy notice banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.surfaceVariantColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: context.primaryColor,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.quickAddSettingsPrivacyBody(
                                provider.serviceName,
                              ),
                              style: context.captionStyle(
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (config.hasApiKey) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                            color: context.incomeColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.quickAddSettingsApiKeySaved,
                              style: context
                                  .captionStyle(color: context.incomeColor)
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextField(
                      key: const ValueKey('quick_add_api_key_field'),
                      controller: _keyController,
                      obscureText: _obscureKey,
                      autocorrect: false,
                      enableSuggestions: false,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.quickAddSettingsApiKeyLabel(
                          provider.displayName,
                        ),
                        hintText:
                            isArabic ? provider.keyHintAr : provider.keyHintEn,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureKey
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _obscureKey = !_obscureKey),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          key: const ValueKey('quick_add_save_key_btn'),
                          onPressed: _isSavingKey ? null : _saveApiKey,
                          child: Text(l10n.quickAddSettingsSaveKey),
                        ),
                        OutlinedButton(
                          key: const ValueKey('quick_add_test_key_btn'),
                          onPressed: (_isTesting ||
                                  (!config.hasApiKey &&
                                      _keyController.text.trim().isEmpty))
                              ? null
                              : () => _testApiKey(provider),
                          child: Text(
                            _isTesting
                                ? l10n.quickAddSettingsTesting
                                : l10n.quickAddSettingsTestKey,
                          ),
                        ),
                        if (config.hasApiKey)
                          TextButton(
                            key: const ValueKey('quick_add_remove_key_btn'),
                            onPressed: _removeApiKey,
                            style: TextButton.styleFrom(
                              foregroundColor: context.expenseColor,
                            ),
                            child: Text(l10n.quickAddSettingsRemoveKey),
                          ),
                      ],
                    ),

                    if (_lastTestOk != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _lastTestOk!
                            ? l10n.quickAddSettingsTestSuccess(
                                provider.displayName,
                              )
                            : l10n.quickAddSettingsTestFailed,
                        style: context
                            .captionStyle(
                              color: _lastTestOk!
                                  ? context.incomeColor
                                  : context.expenseColor,
                            )
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
