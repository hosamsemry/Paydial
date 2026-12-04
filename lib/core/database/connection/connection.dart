import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/database/database_encryption.dart';
import 'package:paydial/core/database/pre_upgrade_snapshot.dart';
import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

void _configureAndroidSqlCipher() {
  if (Platform.isAndroid) {
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
  }
}

/// Opens a SQLCipher-encrypted connection to the application SQLite file on
/// native platforms, transparently migrating any legacy plaintext database.
LazyDatabase openConnection({SecureCredentialStore? secureStore}) {
  return LazyDatabase(() async {
    _configureAndroidSqlCipher();
    await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();

    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'money_tracker.sqlite'));
    final keyManager = DatabaseKeyManager(
      secureStore ?? const FlutterSecureCredentialStore(),
    );
    final hexKey = await keyManager.getOrCreateHexKey();

    try {
      final support = await getApplicationSupportDirectory();
      snapshotBeforeUpgrade(
        database: file,
        into: Directory(p.join(support.path, 'safety_snapshots')),
        targetVersion: AppDatabase.currentSchemaVersion,
        encryptionHexKey: hexKey,
      );
    } catch (e) {
      // Never block opening the app; the upgrade itself still runs.
      debugPrint('Pre-upgrade snapshot failed: $e');
    }

    // One-time transparent upgrade from legacy plaintext SQLite to SQLCipher.
    migratePlaintextDatabaseToSqlCipher(database: file, hexKey: hexKey);

    return NativeDatabase.createInBackground(
      file,
      isolateSetup: _configureAndroidSqlCipher,
      setup: (rawDb) {
        if (hasSqlCipher(rawDb)) {
          rawDb.execute(sqlCipherKeyPragma(hexKey));
        }
      },
    );
  });
}
