import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Small wrapper around speech_to_text so the UI can fail gracefully when
/// speech recognition is unavailable or permission is denied.
class SpeechInputService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _available = false;
  bool _listening = false;

  bool get isAvailable => _available;
  bool get isListening => _listening;

  Future<bool> initialize({
    required void Function(String status) onStatus,
    required void Function(String error) onError,
  }) async {
    if (_available) return true;
    try {
      _available = await _speech.initialize(
        onStatus: (status) {
          _listening = _speech.isListening;
          onStatus(status);
        },
        onError: (error) {
          _listening = false;
          onError(error.errorMsg);
        },
      );
    } catch (_) {
      _available = false;
      _listening = false;
    }
    return _available;
  }

  Future<bool> startListening({
    required void Function(SpeechRecognitionResult result) onResult,
  }) async {
    if (!_available || _listening) return false;
    try {
      _listening = true;
      await _speech.listen(
        onResult: onResult,
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.dictation,
          partialResults: true,
          cancelOnError: false,
        ),
      );
      return true;
    } catch (_) {
      _listening = false;
      return false;
    }
  }

  Future<void> stopListening() async {
    if (!_listening) return;
    try {
      await _speech.stop();
    } catch (_) {
      // Ignore stop errors; text fallback remains available.
    } finally {
      _listening = false;
    }
  }

  Future<void> cancel() async {
    try {
      await _speech.cancel();
    } catch (_) {
      // Ignore cancel errors.
    } finally {
      _listening = false;
    }
  }
}
