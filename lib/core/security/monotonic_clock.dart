import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Monotonic elapsed-realtime clock immune to user changes to the device's
/// wall-clock date/time.
abstract class MonotonicClock {
  /// Milliseconds since device boot (including deep sleep), or `null` when
  /// unavailable on the current platform/test environment.
  Future<int?> elapsedRealtimeMs();
}

/// Native [MonotonicClock] backed by `SystemClock.elapsedRealtime()` on Android
/// and `CLOCK_MONOTONIC_RAW` on iOS via the `com.paydial.app/security` channel.
class PlatformMonotonicClock implements MonotonicClock {
  static const MethodChannel _channel = MethodChannel(
    'com.paydial.app/security',
  );

  const PlatformMonotonicClock();

  @override
  Future<int?> elapsedRealtimeMs() async {
    if (!Platform.isAndroid && !Platform.isIOS) return null;
    try {
      return await _channel.invokeMethod<int>('elapsedRealtimeMs');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

final monotonicClockProvider = Provider<MonotonicClock>(
  (ref) => const PlatformMonotonicClock(),
);
