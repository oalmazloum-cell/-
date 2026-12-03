import 'dart:async';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_service.dart';

/// [SpeechService] using the phone's speech recognizer
/// (Google speech services on most Android phones).
class DeviceSpeechService implements SpeechService {
  final SpeechToText _stt = SpeechToText();
  bool _ready = false;
  String? _localeId;
  Completer<String>? _pending;
  String _lastWords = '';

  Future<void> _init() async {
    if (_ready) return;
    final ok = await _stt.initialize(onError: _onError, onStatus: _onStatus);
    if (!ok) {
      throw const SpeechUnavailable(
        'لا يمكن استخدام الميكروفون. اسمح للتطبيق بالميكروفون، '
        'وتأكد أن خدمة "التعرف على الكلام من Google" مثبّتة.',
      );
    }
    _localeId = await _arabicLocale();
    _ready = true;
  }

  /// Picks an Arabic locale, preferring Palestinian/Levantine ones.
  Future<String?> _arabicLocale() async {
    final locales = await _stt.locales();
    final ids = [
      for (final l in locales)
        if (l.localeId.toLowerCase().startsWith('ar')) l.localeId,
    ];
    if (ids.isEmpty) return 'ar';
    for (final pref in const ['PS', 'JO', 'LB', 'SY', 'EG', 'SA']) {
      for (final id in ids) {
        if (id.toUpperCase().endsWith(pref)) return id;
      }
    }
    return ids.first;
  }

  @override
  Future<String> listen({
    void Function(String words)? onPartial,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    await _init();
    await cancel();
    final completer = _pending = Completer<String>();
    _lastWords = '';
    await _stt.listen(
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        listenFor: listenFor,
        pauseFor: pauseFor,
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
      onResult: (SpeechRecognitionResult r) {
        _lastWords = r.recognizedWords;
        onPartial?.call(_lastWords);
        if (r.finalResult) _finish(_lastWords);
      },
    );
    return completer.future;
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus) _finish(_lastWords);
  }

  void _onError(SpeechRecognitionError error) {
    // "No match" / timeouts just mean nothing was understood.
    _finish(_lastWords);
  }

  void _finish(String words) {
    final c = _pending;
    _pending = null;
    if (c != null && !c.isCompleted) c.complete(words.trim());
  }

  @override
  Future<void> cancel() async {
    _finish('');
    if (_stt.isListening) await _stt.cancel();
  }
}
