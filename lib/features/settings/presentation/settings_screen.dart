import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/app_routes.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/quick_add_providers.dart';
import 'package:paydial/core/providers/reminder_provider.dart';
import 'package:paydial/core/providers/theme_provider.dart';
import 'package:paydial/features/settings/presentation/settings_providers.dart';
import 'package:paydial/features/settings/presentation/pages/about_settings_page.dart';
import 'package:paydial/features/settings/presentation/pages/backup_export_settings_page.dart';
import 'package:paydial/features/settings/presentation/pages/budget_money_settings_page.dart';
import 'package:paydial/features/settings/presentation/pages/language_appearance_settings_page.dart';
import 'package:paydial/features/settings/presentation/pages/quick_add_settings_page.dart';
import 'package:paydial/features/settings/presentation/pages/reminders_settings_page.dart';
import 'package:paydial/features/settings/presentation/pages/security_settings_page.dart';
import 'package:paydial/features/settings/presentation/widgets/backup_nudge_card.dart';
import 'package:paydial/features/settings/presentation/widgets/settings_nav_tile.dart';
import 'package:paydial/features/settings/presentation/widgets/settings_page_scaffold.dart';

/// Settings hub: a short list of groups, each opening its own page.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> open(Widget page) async {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      // Some pages change state that has no reactive provider (PIN, biometrics).
      ref.invalidate(settingsSecuritySummaryProvider);
      ref.invalidate(lastBackupAtProvider);
    }

    final l10n = context.l10n;
    final isArabic = l10n.isArabic;
    String join(List<String?> parts) =>
        parts.whereType<String>().where((p) => p.isNotEmpty).join(' · ');

    final startDay = ref.watch(budgetCycleStartDayProvider).asData?.value;
    final currency = ref.watch(primaryCurrencyProvider);
    final budgetSummary = join([
      startDay == null
          ? null
          : startDay == 1
          ? l10n.calendarMonth
          : l10n.settingsCycleSummary(startDay),
      currency.displayLabel(isArabic: isArabic),
    ]);

    final themeLabel = switch (ref.watch(themeModeProvider)) {
      ThemeMode.light => l10n.themeLight,
      ThemeMode.dark => l10n.themeDark,
      ThemeMode.system => l10n.themeSystem,
    };
    final appearanceSummary = join([
      isArabic ? l10n.arabicLanguage : l10n.englishLanguage,
      themeLabel,
    ]);

    final security = ref.watch(settingsSecuritySummaryProvider).asData?.value;
    final securitySummary = security == null
        ? null
        : join([
            security.pinEnabled ? l10n.pinOnSummary : l10n.pinOffSummary,
            if (security.biometricsEnabled) l10n.biometricOnSummary,
          ]);

    final lastBackup = ref.watch(lastBackupAtProvider);
    final backupSummary = lastBackup.hasValue
        ? l10n.backupAgeLabel(lastBackup.value, DateTime.now())
        : null;
    final showNudge =
        lastBackup.hasValue &&
        shouldShowBackupNudge(
          hasData: ref.watch(hasTransactionsProvider).asData?.value ?? false,
          lastBackup: lastBackup.value,
          now: DateTime.now(),
        );

    final version = ref.watch(appVersionProvider).asData?.value;

    final reminder = ref.watch(dailyReminderProvider);
    final reminderSummary = reminder.isEnabled
        ? l10n.reminderSummary(reminder.formattedTime)
        : l10n.statusOff;

    final quickAddConfig = ref.watch(quickAddConfigProvider).asData?.value;
    final quickAddSummary = (quickAddConfig?.isAiReady ?? false)
        ? l10n.settingsQuickAddSubtitleAi(quickAddConfig!.provider.displayName)
        : l10n.settingsQuickAddSubtitleOffline;

    return SettingsPageScaffold(
      title: context.l10n.settingsTitle,
      children: [
        if (showNudge) ...[
          BackupNudgeCard(
            ageLabel: backupSummary ?? '',
            onBackUp: () => open(const BackupExportSettingsPage()),
          ),
          const SizedBox(height: 16),
        ],
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SettingsNavTile(
                key: const ValueKey('settings_nav_budget_money'),
                icon: Icons.calendar_month_outlined,
                title: context.l10n.settingsBudgetMoneyTitle,
                summary: budgetSummary,
                onTap: () => open(const BudgetMoneySettingsPage()),
              ),
              const Divider(height: 1),
              SettingsNavTile(
                key: const ValueKey('settings_nav_language_appearance'),
                icon: Icons.palette_outlined,
                title: context.l10n.settingsLanguageAppearanceTitle,
                summary: appearanceSummary,
                onTap: () => open(const LanguageAppearanceSettingsPage()),
              ),
              const Divider(height: 1),
              SettingsNavTile(
                key: const ValueKey('settings_nav_security'),
                icon: Icons.lock_outline,
                title: context.l10n.settingsPrivacySecurityTitle,
                summary: securitySummary,
                onTap: () => open(const SecuritySettingsPage()),
              ),
              const Divider(height: 1),
              SettingsNavTile(
                key: const ValueKey('settings_nav_reminders'),
                icon: Icons.notifications_none_rounded,
                title: context.l10n.settingsRemindersTitle,
                summary: reminderSummary,
                onTap: () => open(const RemindersSettingsPage()),
              ),
              if (!isArabic) ...[
                const Divider(height: 1),
                SettingsNavTile(
                  key: const ValueKey('settings_nav_quick_add'),
                  icon: Icons.mic_none_rounded,
                  title: context.l10n.settingsQuickAddTitle,
                  summary: quickAddSummary,
                  onTap: () => open(const QuickAddSettingsPage()),
                ),
              ],
              const Divider(height: 1),
              SettingsNavTile(
                key: const ValueKey('settings_nav_backup'),
                icon: Icons.save_alt_rounded,
                title: context.l10n.settingsBackupExportTitle,
                summary: backupSummary,
                onTap: () => open(const BackupExportSettingsPage()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SettingsNavTile(
                key: const ValueKey('settings_nav_guide'),
                icon: Icons.explore_outlined,
                iconColor: context.primaryColor,
                title: l10n.settingsAppGuideTitle,
                summary: l10n.settingsAppGuideSubtitle,
                onTap: () => Navigator.pushNamed(context, AppRoutes.guide),
              ),
              const Divider(height: 1),
              SettingsNavTile(
                key: const ValueKey('settings_nav_about'),
                icon: Icons.info_outline_rounded,
                iconColor: context.textSecondary,
                title: l10n.aboutTitle,
                summary: version == null ? null : l10n.versionLabel(version),
                onTap: () => open(const AboutSettingsPage()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
