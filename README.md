<div align="center">

<img src="assets/images/logo.png" alt="Paydial Logo" width="380"/>

### **Private, Offline-First Personal Finance & Cycle Budgeting for Mobile**

[![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2F%20Offline--First-0F5132)](https://github.com)
[![Database](https://img.shields.io/badge/Database-SQLCipher%20%2B%20Drift%20ORM-003B57?logo=sqlite&logoColor=white)](https://drift.simonbinder.eu)
[![Tests](https://img.shields.io/badge/Tests-Unit%20%26%20Widget%20Suite-16A34A?logo=checkmarx&logoColor=white)](test/)
[![Security](https://img.shields.io/badge/Security-SQLCipher%20%2B%20PBKDF2%20%2B%20AES--256--GCM%20%2B%20Biometrics-darkgreen)](lib/core/security/)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

---

**Paydial** is a privacy-centric personal finance management application engineered for modern budgeting habits. Unlike conventional trackers tied to standard calendar months, Paydial aligns directly with real-world income schedules (such as 25th-of-the-month paydays) with automated month-end clamping, exact integer financial arithmetic, dynamic surplus sweeping, and bank-grade biometric protection.

</div>

---

## 🌟 Key Highlights

### 🔒 Offline-First & Private
- **Zero Cloud Dependency**: Operates offline with a local **SQLCipher-encrypted SQLite** database via [Drift](https://drift.simonbinder.eu). App data is excluded from Android cloud backup and device-to-device transfer.
- **No Telemetry or Tracking**: Your ledger stays on your device unless you export it. No analytics, no ads, and no Paydial backend servers. Optional BYOK AI Quick-Add is off by default and, when enabled, sends only the single typed/spoken phrase plus category/account names—never balances or transaction history.
- **Biometric & PIN Lock**: PIN stored as a salted PBKDF2-HMAC-SHA256 hash (`package:cryptography`) inside **Android Keystore / iOS Keychain** (`flutter_secure_storage`) with device biometric (fingerprint / face) unlock. The lock covers every open screen, and after 5 wrong PINs an escalating lockout (30s doubling up to 1h) applies using the device's monotonic uptime clock—surviving app restarts and resisting system clock tampering.
- **Private App Switcher & Hero Privacy Toggle**: Balances are hidden from the recent-apps preview while your own screenshots keep working, and a dedicated eye toggle on the Dashboard hero card masks monetary figures on demand.

### 📅 Discrete Budget Cycle Engine
- **Payday Alignment**: Configure custom cycle start days (e.g., the 25th) or traditional calendar months (the 1st). Changing it later keeps your history consistent: the cycle it shortens keeps a fair share of its budget for its days, and bill payments stay matched to their cycles.
- **Intelligent Calendar Transitions**: Automatic clamping for variable month lengths (28, 29, 30, and 31 days) with leap year awareness (e.g., February 29 vs 28).
- **Immutable Historical Cycles**: Past budget cycles remain frozen snapshots unaffected by future budget changes.

### 💰 Exact Financial Precision
- **Zero Floating-Point Drift**: All monetary operations use minor units (piastres / cents) as 64-bit integers, completely eliminating IEEE-754 precision bugs.
- **Embedded Calculator**: Mathematical expression evaluator (`BODMAS` / `PEMDAS`) built right into amount fields, using exact rational arithmetic and rounding only once.
- **Unambiguous Amount Parsing**: `1,250` is one thousand two hundred fifty and `12,5` is twelve and a half. Input that could mean either is rejected instead of guessed.
- **Bilingual Numerals**: Native support for Western Arabic (`0-9`), Eastern Arabic (`٠-٩`), and Persian (`۰-۹`) numerals and separators.

### 🏦 Savings Vault & Goals
- **Savings Goals**: Split your vault into goals like Eid, a car or an emergency fund, each with a target, an optional date and a plan per cycle. Whatever isn't given to a goal stays Unassigned.
- **Surplus Sweeping**: At the end of each cycle, Paydial offers to sweep what's left into the vault. Goals get their monthly plan first, in the order you drag them into, and the rest goes to Unassigned. You can change the split before sweeping, and undo it.
- **On Track or Behind**: Each goal shows its progress, what it needs per cycle to hit its date, and when you'll reach it at your recent pace.
- **Full History**: Every amount added, taken out or moved is recorded, with Undo, and nothing can go below zero.
- **Outside Your Budget**: Spending saved money doesn't count against the current cycle, because it was saved in earlier ones.
- **Unallocated Income Rebalancing**: Automatically allocates unbudgeted income straight to your Savings category.

### 💳 Accounts, Wallets & Transfers
- **Multi-Wallet Tracking**: Track real balances across cash, bank accounts, cards, and mobile wallets (e.g., InstaPay, Vodafone Cash), including multi-currency totals.
- **Account Transfers**: Record transfers between accounts without double-counting them as cycle spending or income.
- **Optional Linking**: Tag transactions to an account directly from the add/edit transaction sheet while keeping zero-account simplicity for users who only want cycle budgeting.

### ⚡ Speed & Daily Workflow
- **Editorial Hero & Daily Safe-to-Spend**: The dashboard opens directly on the hero balance card with a Paydial cycle-pace ring showing days remaining, today's spending allowance, and cycle progress. The Savings envelope is left out so it is never treated as spending money, and moving money into Savings or paying a bill doesn't count as today's spending.
- **Priority Alert Deck & Wealth Summary**: Active alerts (Overspent, Due Bills, Cycle Closeout, Near Limit) consolidate into a single swipeable priority slot so the home screen stays calm, paired with a side-by-side Savings Vault and Accounts wealth row.
- **Unified Manage Hub**: The **Manage** (`إدارة`) tab houses expense envelopes and income sources (with optional default amounts that auto-fill when logging income) alongside a 1-tap quick-access strip for **Recurring** (`المجدولة`, with live due count), **Goals**, **Accounts**, and **Presets**.
- **Fast Editorial Logging & 1-Tap Presets**: Single bottom-right `+` FAB across Dashboard and Transactions opens a semantic terracotta/pine hero-amount sheet with inline math operators (`+ − × ÷`) and live envelope cues; frequent transactions can also be logged in 1 tap from Quick Presets.
- **🎙️ Voice & Natural-Language Quick-Add (English · Offline-First + Optional BYOK AI)**: In English mode, tap the prominent **Voice** pill in the Add Transaction header—or **long-press `+`** from Dashboard/Transactions—to speak or type naturally (*"paid 1,250.50 rent from CIB yesterday"*). Works offline out of the box with quantity-vs-price scoring, `cash` → *None* account handling, and a local SQLite history learner—with confirm-first live preview chips and 1-tap Save + Undo. Optionally enable **Bring Your Own Key (BYOK)** AI in Settings (**Gemini**, **OpenAI**, **DeepSeek**, or **Groq**) for messy voice phrasing; keys stay encrypted in Keystore/Keychain (never in SQLite or backups), amounts are always re-validated through exact `Money` math, and any error falls back cleanly to the offline parser. Hidden in Arabic mode to keep the UI minimal and clutter-free.
- **Fast Search, Filtering & Sorting**: Unified search + filter bar with a dedicated filter sheet (Type toggle, category chips, 1-tap date presets like *Today* and *Last 7 days*, and sorting by date or amount), removable active-filter pills, and a live filtered totals bar.
- **Instant SnackBar Undo**: Deleted transactions, preset logs, and budget rebalances can be instantly restored in a single tap.
- **Proactive Threshold Alerts**: Local Android notifications when a category reaches 80% and 100% of its budget. Alerts are re-checked whenever a budget is edited, and fire again if spending drops back under a threshold and crosses it later.
- **Reminders**: An optional daily evening reminder to log the day's spending, and a reminder on your cycle start day.

### 🧾 Recurring (Bills & Regular Income)
- **Recurring Bills and Income**: Rent, subscriptions, phone and internet, or your salary, repeating weekly, monthly, yearly, or **every cycle** on your payday.
- **Confirm-First**: Items due this week appear on the dashboard with **Paid** / **Received** and **Skip**. Nothing is logged without your tap, and every entry can be undone.
- **Variable Amounts**: Electricity or mobile bills ask for the amount when you pay, pre-filled with last time's. Undoing or deleting a payment brings back the estimate from before it.
- **Pause and Resume**: Pausing hides a bill from due lists, reminders and safe-to-spend. Resuming skips only the dates missed while it was paused; anything already overdue stays overdue.
- **Safe to Spend After Bills**: Unpaid bills due before the cycle ends are set aside from your daily safe-to-spend, so money already promised is never shown as free.
- **Reminders**: A notification on the due date or 1, 3 or 7 days before, plus a monthly total of what your bills cost.

### 🧠 Offline Smart Coach (Zero Cloud, Zero AI)
Paydial surfaces proactive, plain-language guidance using pure local math on your SQLite history — fast, deterministic, and completely private:
- **Payday Runway & Burn-Rate Forecast**: Predicts whether you'll finish the cycle with a surplus or shortfall, estimates how many days before payday your budget runs out, suggests a concrete daily spending cap, and catches fast-burning envelopes weeks before the 80% warning fires. Fixed obligations (Rent, bills, subscriptions, and Savings) are automatically separated from daily variable spending so one-off monthly payments never skew your forecast.
- **Pattern Detector & Smart Nudges**: Automatically spots untracked monthly bills across cycles (1-tap opens a pre-filled recurring bill), repeated purchases worth saving as 1-tap presets, category pace anomalies compared to the same point in prior cycles, and weekend spending habits — each quietly dismissible.
- **Smart Budget Auto-Tuner**: Analyzes your last 2–3 full closed cycles using median spending (outlier-resistant) to propose clean envelope adjustments and zero-sum swaps (*"Move 600 EGP from Shopping → Food"*), with per-category checkboxes and 1-tap Undo.

### 📊 Insights
- **Cash Flow**: Income vs. expenses across the last six cycles.
- **Category Breakdown**: An animated donut chart of where the money went.
- **Cycle Over Cycle**: Compare each category against the previous cycle. All charts are drawn by the app, with no chart library.

### 🌍 Comprehensive Localization (العربية / English)
- Complete bilingual UI with right-to-left (RTL) support, native **Outfit** (English) and **IBM Plex Sans Arabic** (Arabic) typography, and RTL-safe tracking that keeps Arabic cursive ligatures intact.
- Multi-currency: EGP, SAR, AED, USD, EUR, GBP, or plain numbers, with the symbol localized (`EGP` in English, `ج.م` in Arabic).
- Pre-seeded starter categories customized by selected language.

### 💾 Open Data Portability
- **Password-Protected Backups**: Full database snapshot export and restore, encrypted with AES-256-GCM (PBKDF2-derived key) when you set a password, with schema validation and PIN preservation options.
- **Undoable Restore**: Before a restore replaces your data, Paydial keeps an **AES-256-GCM encrypted safety copy** of it (on by default, keyed from device secure storage), so **Undo last restore** can put everything back without leaving plaintext snapshots on disk.
- **Safe Upgrades**: A copy of the database (kept encrypted for SQLCipher installs) is saved before every app update that changes its structure.
- **Backup Reminder**: Settings shows when you last backed up and nudges you when a backup is overdue.
- **CSV Spreadsheets**: Export clean transaction ledgers (preserving each transaction's recorded `Currency` code and neutralizing spreadsheet formula injection) and category cycle breakdowns formatted for Excel and Google Sheets.

### 🎛️ Look, Accessibility & Settings
- **Quiet Editorial Pine Themes**: Warm stone light mode with subtly lifted cards and an airy Soft Pine-Mist hero card, paired with a calm obsidian-ink dark mode and deep Pine-Obsidian hero surface — following the system or set manually.
- **Crafted Mobile Ergonomics**: Unified `CycleSelectorBar` across all 4 tabs, `TextTheme`-backed typography with tabular numerals (`tnum`), locked corner-radius tokens, WCAG AA/AAA verified contrast pairs, full Arabic RTL layout and chevron mirroring, Android reduced-motion support, smooth keyboard flows, and recoverable error states with Retry.
- **Settings at a Glance**: A short settings hub where each row shows its current value (cycle start and currency, language and theme, lock, reminders, last backup), with details on focused sub-pages.

---

## 🏗️ Architecture & Technology Stack

Paydial is structured following **Clean Architecture** and **Domain-Driven Design (DDD)** principles:

```text
lib/
├── app/                  # Main navigation shell, AppRoutes registry, unified CycleSelectorBar, nav bar, AppErrorState, and Quiet Editorial Pine theme
├── core/                 # Shared foundation across all feature modules
│   ├── database/         # SQLCipher-encrypted SQLite tables, key management/migration, connection layer, and Drift migrations (v1-v8)
│   ├── date/             # BudgetCycle value object and cyclic calendar calculation engine
│   ├── localization/     # ARB-generated AppLocalizations (flutter gen-l10n) + bilingual RTL/currency helpers
│   ├── money/            # Exact Money value object and BODMAS math expression parser
│   ├── notifications/    # Local notification service and periodic cycle alarms
│   ├── providers/        # Core Riverpod state management and lifecycle hooks
│   └── security/         # PBKDF2 PIN hashing, Keystore/Keychain credential store, monotonic lockout clock, biometrics, and privacy cover
├── l10n/                 # ARB translation catalogs (app_en.arb, app_ar.arb) with ICU pluralization
└── features/             # Independent, domain-isolated feature slices
    ├── accounts/         # Multi-wallet & bank accounts, live balances, and inter-account transfers
    ├── backup/           # Encrypted JSON database export/import, safety snapshots, and schema validation
    ├── bills/            # Recurring bills & income, reminders, and the due-soon card
    ├── budgets/          # Manage hub: expense envelopes, income sources, Auto-Tuner, and cycle summaries
    ├── categories/       # Category domain model, icon/color customization, and starter seeds
    ├── dashboard/        # Hero balance card, priority alert deck, forecast/nudges, presets, and wealth row
    ├── export/           # Spreadsheet-ready CSV export engine
    ├── onboarding/       # Bilingual language selection and initial cycle/currency wizard
    ├── presets/          # User-defined transaction shortcuts with category cascades
    ├── quick_add/        # Bilingual offline voice/text parser, local merchant learner, and opt-in BYOK AI (Gemini/OpenAI/DeepSeek/Groq)
    ├── reports/          # Insights charts, Payday Forecast engine, and offline Pattern Detector
    ├── savings/          # Savings vault ledger, goals, surplus closeout split, and income rebalancing
    ├── settings/         # Settings hub with live summaries and grouped sub-pages
    └── transactions/     # Transaction ledger, unified search/filter sheet, sorting, and editorial add/edit sheet
```

### Core Libraries
- **Framework**: [Flutter](https://flutter.dev) (Material 3)
- **State Management**: [Riverpod](https://riverpod.dev) (`flutter_riverpod`)
- **Database & Persistence**: [Drift](https://drift.simonbinder.eu) (SQLite) with `sqlcipher_flutter_libs`
- **Security**: [cryptography](https://pub.dev/packages/cryptography) (PBKDF2-HMAC-SHA256 & AES-256-GCM backups), `flutter_secure_storage` & [local_auth](https://pub.dev/packages/local_auth)
- **Notifications**: [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
- **Voice & Optional AI**: [speech_to_text](https://pub.dev/packages/speech_to_text) & [http](https://pub.dev/packages/http) (used only when BYOK AI Quick-Add is opted in)
- **Internationalization**: [intl](https://pub.dev/packages/intl) & `flutter_localizations`

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`^3.10.4` or newer)
- [Dart SDK](https://dart.dev/get-dart) (`^3.0.0`)
- [Java Development Kit](https://openjdk.org) (JDK 17 recommended for Android Gradle builds)
- Android Studio / VS Code with Flutter extension

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/hosamsemry/Paydial.git
   cd Paydial
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run code generation** *(if modifying Drift database schemas or ARB translations)*:
   ```bash
   dart run build_runner build --force-jit
   flutter gen-l10n
   ```

4. **Launch the application**:
   ```bash
   flutter run
   ```

---

## 🧪 Testing & Quality Assurance

Paydial includes a comprehensive automated test suite covering unit math, database integrity, edge cases, cycle transitions, and end-to-end user workflows:

```bash
# Run all unit, widget, and integration tests
flutter test

# Run static analysis
flutter analyze
```

### Test Coverage Highlights:
- **Financial Math**: `Money` minor-unit precision, arithmetic operations, and Eastern Arabic parsing.
- **Cycle Engine**: Short month clamping, leap year boundaries, and discrete date range containment.
- **Data Integrity**: Foreign key constraints, cascade safety on category deletion/rename, and idempotent cycle initialization.
- **Threshold Monitor**: Proactive 80% & 100% notification dispatch and obsolete event pruning.
- **End-to-End**: Multi-cycle workflows, surplus sweeping, backup roundtripping, and biometric lockouts.

---

## 📦 Building Production Release Binaries

To produce optimized, tree-shaken, and obfuscated release APKs:

### 1. Universal Release APK
```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```
*Output: `build/app/outputs/flutter-apk/app-release.apk` (~62 MB)*

### 2. ARM64 Optimized Split APK (R8 Minified & Resource-Shrunk)
```bash
flutter build apk --release --target-platform android-arm64 --split-per-abi --obfuscate --split-debug-info=build/symbols
```
*Output: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (~27 MB with bundled SQLCipher native libs)*

Or run the same build through the release script, which saves a versioned copy under `build/releases/`:
```bash
tool/build_release.sh
```
*Output: `build/releases/Paydial-<version>-arm64.apk`, e.g. `build/releases/Paydial-2.3.0+13-arm64.apk`*

---

## 🎨 Brand Identity

<img src="assets/images/logo_emblem.png" alt="Paydial emblem" width="96"/>

The **Paydial** mark is a refined borderless architectural "P" whose bowl is a dial, with a gauge needle at half past one creeping toward payday. Drawn from crisp flat geometry inside the Android 66dp safe zone, it stays legible down to 20 px and works in monochrome. The Arabic name is «باي دايل».

- **Canonical Pine**: `#0E4D42` light & icon tile / `#62D4BA` dark (brand accent, primary actions, selection, cycle progress)
- **Surfaces & Ink**: Warm stone `#F5F4F0` / subtly lifted white cards and `#141618` ink in light mode; obsidian `#111315` / `#191C1F` cards and `#F0F2F4` ink in dark mode
- **Hero Surfaces**: Airy Soft Pine-Mist (`#EDF5F2 → #FFFFFF`) with `#102420` ink in light mode; deep Pine-Obsidian (`#15342E → #112B26`) with `#F4F6F5` ink in dark mode
- **Semantic Colours**: Pine emerald `#0E6B58` / `#62D4BA` for income, muted terracotta `#8A4B38` / `#DDA089` for expenses, brick crimson `#BF3A2C` / `#F07A6E` for overspending, amber ochre `#9E5700` / `#F0B157` for warnings, and steel blue `#2B5B84` / `#8BB8E2` for savings
- **Typography**: `Outfit` (English) paired with `IBM Plex Sans Arabic` (Arabic), with tabular figures (`tnum`) and RTL-safe tracking

The launcher icon is an Android adaptive icon with a monochrome layer for Android 13+ themed icons, paired with dedicated light and dark splash lockups (`drawable/` and `drawable-night/`). Every icon, splash, and logo PNG is rendered from the SVG sources in [`tool/branding/`](tool/branding/):

```bash
python3 tool/branding/render.py   # needs Google Chrome and ImageMagick
```

---

## 📄 License & Attribution

Copyright © 2026 Hosam. All rights reserved.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the [LICENSE](LICENSE) file for the full text.
