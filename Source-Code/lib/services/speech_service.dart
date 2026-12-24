/// Optional speech-to-text interface.
/// Planned implementation: `speech_to_text` (BSD-3-Clause, on-device when available).
/// Requires Android `RECORD_AUDIO` permission; always falls back to text input.
abstract class SpeechService {
  Future<bool> isAvailable();
  Future<void> startListening(void Function(String transcript) onResult);
  Future<void> stopListening();
}
