/// Why listening failed.
class SpeechUnavailable implements Exception {
  const SpeechUnavailable(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Speech-to-text, Arabic.
abstract class SpeechService {
  /// Listens once and returns the final recognized text ('' when nothing
  /// was understood). [onPartial] gets the words while speaking.
  ///
  /// Throws [SpeechUnavailable] when the microphone or recognizer cannot be
  /// used (no permission, no recognition service).
  Future<String> listen({
    void Function(String words)? onPartial,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  });

  /// Stops listening and drops the result.
  Future<void> cancel();
}

/// Text-to-speech, Arabic.
abstract class TtsService {
  /// Speaks [text] and completes when done (or right away if TTS is not
  /// available — speaking is never required to finish a flow).
  Future<void> speak(String text);

  Future<void> stop();
}
