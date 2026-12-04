import 'dart:io';
import 'dart:math';

import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:sqlite3/sqlite3.dart';

const String dbEncryptionKeyStorageKey = 'db_encryption_key';

/// Exact 16-byte header present at the start of every unencrypted SQLite3 file.
const List<int> _sqliteHeaderBytes = <int>[
  0x53, 0x51, 0x4c, 0x69, 0x74, 0x65, 0x20, 0x66, // "SQLite f"
  0x6f, 0x72, 0x6d, 0x61, 0x74, 0x20, 0x33, 0x00, // "ormat 3\0"
];

final RegExp _hexKeyPattern = RegExp(r'^[0-9a-fA-F]{64}$');

/// Generates and persists the 256-bit SQLCipher raw key in platform secure
/// storage (Android Keystore / iOS Keychain).
class DatabaseKeyManager {
  final SecureCredentialStore secureStore;

  const DatabaseKeyManager(this.secureStore);

  /// Returns the persisted 64-character hex key, generating and storing a new
  /// cryptographically random 256-bit key on first launch.
  Future<String> getOrCreateHexKey() async {
    final existing = await secureStore.read(dbEncryptionKeyStorageKey);
    if (existing != null && _hexKeyPattern.hasMatch(existing)) {
      return existing;
    }

    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final hexKey = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await secureStore.write(dbEncryptionKeyStorageKey, hexKey);
    return hexKey;
  }
}

/// Returns the SQLCipher `PRAGMA key` statement for a raw 256-bit hex key.
String sqlCipherKeyPragma(String hexKey) {
  if (!_hexKeyPattern.hasMatch(hexKey)) {
    throw ArgumentError.value(
      hexKey,
      'hexKey',
      'Database encryption key must be exactly 64 hex characters (256 bits).',
    );
  }
  return "PRAGMA key = \"x'$hexKey'\";";
}

/// Returns `true` when the loaded native SQLite library has SQLCipher enabled.
bool hasSqlCipher(Database db) {
  try {
    final rows = db.select('PRAGMA cipher_version;');
    if (rows.isEmpty) return false;
    final version = rows.first.columnAt(0)?.toString() ?? '';
    return version.isNotEmpty;
  } on SqliteException {
    return false;
  }
}

/// Returns `true` when [file] exists, is non-empty, and starts with the
/// unencrypted SQLite3 magic header (`"SQLite format 3\0"`).
bool isPlaintextSqliteFile(File file) {
  if (!file.existsSync()) return false;
  final raf = file.openSync(mode: FileMode.read);
  try {
    final header = raf.readSync(_sqliteHeaderBytes.length);
    if (header.length < _sqliteHeaderBytes.length) return false;
    for (var i = 0; i < _sqliteHeaderBytes.length; i++) {
      if (header[i] != _sqliteHeaderBytes[i]) return false;
    }
    return true;
  } finally {
    raf.closeSync();
  }
}

/// One-time migration that converts an existing plaintext SQLite [database]
/// into a SQLCipher-encrypted database keyed with [hexKey].
///
/// Writes to a sibling temporary file, preserves `PRAGMA user_version`, runs
/// `PRAGMA integrity_check` on the encrypted copy, and only then atomically
/// replaces [database]. Returns `true` if migration ran, `false` if skipped
/// (new/empty file, already encrypted, or SQLCipher unavailable).
bool migratePlaintextDatabaseToSqlCipher({
  required File database,
  required String hexKey,
}) {
  if (!_hexKeyPattern.hasMatch(hexKey)) {
    throw ArgumentError.value(
      hexKey,
      'hexKey',
      'Database encryption key must be exactly 64 hex characters (256 bits).',
    );
  }
  if (!database.existsSync() || database.lengthSync() == 0) return false;
  if (!isPlaintextSqliteFile(database)) return false;

  final tmp = File('${database.path}.enc.tmp');
  if (tmp.existsSync()) tmp.deleteSync();

  final plainDb = sqlite3.open(database.path);
  late final int origVersion;
  try {
    if (!hasSqlCipher(plainDb)) {
      return false;
    }
    origVersion = plainDb.select('PRAGMA user_version;').first.columnAt(0) as int;
    final escapedTmpPath = tmp.path.replaceAll("'", "''");
    plainDb.execute(
      "ATTACH DATABASE '$escapedTmpPath' AS encrypted KEY \"x'$hexKey'\";",
    );
    plainDb.execute("SELECT sqlcipher_export('encrypted');");
    plainDb.execute('PRAGMA encrypted.user_version = $origVersion;');
    plainDb.execute('DETACH DATABASE encrypted;');
  } catch (_) {
    if (tmp.existsSync()) tmp.deleteSync();
    rethrow;
  } finally {
    plainDb.dispose();
  }

  // Verify encrypted copy before replacing the original database file.
  final verifyDb = sqlite3.open(tmp.path, mode: OpenMode.readOnly);
  try {
    verifyDb.execute(sqlCipherKeyPragma(hexKey));
    final integrity =
        verifyDb.select('PRAGMA integrity_check;').first.columnAt(0) as String;
    final encryptedVersion =
        verifyDb.select('PRAGMA user_version;').first.columnAt(0) as int;
    if (integrity.toLowerCase() != 'ok' || encryptedVersion != origVersion) {
      throw StateError(
        'Encrypted database verification failed '
        '(integrity=$integrity, version=$encryptedVersion vs $origVersion).',
      );
    }
  } catch (_) {
    if (tmp.existsSync()) tmp.deleteSync();
    rethrow;
  } finally {
    verifyDb.dispose();
  }

  // Remove any leftover WAL/SHM files from the plaintext database before swap.
  for (final suffix in const ['-wal', '-shm']) {
    final sidecar = File('${database.path}$suffix');
    if (sidecar.existsSync()) sidecar.deleteSync();
  }
  tmp.renameSync(database.path);
  return true;
}
