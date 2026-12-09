# CLAUDE.md — Paydial

Project context for coding agents. Keep this updated when architecture changes.

## What it is
**Paydial** (Arabic «باي دايل», formerly SpendWise / `money_tracker`) is an offline-first personal finance + **cycle budgeting** app for mobile (Android + iOS; desktop/web scaffolds removed), built with Flutter. It has one user, no backend and no telemetry, and all data stays in a local **SQLCipher-encrypted SQLite** database. It's bilingual (English / Arabic with RTL). The target market is Egypt/GCC, with EGP as the default currency.

- Dart package: `paydial` · App label: `Paydial` · App ID (Android `applicationId` / iOS bundle ID): `com.paydial.app`, permanent once on Google Play. Earlier IDs were `com.spendwise.app` (until 2026-11-28, app called SpendWise) and `com.personal.money_tracker` (until 2026-11-25). Each is a separate app on devices, so moving over means backup → install → restore.
- **Old names that must stay**:
  - Database filename stays `money_tracker.sqlite` so existing installs upgrade seamlessly.
  - Legacy v1 PIN salt stays `money_tracker_salt_v1` (`_legacyPinSalt` in `security_service.dart`).
  - Backups from SpendWise/`money_tracker` must keep restoring (`compatibleAppNames` in `backup_data.dart`), the encrypted-backup format id stays `spendwise-encrypted-backup` (golden test), and `ExportFileStore`'s legacy cleanup still matches `SpendWise_*`/`spendwise_*` files.
  - The Android release keystore file/alias keep their `spendwise` names.
- Version is in `pubspec.yaml` (currently `2.3.0+13`). Dart SDK `^3.10.4`.
- `money_tracker_app_spec.md` is the original product spec. The app has since grown far past it (Arabic, multi-currency, accounts/transfers, savings vault/goals, offline smart coach, SQLCipher), so **the code is the source of truth**.
- `README.md` is the public, marketing-style overview.

## Commands
```bash
flutter pub get
dart run build_runner build --force-jit      # after editing any Drift table / AppDatabase (AOT mode fails on Dart 3.10+ build hooks)
flutter gen-l10n                             # after editing lib/l10n/app_en.arb or lib/l10n/app_ar.arb
flutter test                                 # full suite
flutter test test/features/bills/            # single folder/file
flutter analyze
flutter build apk --release --target-platform android-arm64 --split-per-abi --obfuscate --split-debug-info=build/symbols
tool/build_release.sh                        # same build, then copies it to build/releases/Paydial-<version>-arm64.apk
```
- Tests use an in-memory Drift DB plus Linux system sqlite (`test/test_helper.dart` → `setupTestSqlite()`, which needs `libsqlite3.so`). `test/flutter_test_config.dart` points `path_provider` at a temp folder and installs an in-memory `FlutterSecureStorage` mock for every test (widget tests that isolate PIN state across cases override `secureCredentialStoreProvider` with a fresh `InMemorySecureCredentialStore()`). Real file I/O (e.g. a restore, which writes a safety snapshot) never completes under `testWidgets`' fake clock: wrap it in `tester.runAsync`.
- **Release signing & R8**: `android/app/build.gradle.kts` reads `android/key.properties` (gitignored; keys `storePassword`, `keyPassword`, `keyAlias`, `storeFile`). The keystore is `~/keystores/spendwise-release.jks` (alias `spendwise`, cert SHA-256 `59:D7:2A:CC:…:44:13`) and lives outside the repo. If `key.properties` is missing, release builds fail on purpose—never fall back to debug signing. Release builds enforce `isMinifyEnabled = true` and `isShrinkResources = true` with `android/app/proguard-rules.pro`.
- **Always build releases the same way** (split arm64, command above; ~27 MB with bundled SQLCipher native libs). `--split-per-abi` sets `versionCode = ABI offset + build number` (arm64 → `2000 + n`), while a universal `flutter build apk` uses `n` alone. Installing a universal build over a split one is a downgrade and Android says "App not installed". Bump `version:` in `pubspec.yaml` for every release you install over an older one.
- **Settings UX rules**: keep the hub short. New options go on the matching sub-page, and the hub row's summary in `settings_screen.dart` should show the new value. No developer or troubleshooting tools in the UI. Hub providers pause while a sub-page covers the hub and resume mid-frame on return, so **don't chain hub FutureProviders on each other** (that throws "setState during build"); combine independent providers in the widget instead.
- **Branding**: the Paydial mark (a P whose bowl is a dial, needle at 1:30, notched rim) is vector source in `tool/branding/mark.svg` (+ `mark_mono.svg` for the themed-icon layer). `python3 tool/branding/render.py` (needs Chrome + ImageMagick) regenerates every launcher mipmap, splash `launch_image`s, and `assets/images/*`. Edit the SVGs and re-render; never hand-edit the PNGs.
- `*.apk` files are gitignored; `tool/build_release.sh` outputs to `build/releases/`.

## Stack
Flutter (Material 3) · **Riverpod 3** (`flutter_riverpod`, using `Notifier`/`AsyncNotifier`/`FutureProvider`, no codegen) · **Drift** (`sqlcipher_flutter_libs` `>=0.6.0 <0.7.0` + `sqlite3`) · **Security**: `cryptography` (PBKDF2-HMAC-SHA256 & AES-256-GCM), `flutter_secure_storage` (Keystore/Keychain), `local_auth` (biometrics) · **Voice & Optional BYOK AI**: `speech_to_text`, `http` · `flutter_local_notifications` + `timezone` · `share_plus`, `file_picker`, `path_provider` · `intl` + `flutter gen-l10n` (`.arb`) · `uuid`. Fonts: `Outfit` (EN) + `IBM Plex Sans Arabic` (AR).

## Layout (feature-sliced, "clean-ish" architecture)
```
lib/
  main.dart                     App root: ProviderScope, lifecycle observer, AppRoutes.onGenerateRoute, gating (lock → language → cycle setup → shell)
  app/                          MainNavigationShell (IndexedStack, 4 tabs), AppRoutes (centralized named routes), FloatingDockNavBar,
                                CycleSelectorBar, AppErrorState, AppSkeleton, theme/app_theme.dart (Quiet Editorial Pine light+dark)
  l10n/                         ARB catalogs (app_en.arb, app_ar.arb) with ICU pluralization (600+ keys)
  core/
    database/                   AppDatabase (schemaVersion 8), tables/*, database_encryption.dart (SQLCipher key + plaintext migration),
                                pre_upgrade_snapshot.dart, connection/connection.dart (money_tracker.sqlite in app docs dir)
                                app_database.g.dart is GENERATED — never hand-edit
    date/                       BudgetCycle value object + BudgetCycleCalculator (pure) + BudgetCycleTimeline (recorded cycles + computed gaps)
    money/                      Money (int minor units) + AppCurrency enum, MathExpressionEvaluator (exact rational calculator in amount fields)
    localization/               generated/ (flutter gen-l10n output) + app_localizations.dart (barrel + AppLocalizationsX helpers + context.l10n)
    notifications/              INotificationService / NotificationService (threshold alerts, cycle-start reminder, daily evening reminder)
    providers/                  Shared Riverpod providers (db, repos, accounts, bills, cycles, transactions, savings, presets, currency, theme, language…)
    security/                   SecurityService (PBKDF2 PIN + monotonic lockout), SecureCredentialStore (Keystore/Keychain),
                                MonotonicClock (elapsedRealtimeMs), BiometricService, PrivacyCover, PinLockScreen
  features/<name>/{data,domain,presentation}/
    accounts/     Multi-wallet & bank accounts (`Account`, `AccountTransfer`), `AccountRepository` (live balances),
                  `AccountsScreen` (CRUD + transfers), `AccountsSummaryCard` (dashboard wealth row)
    bills/        Recurring bills & subscriptions (confirm-first): `BillSchedule` (pure dates), `RecurringBillRepository`,
                  `BillService`, `LocalBillReminderScheduler`, `BillsScreen`, `DueBillsCard`
    backup/       AES-256-GCM encrypted JSON full-DB export/import (`BackupService`, `BackupCrypto`, `BackupData` with strict row validation,
                  encrypted `SafetySnapshotStore`), optional keep-current-PIN on restore
    budgets/      Manage hub (`BudgetsScreen` + `ExpenseEnvelopesList` / `IncomeSourcesList` + Bills/Goals/Accounts/Presets quick-access strip),
                  `BudgetCycleRepository`, `BudgetCalculationService` (pure), `ThresholdMonitor`, `BudgetAutoTunerService` (pure),
                  `CycleSummaryScreen`, `InitialCycleSetupScreen` (onboarding: start day + currency)
    categories/   `Category` model (expense|income), `CategoryRepository` (seeding, archive, delete, selection-frequency sort)
    dashboard/    Streamlined `DashboardScreen` (Hero card, Quick Presets, Priority Alert Deck, Payday Forecast + Smart Nudge,
                  side-by-side Savings Vault & Accounts wealth row, labeled Summary button + Settings)
    export/       `CsvExportService` (UTF-8 BOM, explicit `defaultCurrency` injection, per-row `Currency` column, formula-injection escaping)
    onboarding/   `LanguageSelectionScreen`
    presets/      1-tap transaction presets (`TransactionPreset`, `PresetRepository`, management screen)
    quick_add/    Natural-language & voice quick-add (`QuickAddDraft`, `OfflineQuickAddParser` with EN/AR/dialect/quantity-vs-price scoring,
                  `LocalCategoryPredictor`, opt-in BYOK `GeminiQuickAddParser` + `OpenAiCompatibleQuickAddParser` [OpenAI/DeepSeek/Groq],
                  `HybridQuickAddParser`, `SpeechToTextCaptureService`, `AiQuickAddConfigRepository`, `QuickAddSheet`, `QuickAddFabColumn`)
    reports/      "Insights" tab: `SmartNudgeRepository` (data), `ReportsScreen` decomposed into `report_*.dart` section widgets,
                  cash-flow bar chart, animated category donut chart, cycle-over-cycle (hand-drawn, no chart lib),
                  `CycleForecastService` + `PaydayForecastCard`, `SpendingPatternService` + `SmartNudgesCard`
    savings/      `SavingsVaultRepository` (movement ledger), `SavingsGoalRepository`, `SavingsGoalService`, `SavingsPlanner` (pure),
                  `SavingsSyncService`, `CycleCloseoutCard`, `GoalsScreen`, `SavingsVaultCard`
    settings/     `SettingsScreen` = short hub (backup nudge card + live-summary rows opening `presentation/pages/*`:
                  budget_money, language_appearance, security, reminders, quick_add [EN-only], backup_export, about)
    transactions/ `TransactionModel` (with `currencyCode`, `accountId`), `TransactionRepository`, `TransactionService`,
                  `TransactionsScreen` (`TransactionsListView`, `FilteredSummaryBar`, `TransactionsFilterSheet`), editorial `AddEditTransactionDialog`
android/app/src/main/kotlin/com/paydial/app/
    MainActivity.kt             FlutterFragmentActivity (for local_auth), `com.paydial.app/privacy` + `com.paydial.app/security` (`elapsedRealtimeMs`)
ios/Runner/
    AppDelegate.swift           `com.paydial.app/security` (`CLOCK_MONOTONIC_RAW` `elapsedRealtimeMs`)
```
Nav tabs (index order): 0 Dashboard, 1 Transactions, 2 Manage (Budgets), 3 Insights (Reports). Switch tabs via `currentNavigationIndexProvider`.

## Data model (Drift, `core/database/tables/`)
| Table | Notes |
|---|---|
| `categories` | id (uuid text), name, color (hex), icon, `default_budget_minor`, `is_active`, `type` ('expense'/'income'). `UNIQUE(name NOCASE, type)` |
| `budget_cycles` | id = uuid (in-memory `BudgetCycle.id` is `"start_end"`, stored rows use UUIDs — look up by date with `getCycleForDateOrNull`), `start_date` unique, `end_date` (ISO text dates) |
| `category_budgets` | per-cycle allocation snapshot `(cycle_id, category_id)` unique, `budget_amount_minor` |
| `transactions` | type ('income'/'expense'), `amount_minor` > 0, `currency_code` (nullable, persisted per tx & backfilled on v8 upgrade), `account_id` (nullable FK → `accounts.id`, ON DELETE SET NULL), `category_id` (nullable, ON DELETE SET NULL), **`category_name` denormalized** so history survives category deletion, `transaction_date` 'YYYY-MM-DD', note |
| `accounts` | id, name, type ('cash'/'bank'/'card'/'wallet'), `currency_code` (default 'EGP'), `opening_balance_minor`, icon, `is_default`, `is_archived` |
| `account_transfers` | id, `from_account_id` + `to_account_id` (FK → `accounts.id`, ON DELETE RESTRICT, CHECK `from != to`), `amount_minor` > 0, `currency_code`, `transfer_date` 'YYYY-MM-DD', note. Separate from `transactions` so transfers never inflate cycle income/expenses |
| `notification_events` | de-dupes threshold alerts: `(cycle, category, 'reached_80_percent'/'over_budget')` unique |
| `app_settings` | key/value store for non-sensitive preferences and small state (see keys below) |
| `transaction_presets` | quick-log shortcuts, `display_order` |
| `recurring_bills` | title, type, `category_id` (SET NULL) + denormalized `category_name`, `amount_minor` (estimate if `is_variable`), frequency ('weekly'/'monthly'/'yearly'/'every_cycle'), `anchor_date`, `remind_days_before` (null = off), `is_active`, `paused_at`, `amount_set_at` |
| `bill_occurrences` | handled due dates: `(bill_id, due_date)` unique, status 'paid'/'skipped', `transaction_id` (ON DELETE CASCADE, so deleting the payment makes the date unpaid again). Due dates without a row are unpaid |
| `savings_goals` | name, icon key, `target_minor`, `target_date` (nullable), `monthly_plan_minor`, `priority` (lower first), `achieved_at` |
| `savings_movements` | **the vault ledger**: signed `amount_minor`, kind ('opening'/'sweep'/'deposit'/'withdraw'/'transfer'), `goal_id` (null = Unassigned; ON DELETE SET NULL), `group_id` (undone together; sweeps use `sweep:<cycleId>`), `cycle_id` for sweeps |

- Dates are stored as ISO strings with ASCII digits. Use `BudgetCycleCalculator.formatDate/parseDate`, which normalize Arabic/Persian digits.
- Migrations go in `AppDatabase.migration.onUpgrade` with `if (from < N)` blocks. Bump `AppDatabase.currentSchemaVersion`, then run `dart run build_runner build --force-jit`. `PRAGMA foreign_keys = ON` and the transaction indexes are applied in `beforeOpen`.
- When changing the schema, also update **BackupService/BackupData** (backup = all tables + row validation) and the upgrade tests in `test/core/database/`.
- **Restore is verbatim**: never substitute defaults for saved budgets, because past cycles are frozen snapshots. `syncCategoriesForCycle` only *adds* rows for missing categories and never changes existing budgets, including zeros.
- **Restore is undoable**: `BackupService.restoreFromBackup` first saves the current data as an **AES-256-GCM encrypted safety snapshot** (`SafetySnapshotStore`, app support dir `safety_snapshots/`, keyed with the device Keystore/Keychain DB key when `secureStore` is provided, last 3 kept) and aborts if that fails. `undoLastRestore` decrypts and restores verbatim (`last_backup_at` kept) and deletes the snapshot. Separately, `openConnection` keeps a raw copy before any schema upgrade (`snapshotBeforeUpgrade`, `safety_snapshots/pre_upgrade_v<N>_<time>.sqlite`, last 2 kept, kept encrypted for SQLCipher DBs). Add-column upgrade steps must skip columns that already exist.

`app_settings` keys (non-sensitive): `last_backup_at` (device-local, kept on restore), `app_language`, `theme_mode`, `primary_currency`, `budget_cycle_start_day`, `biometrics_enabled`, `daily_reminder_enabled`, `daily_reminder_time`, `category_selection_counts` (JSON map), `dismissed_smart_nudges` (JSON list of dismissed nudge IDs), `quick_add_ai_enabled`, `quick_add_ai_provider` (`gemini`|`openai`|`deepseek`|`groq`), `quick_add_speech_locale`, `savings_vault_*` (`last_swept_cycle_id`, `last_sweep_amount_minor`, `last_swept_at`, `swept_cycles`, `dismissed_cycles`).

`SecureCredentialStore` keys (Keystore/Keychain — never persisted in SQLite): `db_encryption_key`, `pin_enabled`, `pin_hash`, `pin_failed_attempts`, `pin_lockout_until`, `pin_lockout_mono_start_ms`, `pin_lockout_mono_until_ms`, `quick_add_gemini_api_key`, `quick_add_openai_api_key`, `quick_add_deepseek_api_key`, `quick_add_groq_api_key`. Legacy `pin_*` rows found in `app_settings` are transparently migrated and scrubbed on first read.

## Core domain rules (don't break these)
- **Money is always int minor units** (`Money.fromMinorUnits`, `inMinorUnits`). Never use doubles for amounts. Max is 999,999,999 major units. `Money.parse` accepts Arabic digits and currency symbols.
  - Separators go through `Money.normalizeSeparators`: 3-digit groups are thousands, a lone comma plus 1–2 digits is a decimal point, and when both appear the last one is the decimal. Ambiguous input is rejected, never guessed.
  - The amount calculator (`MathExpressionEvaluator`) uses exact rationals and rounds once, half away from zero. Don't reintroduce doubles.
- **Currency**: `primaryCurrencyProvider` drives display currency (`EGP`, `SAR`, `AED`, `USD`, `EUR`, `GBP`, `NONE = plain numbers`) and calls `Money.applyCurrency()` for localized formatting. Every transaction persists its own `currency_code` (backfilled from `primary_currency` on v8 upgrade / pre-v8 restore), and `CsvExportService` receives explicit `defaultCurrency` and exports a per-row `Currency` column so historical transactions never silently change currency.
- **Accounts & Transfers**: `AccountRepository.getAccountsWithBalances` computes each account's live balance as `openingBalance + income(accountId) − expense(accountId) + transfersIn − transfersOut`. Mixed-currency account totals are grouped per currency (never summed across currencies). Transfers live in `account_transfers` and never touch `transactions`, budgets, or forecasts.
- **Budget cycles**: start day is user-chosen (1–31; `null` until onboarding sets it via `InitialCycleSetupScreen`). `startDay == 1` means calendar month; otherwise day N to day N−1 of the next month, **clamped** for short months and leap years. Cycles are created lazily and idempotently by `getOrCreateCycleForDate`, snapshotting each category's `defaultBudget`. Past cycles are frozen snapshots. **Cycles never overlap**:
  - Changing the start day calls `realignCyclesOnStartDayChange` (truncates straddling cycle and prorates its budgets, moves cycles starting inside the new current cycle, moves "every cycle" bill occurrences, deletes future cycles on the old schedule, then re-syncs Savings, alerts, and bill reminders).
  - "The previous cycle" is `getPreviousRecordedCycle` / `previousCycleProvider`; never `calculator.getPreviousCycle`. History comes from `BudgetCycleTimeline`.
- **Savings auto-budget**: a "Savings"/"مدخرات" expense category gets budget = `max(0, totalIncome − Σ other budgets)`. `TransactionService` re-syncs it on transaction writes, including the old cycle when income moves cycles or changes type. Budget/category edits must call `SavingsSyncService.syncSavingsBudgetForCycle` themselves.
- **Quick Add & opt-in BYOK AI**: English-only UI entry points (single `+` FAB via `QuickAddFabColumn` where tap opens `AddEditTransactionDialog` with a prominent `[Voice]` header pill and long-press in English jumps straight to `QuickAddSheet`; hidden in Arabic along with `settings_nav_quick_add`). Always confirm-first (`QuickAddSheet` → 1-tap Save w/ Undo via `TransactionService.add` or handoff to `AddEditTransactionDialog(initialDraft: ...)`). Bare `cash`/`كاش`/`نقدي`/`none` and unmentioned accounts always resolve to `accountId: null` (*None*), matching `AddEditTransactionDialog`. BYOK cloud parsers (`GeminiQuickAddParser`, `OpenAiCompatibleQuickAddParser`) send only `{utterance, locale, today, defaultCurrency, expenseCategories, incomeCategories, accounts}` (never balances, history, DB IDs, or Savings), re-validate every amount through `Money.parse`, keep API keys strictly in `SecureCredentialStore`, and fall back silently to `OfflineQuickAddParser` on any error.
- **Daily safe-to-spend** (`todaySpendingSummaryProvider`) excludes the Savings envelope (`isSavingsCategoryName`) and subtracts `committedBills` (unpaid expense bills due by cycle end, overdue included). The pace is as of the start of today, and today's spending leaves out transfers into Savings and bill payments (`getBillPaymentTransactionIds`). Always count days with `BudgetCycleCalculator.calendarDaysBetween` (UTC), never local `difference().inDays` (Egypt DST makes a local day 23h).
- **Savings Vault & Goals**: balance is the sum of `savings_movements` (since schema 6; legacy `savings_vault_balance_minor` migrates via `migrateLegacyVaultBalance`). All goal/vault writes go through `SavingsGoalService`. No bucket may go below zero. **Taking money out of savings never writes a transaction or touches the cycle budget.**
- **Threshold alerts**: `BudgetAlertService.reevaluate(cycle, categoryIds?)` wraps `ThresholdMonitor.evaluateAndNotify` (80% and >100%). Fixed/bill categories (`ThresholdMonitor.isBillOrFixedCategory`) are excluded from threshold notifications and Dashboard alert cards.
- **Recurring bills are confirm-first**: all bill writes go through `BillService` (`billServiceProvider`). `pay` logs via `TransactionService.add` then records the occurrence; `undoPay` deletes the transaction (FK cascade clears the occurrence). Variable estimates derive from the latest paid occurrence on/after `amount_set_at`. UI callbacks that outlive their widget (snackbar Undo) must use `ProviderScope.containerOf`, not the widget's `ref`.
- **All transaction writes go through `TransactionService`** (`transactionServiceProvider`) using `add`/`update`/`delete`/`restore`. Never call `TransactionRepository` write methods from UI or other features.
- **Never construct `BudgetCycleRepository(db)` in app code**: use `budgetCycleRepositoryProvider`, which applies the user's start day.
- **Expense needs a category** (DB CHECK: `category_id` or `category_name`). Income category is optional.
- Deleting a category nulls `category_id` on transactions/presets (keeping `category_name`) and removes its budgets. Lifecycle reconcile unarchives all categories on each run.
- **Local smart coaching (pure, deterministic, 100% offline)**:
  - **Payday forecast (`CycleForecastService`)**: separates variable daily burn from fixed obligations (`isFixedExpenseCategoryName`, bill-linked categories, once-per-cycle categories over `>= 2` cycles, lump payments `>= 50%` of budget, Savings).
  - **Pattern detector (`SpendingPatternService`)**: detects hidden monthly bills, 1-tap preset candidates, pace anomalies, and Thu–Sat weekend habits. Dismissals persist via `SmartNudgeRepository` (`dismissed_smart_nudges`).
  - **Budget auto-tuner (`BudgetAutoTunerService`)**: compares current budgets against median spending over the last 2–3 full closed cycles, pairs overspenders/underspenders into zero-sum swaps, with verbatim Undo.

## State management pattern
- Repos and services are plain `Provider`s in `core/providers/database_providers.dart`, `account_providers.dart`, `bill_providers.dart`, `savings_providers.dart`, `preset_providers.dart`, and `transaction_providers.dart` (`transactionServiceProvider`). `budgetCycleRepositoryProvider` rebuilds when the start day changes.
- Read models are `FutureProvider`s that `ref.watch(refreshTriggerProvider)`. **After any write, call `ref.read(refreshTriggerProvider.notifier).trigger()`** to refresh the UI. There are no Drift streams.
- UI selection state: `selectedCycleProvider` (Manage/Insights/Summary), `dashboardCycleProvider` (hero card cycle switcher, null = current), plus transaction filters/sort in `transaction_providers.dart`.
- `isAppLockedProvider` gates the PIN overlay.

## App lifecycle (`main.dart`)
On start, and on resume from real background (paused/hidden → resumed; transient `inactive` is ignored):
1. Re-check the PIN lock.
2. Run `_reconcileLifecycle()` (once per calendar day on resume): seed default categories (by language), unarchive categories, get/create the current cycle, sync categories into it, sync the savings budget, schedule the cycle-start reminder, reschedule bill reminders, then trigger a refresh. Skipped until `budget_cycle_start_day` is configured.

## Security
- **Database encryption at rest**: SQLCipher via `sqlcipher_flutter_libs` (`>=0.6.0 <0.7.0`, NOT `0.7.0+eol` while on `sqlite3` v2). `DatabaseKeyManager` (`core/database/database_encryption.dart`) generates/persists a random 256-bit hex key (`db_encryption_key`) in `SecureCredentialStore`. `openConnection` configures `openCipherOnAndroid` on both main and Drift background isolates, runs `migratePlaintextDatabaseToSqlCipher` once for existing plaintext DBs (preserving `user_version` and verifying `PRAGMA integrity_check` before atomic swap), and executes `PRAGMA key = "x'<hex>'"` when SQLCipher is active.
- **App lock is an overlay**: `MaterialApp.builder` stacks `_LockOverlay` (its own Navigator + `PinLockScreen`) above the root Navigator whenever `isAppLockedProvider` is true. Never gate security by swapping `home`. While locked, `didPopRoute` swallows the back gesture. Nothing renders until the first PIN check completes, and the app locks on `paused`/`hidden`.
- **PIN hash**: stored in `SecureCredentialStore` (`pin_hash`) as `pbkdf2-sha256$<iterations>$<b64 salt>$<b64 hash>`:
  - Backed by `package:cryptography` (`Pbkdf2(macAlgorithm: Hmac.sha256())`) with a random 16-byte salt and 100k iterations (`SecurityService.defaultIterations`), compared in constant time.
  - Hashing runs in `Isolate.run`. Widget tests must inject `SecurityService(db, secureStore: ..., iterations: 1000, runInBackground: false)` via `securityServiceProvider.overrideWithValue`.
  - Legacy v1 hashes (hex SHA-256 of `"$pin:money_tracker_salt_v1"`) and legacy `app_settings` rows still verify, migrate to `SecureCredentialStore`, scrub SQLite, and re-hash on next unlock. Don't remove the legacy path.
- **Rate limiting**: always unlock/verify through `SecurityService.attemptPin`, never raw `verifyPin`, from UI:
  - 5 free attempts, then 30s doubling per failure, capped at 1h, stored in `SecureCredentialStore`.
  - Uses `MonotonicClock` (`com.paydial.app/security` → `SystemClock.elapsedRealtime()` on Android, `CLOCK_MONOTONIC_RAW` on iOS) so advancing the device wall clock cannot bypass an active lockout; falls back safely to wall-clock time (clamped to `maxLockout`) across reboots and re-anchors monotonic bounds.
  - A correct PIN, biometric unlock, or `setPin` clears failures. "Change PIN" requires the current PIN first.
- Biometric unlock goes through `local_auth` and requires `FlutterFragmentActivity`.
- **Recent-apps privacy**: Android 13+ uses `setRecentsScreenshotEnabled(false)` in `MainActivity`. Older versions draw `PrivacyCover` (`com.paydial.app/privacy` channel). `FLAG_SECURE` is not used so user screenshots still work.
- **No Android backup**: `allowBackup=false` plus `res/xml/data_extraction_rules.xml` excludes everything from cloud backup **and** device transfer.
- **Encrypted backups**: `BackupCrypto` (`features/backup/data/backup_crypto.dart`) uses AES-256-GCM from `package:cryptography` with header AAD and PBKDF2-SHA256 (600k iterations, capped at 5M on read; envelope format `spendwise-encrypted-backup`). Password protection is on by default; plain backups still import. `BackupData.fromJson` validates envelope version 1 and required fields/types per table before touching the DB. A golden v1 envelope test must keep passing.
- **Export files**: write through `ExportFileStore` (cache `exports/` folder, pruned after 1h). Never write exports to Documents.
- **CSV**: free-text cells go through `_escapeText` (prefixes `= + - @ \t \r` with `'`). Never pass numeric cells through it.
- **SQL**: use Drift expressions or bound variables, never string-built `CustomExpression`s.

## Conventions
- **Localization**: every user-visible string lives in `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb` (run `flutter gen-l10n`), with ICU plural rules for Arabic counts and dynamic/currency helpers in `AppLocalizationsX` (`lib/core/localization/app_localizations.dart`). Access via `context.l10n.xxx` (or `lookupAppLocalizations(locale)` outside widget trees). Never hardcode user-facing strings.
- **Theme & Typography**: "Quiet Editorial Pine" (`lib/app/theme/app_theme.dart`) — single builder (`AppTheme._build`) produces both light and dark modes from `AppColors`/`AppColorsDark`. Canonical pine `#0E4D42` (light) / `#62D4BA` (dark); warm stone `#F5F4F0` / obsidian `#111315` surfaces; tabular numerals (`FontFeature.tabularFigures()`) globally; `Outfit` (EN) + `IBM Plex Sans Arabic` (AR); prefer `TextTheme` semantic styles and `context.xxxColor` getters—never hardcode `Color(0x…)`/`Colors.*` in widgets. Note: `ChipThemeData` uses `primaryLight` background + `primary` checkmark/label so `ChoiceChip` checkmarks stay high-contrast in both modes.
- **UI/UX standards**: use `context.reduceMotion` / `context.motionDuration(...)`, directional alignments (`AlignmentDirectional` / `EdgeInsetsDirectional`) and mirrored chevrons for RTL, 48×48dp touch targets and localized tooltips on icon-only buttons, `textInputAction` + `ScrollViewKeyboardDismissBehavior.onDrag` on forms, and `AppErrorState` (with Retry) instead of raw error strings.
- **Lints**: `analysis_options.yaml` enables `strict-raw-types`, `empty_catches`, `cancel_subscriptions`, `close_sinks`, `prefer_const_*`, `prefer_final_locals`, etc. Keep `flutter analyze` at 0 issues.
- Commits follow Conventional Commits (`feat(scope): …`, `fix`, `refactor`, `style`, `chore`, `docs`), split into focused commits by concern.
- Domain services (`BudgetCalculationService`, `BudgetCycleCalculator`, `Money`, `CycleForecastService`, `SpendingPatternService`, `BudgetAutoTunerService`, `SavingsPlanner`, `BillSchedule`) are pure and unit-tested. Keep logic there rather than in widgets.
- Add or update tests under `test/` mirroring `lib/`. Cross-feature flows live in `test/features/end_to_end_flow_test.dart`, `audit_regression_test.dart`, and `test/widget_test.dart`.
