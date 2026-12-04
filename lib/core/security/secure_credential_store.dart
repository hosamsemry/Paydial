import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Platform-backed encrypted key-value store for sensitive security state
/// (PIN hash, PIN enabled flag, lockout counters, database encryption key).
abstract class SecureCredentialStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Production [SecureCredentialStore] backed by Android Keystore / iOS Keychain
/// via `flutter_secure_storage`.
class FlutterSecureCredentialStore implements SecureCredentialStore {
  final FlutterSecureStorage _storage;

  const FlutterSecureCredentialStore([
    this._storage = const FlutterSecureStorage(
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  ]);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Ephemeral in-memory [SecureCredentialStore] for unit and widget tests.
class InMemorySecureCredentialStore implements SecureCredentialStore {
  final Map<String, String> _values = {};

  InMemorySecureCredentialStore([Map<String, String>? initial]) {
    if (initial != null) _values.addAll(initial);
  }

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}

final secureCredentialStoreProvider = Provider<SecureCredentialStore>(
  (ref) => const FlutterSecureCredentialStore(),
);
