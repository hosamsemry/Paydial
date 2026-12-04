import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/database/app_database.dart';
import 'package:paydial/core/providers/database_providers.dart';
import 'package:paydial/core/security/monotonic_clock.dart';
import 'package:paydial/core/security/secure_credential_store.dart';

const String _pinEnabledKey = 'pin_enabled';
const String _pinHashKey = 'pin_hash';
const String pinFailedAttemptsKey = 'pin_failed_attempts';
const String pinLockoutUntilKey = 'pin_lockout_until';
const String _pinLockoutMonoStartMsKey = 'pin_lockout_mono_start_ms';
const String _pinLockoutMonoUntilMsKey = 'pin_lockout_mono_until_ms';

/// Settings that belong to this device's PIN state and must never be taken
/// from a backup when the user keeps their current PIN.
const Set<String> pinCredentialSettingKeys = {
  _pinEnabledKey,
  _pinHashKey,
  pinFailedAttemptsKey,
  pinLockoutUntilKey,
  _pinLockoutMonoStartMsKey,
  _pinLockoutMonoUntilMsKey,
};

/// Outcome of [SecurityService.attemptPin].
class PinAttemptResult {
  final bool success;

  /// How long PIN entry is blocked from now (zero when not locked out).
  final Duration lockout;

  /// Wrong attempts left before the next lockout starts (0 once locking).
  final int attemptsBeforeLockout;

  const PinAttemptResult._(
    this.success,
    this.lockout,
    this.attemptsBeforeLockout,
  );

  const PinAttemptResult.success() : this._(true, Duration.zero, 0);

  bool get isLockedOut => lockout > Duration.zero;
}

/// Static salt used by the original (v1) hashing scheme. Kept only so that
/// existing installs and old backups can still be verified and upgraded.
const String _legacyPinSalt = 'money_tracker_salt_v1';

/// Prefix of the current self-describing hash format:
/// `pbkdf2-sha256$<iterations>$<base64 salt>$<base64 hash>`.
const String _pbkdf2Scheme = 'pbkdf2-sha256';

/// Stored PIN credentials use PBKDF2-HMAC-SHA256 with a random per-PIN salt,
/// persisted in platform secure storage (Android Keystore / iOS Keychain).
///
/// Legacy credentials found in SQLite `app_settings` are transparently migrated
/// into [secureStore] and removed from `app_settings` on first access.
class SecurityService {
  final AppDatabase db;
  final SecureCredentialStore secureStore;
  final MonotonicClock monotonicClock;
  final DateTime Function() _now;

  /// PBKDF2 iteration count for newly stored PINs.
  final int iterations;

  /// Whether to run PBKDF2 on a background isolate (keeps the UI responsive).
  /// Disable in widget tests, where isolates don't complete under the fake clock.
  final bool runInBackground;

  static const int defaultIterations = 100000;

  /// Wrong PINs allowed before lockouts start.
  static const int freeAttempts = 5;
  static const Duration baseLockout = Duration(seconds: 30);
  static const Duration maxLockout = Duration(hours: 1);
  static const int _saltLength = 16;
  static const int _keyLength = 32;

  SecurityService(
    this.db, {
    SecureCredentialStore? secureStore,
    MonotonicClock? monotonicClock,
    DateTime Function()? now,
    this.iterations = defaultIterations,
    this.runInBackground = true,
  }) : assert(iterations > 0),
       secureStore = secureStore ?? InMemorySecureCredentialStore(),
       monotonicClock = monotonicClock ?? const PlatformMonotonicClock(),
       _now = now ?? DateTime.now;

  /// Checks if PIN lock is enabled.
  Future<bool> isPinEnabled() async {
    final entry = await _getCredential(_pinEnabledKey);
    return entry == 'true';
  }

  /// Verifies if [pin] matches the stored PIN hash.
  ///
  /// Legacy (static-salt SHA-256) hashes and hashes with fewer iterations than
  /// [iterations] are transparently upgraded after a successful verification.
  Future<bool> verifyPin(String pin) async {
    final stored = await _getCredential(_pinHashKey);
    if (stored == null || stored.isEmpty) return false;

    final parsed = _ParsedPinHash.tryParse(stored);
    if (parsed != null) {
      final candidate = await _derive(pin, parsed.salt, parsed.iterations);
      final ok = _constantTimeEquals(candidate, parsed.hash);
      if (ok && parsed.iterations < iterations) {
        await _storeHash(pin);
      }
      return ok;
    }

    // Legacy v1 format: hex SHA-256 of "$pin:$_legacyPinSalt".
    final legacy = (await Sha256().hash(
      utf8.encode('$pin:$_legacyPinSalt'),
    )).bytes;
    final ok = _constantTimeEquals(
      Uint8List.fromList(legacy),
      _tryDecodeHex(stored),
    );
    if (ok) {
      await _storeHash(pin);
    }
    return ok;
  }

  /// Lockout for the [failures]-th consecutive wrong PIN: none for the first
  /// [freeAttempts], then [baseLockout] doubling per failure, capped at
  /// [maxLockout].
  static Duration lockoutForFailures(int failures) {
    if (failures < freeAttempts) return Duration.zero;
    final doublings = failures - freeAttempts;
    if (doublings >= 7) return maxLockout; // 30s * 2^7 already exceeds 1h
    final lockout = baseLockout * (1 << doublings);
    return lockout > maxLockout ? maxLockout : lockout;
  }

  /// Remaining lockout, persisted across restarts in secure storage.
  ///
  /// Uses the device's monotonic clock when available so advancing the system
  /// date/time cannot bypass an active lockout. Falls back to wall-clock time
  /// (clamped to [maxLockout]) across device reboots or when monotonic time is
  /// unavailable.
  Future<Duration> remainingLockout() async {
    final monoNow = await monotonicClock.elapsedRealtimeMs();
    if (monoNow != null) {
      final monoStart = int.tryParse(
        await _getCredential(_pinLockoutMonoStartMsKey) ?? '',
      );
      final monoUntil = int.tryParse(
        await _getCredential(_pinLockoutMonoUntilMsKey) ?? '',
      );
      if (monoStart != null && monoUntil != null && monoNow >= monoStart) {
        final remainingMs = monoUntil - monoNow;
        if (remainingMs <= 0) return Duration.zero;
        final remaining = Duration(milliseconds: remainingMs);
        return remaining > maxLockout ? maxLockout : remaining;
      }
    }

    final raw = await _getCredential(pinLockoutUntilKey);
    final until = raw == null ? null : DateTime.tryParse(raw);
    if (until == null) return Duration.zero;
    final remaining = until.difference(_now());
    if (remaining <= Duration.zero) return Duration.zero;
    final clamped = remaining > maxLockout ? maxLockout : remaining;

    // Re-anchor monotonic lockout after a reboot or legacy migration so the
    // remaining window can no longer be bypassed via wall-clock manipulation.
    if (monoNow != null) {
      await _setCredential(_pinLockoutMonoStartMsKey, '$monoNow');
      await _setCredential(
        _pinLockoutMonoUntilMsKey,
        '${monoNow + clamped.inMilliseconds}',
      );
    }
    return clamped;
  }

  /// Rate-limited PIN check for unlocking. While a lockout is active the PIN
  /// is not even evaluated. Failures persist in secure storage across restarts;
  /// a correct PIN clears them.
  Future<PinAttemptResult> attemptPin(String pin) async {
    final pending = await remainingLockout();
    if (pending > Duration.zero) {
      return PinAttemptResult._(false, pending, 0);
    }

    if (await verifyPin(pin)) {
      await clearFailedAttempts();
      return const PinAttemptResult.success();
    }

    final failures =
        (int.tryParse(await _getCredential(pinFailedAttemptsKey) ?? '') ?? 0) +
        1;
    final lockout = lockoutForFailures(failures);
    await _setCredential(pinFailedAttemptsKey, '$failures');
    if (lockout > Duration.zero) {
      await _setCredential(
        pinLockoutUntilKey,
        _now().add(lockout).toIso8601String(),
      );
      final monoNow = await monotonicClock.elapsedRealtimeMs();
      if (monoNow != null) {
        await _setCredential(_pinLockoutMonoStartMsKey, '$monoNow');
        await _setCredential(
          _pinLockoutMonoUntilMsKey,
          '${monoNow + lockout.inMilliseconds}',
        );
      }
    }
    final left = failures >= freeAttempts ? 0 : freeAttempts - failures;
    return PinAttemptResult._(false, lockout, left);
  }

  /// Resets the failure counter, e.g. after a successful biometric unlock.
  Future<void> clearFailedAttempts() async {
    await _deleteCredentials([
      pinFailedAttemptsKey,
      pinLockoutUntilKey,
      _pinLockoutMonoStartMsKey,
      _pinLockoutMonoUntilMsKey,
    ]);
  }

  /// Sets a new PIN and enables PIN lock.
  Future<void> setPin(String pin) async {
    final hashed = await _hashNewPin(pin);
    await _setCredential(_pinHashKey, hashed);
    await _setCredential(_pinEnabledKey, 'true');
    await clearFailedAttempts();
  }

  /// Disables PIN lock if [currentPin] is verified.
  Future<bool> disablePin(String currentPin) async {
    final isValid = await verifyPin(currentPin);
    if (!isValid) return false;

    await _setCredential(_pinEnabledKey, 'false');
    return true;
  }

  /// Emergency/safe reset of PIN lock.
  Future<void> resetPin() async {
    await _setCredential(_pinEnabledKey, 'false');
  }

  /// Clears cached credentials in [secureStore] so any credentials restored
  /// into `app_settings` from a backup (when `keepCurrentPin == false`) are
  /// cleanly migrated on next read.
  Future<void> clearSecureCredentialsForRestore() async {
    await _deleteCredentials(pinCredentialSettingKeys.toList(), fromDb: false);
  }

  Future<void> _storeHash(String pin) async {
    await _setCredential(_pinHashKey, await _hashNewPin(pin));
  }

  Future<String> _hashNewPin(String pin) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(_saltLength, (_) => random.nextInt(256)),
    );
    final hash = await _derive(pin, salt, iterations);
    return '$_pbkdf2Scheme\$$iterations\$${base64.encode(salt)}\$${base64.encode(hash)}';
  }

  Future<Uint8List> _derive(String pin, Uint8List salt, int rounds) {
    if (!runInBackground) {
      return pbkdf2HmacSha256(pin, salt, rounds, _keyLength);
    }
    return Isolate.run(() => pbkdf2HmacSha256(pin, salt, rounds, _keyLength));
  }

  /// Reads from [secureStore] first; if missing, transparently migrates any
  /// legacy value from SQLite `app_settings` and removes the plaintext row.
  Future<String?> _getCredential(String key) async {
    final secureValue = await secureStore.read(key);
    if (secureValue != null) return secureValue;

    final legacyValue = await _getLegacySetting(key);
    if (legacyValue == null) return null;

    await secureStore.write(key, legacyValue);
    await _deleteLegacySettings([key]);
    return legacyValue;
  }

  Future<void> _setCredential(String key, String value) async {
    await secureStore.write(key, value);
    await _deleteLegacySettings([key]);
  }

  Future<void> _deleteCredentials(
    List<String> keys, {
    bool fromDb = true,
  }) async {
    for (final key in keys) {
      await secureStore.delete(key);
    }
    if (fromDb) {
      await _deleteLegacySettings(keys);
    }
  }

  Future<String?> _getLegacySetting(String key) async {
    final entry = await (db.select(
      db.appSettingsTable,
    )..where((tbl) => tbl.key.equals(key))).getSingleOrNull();
    return entry?.value;
  }

  Future<void> _deleteLegacySettings(List<String> keys) async {
    await (db.delete(
      db.appSettingsTable,
    )..where((tbl) => tbl.key.isIn(keys))).go();
  }
}

class _ParsedPinHash {
  final int iterations;
  final Uint8List salt;
  final Uint8List hash;

  const _ParsedPinHash(this.iterations, this.salt, this.hash);

  static _ParsedPinHash? tryParse(String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != _pbkdf2Scheme) return null;
    final rounds = int.tryParse(parts[1]);
    if (rounds == null || rounds <= 0) return null;
    try {
      return _ParsedPinHash(
        rounds,
        base64.decode(parts[2]),
        base64.decode(parts[3]),
      );
    } on FormatException {
      return null;
    }
  }
}

/// PBKDF2 (RFC 8018) with HMAC-SHA256 backed by `package:cryptography`.
/// Top-level so it can run in an isolate; public so it can be checked against
/// published test vectors.
Future<Uint8List> pbkdf2HmacSha256(
  String password,
  Uint8List salt,
  int iterations,
  int keyLength,
) async {
  final algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: iterations,
    bits: keyLength * 8,
  );
  final secretKey = await algorithm.deriveKeyFromPassword(
    password: password,
    nonce: salt,
  );
  return Uint8List.fromList(await secretKey.extractBytes());
}

bool _constantTimeEquals(Uint8List a, Uint8List? b) {
  if (b == null || a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

Uint8List? _tryDecodeHex(String hex) {
  if (hex.length.isOdd || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex)) {
    return null;
  }
  final bytes = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return bytes;
}

final securityServiceProvider = Provider<SecurityService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final secureStore = ref.watch(secureCredentialStoreProvider);
  final monotonicClock = ref.watch(monotonicClockProvider);
  return SecurityService(
    db,
    secureStore: secureStore,
    monotonicClock: monotonicClock,
  );
});

class AppLockedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  @override
  set state(bool value) => super.state = value;
}

final isAppLockedProvider = NotifierProvider<AppLockedNotifier, bool>(
  AppLockedNotifier.new,
);
