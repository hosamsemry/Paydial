import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/providers/database_providers.dart';

const String hideAmountsSettingKey = 'privacy_hide_amounts';

class DashboardAmountsHiddenNotifier extends Notifier<bool> {
  Future<void>? _loadFuture;
  bool _hasExplicitWrite = false;

  @override
  bool build() {
    final db = ref.watch(databaseProvider);
    _hasExplicitWrite = false;
    _loadFuture = _loadFromDb(db);
    return false;
  }

  /// Ensures the persisted preference has been read from SQLite before the
  /// first UI frame paints (called during app startup alongside the PIN check).
  Future<void> ensureLoaded() async {
    await _loadFuture;
  }

  Future<void> _loadFromDb(AppDatabase db) async {
    try {
      final setting = await (db.select(
        db.appSettingsTable,
      )..where((tbl) => tbl.key.equals(hideAmountsSettingKey)))
          .getSingleOrNull();
      if (!ref.mounted || _hasExplicitWrite) return;
      final loaded = setting?.value == 'true';
      if (state != loaded) {
        state = loaded;
      }
    } catch (_) {
      // Ignore transient DB errors (e.g. disposed in-memory test DB).
    }
  }

  void toggle() => setHidden(!state);

  void setHidden(bool hidden) {
    _hasExplicitWrite = true;
    state = hidden;
    unawaited(_persist(hidden));
  }

  Future<void> _persist(bool hidden) async {
    try {
      final db = ref.read(databaseProvider);
      await db.into(db.appSettingsTable).insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              key: hideAmountsSettingKey,
              value: hidden ? 'true' : 'false',
            ),
          );
    } catch (_) {
      // Ignore if DB is closed during teardown.
    }
  }
}

/// Controls whether monetary amounts are masked for privacy across the app,
/// persisted in `app_settings` so hidden balances stay hidden across restarts.
final dashboardAmountsHiddenProvider =
    NotifierProvider<DashboardAmountsHiddenNotifier, bool>(
      DashboardAmountsHiddenNotifier.new,
    );
