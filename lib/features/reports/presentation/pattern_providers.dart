import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/core/database/app_database.dart';
import 'package:money_tracker/core/providers/bill_providers.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/core/providers/database_providers.dart';
import 'package:money_tracker/core/providers/preset_providers.dart';
import 'package:money_tracker/features/reports/domain/spending_pattern_service.dart';

const String dismissedSmartNudgesKey = 'dismissed_smart_nudges';

final spendingPatternServiceProvider = Provider<SpendingPatternService>((ref) {
  return const SpendingPatternService();
});

Future<Set<String>> _readDismissedNudgeIds(AppDatabase db) async {
  final row = await (db.select(db.appSettingsTable)
        ..where((t) => t.key.equals(dismissedSmartNudgesKey)))
      .getSingleOrNull();
  if (row == null || row.value.isEmpty) return const {};
  try {
    final decoded = jsonDecode(row.value);
    if (decoded is! List) return const {};
    return decoded.map((e) => e.toString()).toSet();
  } catch (_) {
    return const {};
  }
}

/// Persists dismissal of a [SmartNudge] by its stable [nudgeId] and refreshes UI.
Future<void> dismissSmartNudge(ProviderContainer container, String nudgeId) async {
  final db = container.read(databaseProvider);
  final existing = Set<String>.from(await _readDismissedNudgeIds(db));
  existing.add(nudgeId);
  await db.into(db.appSettingsTable).insertOnConflictUpdate(
        AppSettingsTableCompanion(
          key: const Value(dismissedSmartNudgesKey),
          value: Value(jsonEncode(existing.toList())),
        ),
      );
  container.read(refreshTriggerProvider.notifier).trigger();
}

/// Live list of locally detected spending patterns and 1-tap nudges.
final smartNudgesProvider = FutureProvider<List<SmartNudge>>((ref) async {
  ref.watch(refreshTriggerProvider);
  final db = ref.watch(databaseProvider);
  final cycleRepo = ref.watch(budgetCycleRepositoryProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);
  final billRepo = ref.watch(recurringBillRepositoryProvider);
  final presetRepo = ref.watch(presetRepositoryProvider);
  final patternService = ref.watch(spendingPatternServiceProvider);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final currentCycle = await cycleRepo.getOrCreateCycleForDate(today);
  final allCycles = await cycleRepo.getAllCycles();
  final allTxs = await txRepo.getAllTransactions();
  final existingBills = await billRepo.getAllBills();
  final billPaymentIds = await billRepo.getBillPaymentTransactionIds();
  final existingPresets = await presetRepo.getAllPresets();
  final dismissedIds = await _readDismissedNudgeIds(db);

  return patternService.detect(
    currentCycle: currentCycle,
    allCycles: allCycles,
    allTransactions: allTxs,
    existingBills: existingBills,
    billPaymentTransactionIds: billPaymentIds,
    existingPresets: existingPresets,
    today: today,
    dismissedNudgeIds: dismissedIds,
  );
});
