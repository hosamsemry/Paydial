import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Result emitted while the microphone is listening.
class SpeechTranscriptEvent {
  final String text;
  final bool isFinal;

  const SpeechTranscriptEvent({
    required this.text,
    required this.isFinal,
  });
}

/// Abstract voice-capture contract so UI and tests are decoupled from native
/// speech platform channels.
abstract class SpeechCaptureService {
  bool get isListening;

  /// Initializes the platform speech engine and requests mic permission if
  /// needed. Returns `true` if speech recognition is available.
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String errorMessage)? onError,
  });

  /// Starts listening for speech in [localeId] (e.g. `ar_EG`, `en_US`).
  Future<bool> startListening({
    required String localeId,
    required void Function(SpeechTranscriptEvent event) onResult,
  });

  /// Stops listening gracefully and flushes final recognition results.
  Future<void> stopListening();

  /// Cancels an active listening session immediately.
  Future<void> cancel();
}

/// Production [SpeechCaptureService] backed by `speech_to_text` (Android
/// `SpeechRecognizer` / iOS `SFSpeechRecognizer`).
class SpeechToTextCaptureService implements SpeechCaptureService {
  final stt.SpeechToText _speech;
  bool _initialized = false;
  List<stt.LocaleName> _locales = const [];

  // Indirection ensures reopening QuickAddSheet always rebinds callbacks even
  // though `SpeechToText.initialize` only registers native handlers once.
  void Function(String status)? _onStatus;
  void Function(String errorMessage)? _onError;

  SpeechToTextCaptureService([stt.SpeechToText? speech])
      : _speech = speech ?? stt.SpeechToText();

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String errorMessage)? onError,
  }) async {
    _onStatus = onStatus;
    _onError = onError;

    if (_initialized) {
      return true;
    }

    try {
      final available = await _speech.initialize(
        onStatus: (status) => _onStatus?.call(status),
        onError: (err) => _onError?.call(err.errorMsg),
      );
      _initialized = available;
      if (available) {
        try {
          _locales = await _speech.locales();
        } catch (_) {
          _locales = const [];
        }
      }
      return available;
    } catch (e) {
      _onError?.call(e.toString());
      return false;
    }
  }

  @override
  Future<bool> startListening({
    required String localeId,
    required void Function(SpeechTranscriptEvent event) onResult,
  }) async {
    if (!_initialized) {
      final ok = await initialize(onStatus: _onStatus, onError: _onError);
      if (!ok) return false;
    }

    final resolvedLocale = resolveSpeechLocale(
      requested: localeId,
      availableLocales: _locales.map((l) => l.localeId).toList(growable: false),
    );

    try {
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          localeId: resolvedLocale,
          listenFor: const Duration(seconds: 25),
          pauseFor: const Duration(seconds: 3),
          listenMode: stt.ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (result) {
          onResult(
            SpeechTranscriptEvent(
              text: result.recognizedWords,
              isFinal: result.finalResult,
            ),
          );
        },
      );
      return true;
    } catch (e) {
      _onError?.call(e.toString());
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }

  @override
  Future<void> cancel() async {
    if (_speech.isListening) {
      await _speech.cancel();
    }
  }

  /// Resolves [requested] (e.g. `ar_EG`) against [availableLocales]:
  /// 1. Exact match (ignoring `_` vs `-` and case).
  /// 2. Any installed locale sharing the language prefix (e.g. `ar_SA` / `ar-EG`).
  /// 3. Falls back to [requested] formatted as BCP-47 (`ar-EG`) rather than
  ///    `null`, because Android's `locales()` query frequently returns only the
  ///    active system locale even when Google Speech supports Arabic.
  static String resolveSpeechLocale({
    required String requested,
    required List<String> availableLocales,
  }) {
    final trimmed = requested.trim();
    if (trimmed.isEmpty) return 'en-US';

    final normReq = trimmed.replaceAll('-', '_').toLowerCase();
    for (final loc in availableLocales) {
      if (loc.replaceAll('-', '_').toLowerCase() == normReq) {
        return loc;
      }
    }

    final langPrefix = normReq.split('_').first;
    for (final loc in availableLocales) {
      final locNorm = loc.replaceAll('-', '_').toLowerCase();
      if (locNorm == langPrefix || locNorm.startsWith('${langPrefix}_')) {
        return loc;
      }
    }

    return trimmed.replaceAll('_', '-');
  }
}
