import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:paydial/core/database/app_database.dart';

const String dismissedSmartNudgesKey = 'dismissed_smart_nudges';

/// Persists user dismissals for locally detected spending-pattern nudges.
class SmartNudgeRepository {
  final AppDatabase db;

  const SmartNudgeRepository(this.db);

  Future<Set<String>> getDismissedNudgeIds() async {
    final row = await (db.select(
      db.appSettingsTable,
    )..where((t) => t.key.equals(dismissedSmartNudgesKey))).getSingleOrNull();
    if (row == null || row.value.isEmpty) return const {};
    try {
      final decoded = jsonDecode(row.value);
      if (decoded is! List) return const {};
      return decoded.map((e) => e.toString()).toSet();
    } on FormatException {
      return const {};
    }
  }

  Future<void> dismissNudge(String nudgeId) async {
    final existing = Set<String>.from(await getDismissedNudgeIds());
    existing.add(nudgeId);
    await db
        .into(db.appSettingsTable)
        .insertOnConflictUpdate(
          AppSettingsTableCompanion(
            key: const Value(dismissedSmartNudgesKey),
            value: Value(jsonEncode(existing.toList())),
          ),
        );
  }
}
