import 'package:flutter_tts/flutter_tts.dart';

import 'speech_service.dart';

/// [TtsService] using the phone's text-to-speech engine in Arabic.
class DeviceTtsService implements TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(0.5);
    for (final lang in const ['ar-PS', 'ar-JO', 'ar-SA', 'ar']) {
      if (await _tts.isLanguageAvailable(lang) == true) {
        await _tts.setLanguage(lang);
        break;
      }
    }
    _ready = true;
  }

  @override
  Future<void> speak(String text) async {
    try {
      await _init();
      await _tts.speak(text);
    } on Object {
      // No TTS engine: the screen still shows everything.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object {
      // Ignore: nothing is being spoken.
    }
  }
}
