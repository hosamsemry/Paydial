import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:paydial/core/database/database_encryption.dart';
import 'package:paydial/core/security/secure_credential_store.dart';
import 'package:sqlite3/sqlite3.dart';
import '../../test_helper.dart';

void main() {
  setUpAll(() {
    setupTestSqlite();
  });

  group('DatabaseKeyManager', () {
    test('generates, validates, and persists a 256-bit hex key', () async {
      final store = InMemorySecureCredentialStore();
      final manager = DatabaseKeyManager(store);

      final first = await manager.getOrCreateHexKey();
      expect(first, matches(RegExp(r'^[0-9a-f]{64}$')));

      final second = await manager.getOrCreateHexKey();
      expect(second, first);
    });

    test('replaces malformed key stored in secure storage', () async {
      final store = InMemorySecureCredentialStore({
        dbEncryptionKeyStorageKey: 'not-a-valid-key',
      });
      final manager = DatabaseKeyManager(store);

      final regenerated = await manager.getOrCreateHexKey();
      expect(regenerated, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(await store.read(dbEncryptionKeyStorageKey), regenerated);
    });
  });

  group('sqlCipherKeyPragma', () {
    test('formats valid 64-char hex keys and rejects invalid input', () {
      const valid =
          '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
      expect(sqlCipherKeyPragma(valid), "PRAGMA key = \"x'$valid'\";");
      expect(() => sqlCipherKeyPragma('short'), throwsArgumentError);
      expect(
        () => sqlCipherKeyPragma("'; DROP TABLE transactions; --"),
        throwsArgumentError,
      );
    });
  });

  group('isPlaintextSqliteFile & migration safety', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('paydial_db_enc_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('distinguishes plaintext SQLite files from encrypted/non-SQLite files', () {
      final missing = File(p.join(tempDir.path, 'missing.sqlite'));
      expect(isPlaintextSqliteFile(missing), isFalse);

      final empty = File(p.join(tempDir.path, 'empty.sqlite'))..createSync();
      expect(isPlaintextSqliteFile(empty), isFalse);

      final encryptedLike = File(p.join(tempDir.path, 'encrypted.sqlite'))
        ..writeAsBytesSync(List<int>.generate(64, (i) => (i * 37) & 0xff));
      expect(isPlaintextSqliteFile(encryptedLike), isFalse);

      final plain = File(p.join(tempDir.path, 'plain.sqlite'));
      final db = sqlite3.open(plain.path);
      db.execute('CREATE TABLE t (id INTEGER PRIMARY KEY);');
      db.dispose();
      expect(isPlaintextSqliteFile(plain), isTrue);
    });

    test('migratePlaintextDatabaseToSqlCipher skips missing/encrypted files safely', () {
      const validKey =
          'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';

      final missing = File(p.join(tempDir.path, 'missing.sqlite'));
      expect(
        migratePlaintextDatabaseToSqlCipher(database: missing, hexKey: validKey),
        isFalse,
      );

      final encryptedLike = File(p.join(tempDir.path, 'enc.sqlite'))
        ..writeAsBytesSync(List<int>.generate(64, (i) => (i * 19) & 0xff));
      expect(
        migratePlaintextDatabaseToSqlCipher(
          database: encryptedLike,
          hexKey: validKey,
        ),
        isFalse,
      );
    });

    test('migratePlaintextDatabaseToSqlCipher leaves DB intact when SQLCipher is absent', () {
      const validKey =
          'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';
      final plain = File(p.join(tempDir.path, 'plain.sqlite'));
      final db = sqlite3.open(plain.path);
      db.execute('PRAGMA user_version = 7;');
      db.execute('CREATE TABLE notes (body TEXT);');
      db.execute("INSERT INTO notes VALUES ('keep me');");
      final cipherAvailable = hasSqlCipher(db);
      db.dispose();

      final migrated = migratePlaintextDatabaseToSqlCipher(
        database: plain,
        hexKey: validKey,
      );

      if (cipherAvailable) {
        expect(migrated, isTrue);
        expect(isPlaintextSqliteFile(plain), isFalse);
        final reopened = sqlite3.open(plain.path);
        reopened.execute(sqlCipherKeyPragma(validKey));
        expect(
          reopened.select('PRAGMA user_version;').first.columnAt(0),
          7,
        );
        expect(
          reopened.select('SELECT body FROM notes;').first.columnAt(0),
          'keep me',
        );
        reopened.dispose();
      } else {
        expect(migrated, isFalse);
        expect(isPlaintextSqliteFile(plain), isTrue);
      }
    });
  });
}
