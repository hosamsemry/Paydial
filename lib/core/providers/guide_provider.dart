import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/providers/database_providers.dart';

const String onboardingGuideStateKey = 'onboarding_guide_state';
const String dismissedGuideTipsKey = 'dismissed_guide_tips';

/// Tracks where the user is in the first-time onboarding guide lifecycle.
///
/// - [none]: Existing/upgraded user or restored backup without guide state.
///   Neither the intro slides nor first-time contextual tips are forced.
/// - [pending]: Brand-new user who just finished initial cycle setup; the
///   skippable quick-start slides should be shown before entering the shell.
/// - [completed] / [skipped]: Brand-new user who finished or skipped the
///   slides; dismissible contextual tips remain available on main tabs until
///   individually dismissed.
enum OnboardingGuideState {
  none,
  pending,
  completed,
  skipped;

  static OnboardingGuideState fromStorage(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'pending' => OnboardingGuideState.pending,
      'completed' => OnboardingGuideState.completed,
      'skipped' => OnboardingGuideState.skipped,
      _ => OnboardingGuideState.none,
    };
  }
}

/// Identifiers for dismissible first-time contextual hints across main tabs.
enum GuideTipId {
  dashboard,
  transactions,
  manage,
  insights;

  static GuideTipId? fromStorage(String raw) {
    for (final value in GuideTipId.values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}

class OnboardingGuideNotifier extends AsyncNotifier<OnboardingGuideState> {
  @override
  Future<OnboardingGuideState> build() async {
    final db = ref.watch(databaseProvider);
    final entry = await (db.select(db.appSettingsTable)
          ..where((tbl) => tbl.key.equals(onboardingGuideStateKey)))
        .getSingleOrNull();
    return OnboardingGuideState.fromStorage(entry?.value);
  }

  Future<void> _save(OnboardingGuideState next) async {
    final db = ref.read(databaseProvider);
    await db.into(db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion.insert(
            key: onboardingGuideStateKey,
            value: next.name,
          ),
        );
    state = AsyncData(next);
  }

  Future<void> markPending() => _save(OnboardingGuideState.pending);

  Future<void> complete() => _save(OnboardingGuideState.completed);

  Future<void> skip() => _save(OnboardingGuideState.skipped);
}

final onboardingGuideProvider =
    AsyncNotifierProvider<OnboardingGuideNotifier, OnboardingGuideState>(
  OnboardingGuideNotifier.new,
);

class DismissedGuideTipsNotifier extends AsyncNotifier<Set<GuideTipId>> {
  @override
  Future<Set<GuideTipId>> build() async {
    final db = ref.watch(databaseProvider);
    final entry = await (db.select(db.appSettingsTable)
          ..where((tbl) => tbl.key.equals(dismissedGuideTipsKey)))
        .getSingleOrNull();
    final raw = entry?.value;
    if (raw == null || raw.isEmpty) return const <GuideTipId>{};
    return raw
        .split(',')
        .map((token) => GuideTipId.fromStorage(token.trim()))
        .whereType<GuideTipId>()
        .toSet();
  }

  Future<void> dismiss(GuideTipId tipId) async {
    final current = state.asData?.value ?? const <GuideTipId>{};
    if (current.contains(tipId)) return;
    final updated = <GuideTipId>{...current, tipId};
    // Update optimistically so the card collapses immediately.
    state = AsyncData(updated);

    final db = ref.read(databaseProvider);
    await db.into(db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion.insert(
            key: dismissedGuideTipsKey,
            value: updated.map((t) => t.name).join(','),
          ),
        );
  }

  /// Clears all dismissed tab tips and ensures contextual tips are enabled
  /// (including for existing/upgraded users whose guide state was [OnboardingGuideState.none]).
  Future<void> resetAll() async {
    state = const AsyncData(<GuideTipId>{});
    final db = ref.read(databaseProvider);
    await db.into(db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableCompanion.insert(
            key: dismissedGuideTipsKey,
            value: '',
          ),
        );
    final currentGuide = ref.read(onboardingGuideProvider).asData?.value;
    if (currentGuide == null || currentGuide == OnboardingGuideState.none) {
      await ref.read(onboardingGuideProvider.notifier).complete();
    }
  }
}

final dismissedGuideTipsProvider =
    AsyncNotifierProvider<DismissedGuideTipsNotifier, Set<GuideTipId>>(
  DismissedGuideTipsNotifier.new,
);

/// Whether the contextual first-time tip for [tipId] should currently display.
final shouldShowGuideTipProvider = Provider.family<bool, GuideTipId>((
  ref,
  tipId,
) {
  final guideState = ref.watch(onboardingGuideProvider).asData?.value;
  final tipsEnabled =
      guideState == OnboardingGuideState.completed ||
      guideState == OnboardingGuideState.skipped;
  if (!tipsEnabled) return false;

  final dismissedAsync = ref.watch(dismissedGuideTipsProvider);
  final dismissed = dismissedAsync.asData?.value;
  if (dismissed == null) return false;
  return !dismissed.contains(tipId);
});
