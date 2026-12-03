import 'package:hisabi/features/voice/data/speech_service.dart';

/// Speech recognizer that "hears" queued phrases, one per `listen`.
class FakeSpeechService implements SpeechService {
  FakeSpeechService(List<String> phrases) : _queue = [...phrases];

  final List<String> _queue;
  bool unavailable = false;
  int listenCount = 0;

  void enqueue(String phrase) => _queue.add(phrase);

  @override
  Future<String> listen({
    void Function(String words)? onPartial,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    listenCount++;
    if (unavailable) {
      throw const SpeechUnavailable('لا يمكن استخدام الميكروفون.');
    }
    final text = _queue.isEmpty ? '' : _queue.removeAt(0);
    onPartial?.call(text);
    return text;
  }

  @override
  Future<void> cancel() async {}
}

/// Text-to-speech that records what it would say.
class FakeTtsService implements TtsService {
  final spoken = <String>[];

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}
