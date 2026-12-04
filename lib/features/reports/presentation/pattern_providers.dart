import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/providers/bill_providers.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/providers/preset_providers.dart';
import 'package:paydial/features/reports/data/smart_nudge_repository.dart';
import 'package:paydial/features/reports/domain/spending_pattern_service.dart';

export 'package:paydial/features/reports/data/smart_nudge_repository.dart'
    show dismissedSmartNudgesKey;

final smartNudgeRepositoryProvider = Provider<SmartNudgeRepository>((ref) {
  return SmartNudgeRepository(ref.watch(databaseProvider));
});

final spendingPatternServiceProvider = Provider<SpendingPatternService>((ref) {
  return const SpendingPatternService();
});

/// Persists dismissal of a [SmartNudge] by its stable [nudgeId] and refreshes UI.
Future<void> dismissSmartNudge(
  ProviderContainer container,
  String nudgeId,
) async {
  await container.read(smartNudgeRepositoryProvider).dismissNudge(nudgeId);
  container.read(refreshTriggerProvider.notifier).trigger();
}

/// Live list of locally detected spending patterns and 1-tap nudges.
final smartNudgesProvider = FutureProvider<List<SmartNudge>>((ref) async {
  ref.watch(refreshTriggerProvider);
  final nudgeRepo = ref.watch(smartNudgeRepositoryProvider);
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
  final dismissedIds = await nudgeRepo.getDismissedNudgeIds();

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
