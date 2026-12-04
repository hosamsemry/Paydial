import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:paydial/core/database/database_encryption.dart';
import 'package:sqlite3/sqlite3.dart';

/// Before the app upgrades its database schema, keeps an exact copy of the
/// old database file, so data can be recovered if an upgrade ever goes wrong.
///
/// Runs before Drift opens the file (nothing else holds it then). Plaintext
/// databases use `VACUUM INTO`; SQLCipher-encrypted databases are keyed first
/// and copied directly so the snapshot remains encrypted at rest. Copies go to
/// [into] as `pre_upgrade_v<old version>_<time>.sqlite`; the newest [keep]
/// are kept. Returns the copy, or null when no upgrade is pending (new
/// install, or already on [targetVersion]).
File? snapshotBeforeUpgrade({
  required File database,
  required Directory into,
  required int targetVersion,
  String? encryptionHexKey,
  DateTime? now,
  int keep = 2,
}) {
  if (!database.existsSync()) return null;
  final isEncrypted =
      encryptionHexKey != null && !isPlaintextSqliteFile(database);
  final db = sqlite3.open(database.path, mode: OpenMode.readOnly);
  try {
    if (isEncrypted && hasSqlCipher(db)) {
      db.execute(sqlCipherKeyPragma(encryptionHexKey));
    }
    final version = db.select('PRAGMA user_version').first.columnAt(0) as int;
    // 0 = file created but never set up: nothing worth keeping.
    if (version == 0 || version >= targetVersion) return null;

    into.createSync(recursive: true);
    final stamp = (now ?? DateTime.now()).microsecondsSinceEpoch;
    final copy = File(p.join(into.path, 'pre_upgrade_v${version}_$stamp.sqlite'));
    if (isEncrypted) {
      database.copySync(copy.path);
    } else {
      db.execute('VACUUM INTO ?', [copy.path]);
    }

    final existing = into
        .listSync()
        .whereType<File>()
        .where((f) => _name.hasMatch(p.basename(f.path)))
        .toList()
      ..sort((a, b) => _stamp(b).compareTo(_stamp(a)));
    for (final old in existing.skip(keep)) {
      old.deleteSync();
    }
    return copy;
  } finally {
    db.dispose();
  }
}

final RegExp _name = RegExp(r'^pre_upgrade_v\d+_(\d+)\.sqlite$');

int _stamp(File f) => int.parse(_name.firstMatch(p.basename(f.path))![1]!);
