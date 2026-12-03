import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/device_speech_service.dart';
import '../data/device_tts_service.dart';
import '../data/speech_service.dart';
import 'voice_controller.dart';
import 'voice_state.dart';

final speechServiceProvider = Provider<SpeechService>(
  (ref) => DeviceSpeechService(),
);

final ttsServiceProvider = Provider<TtsService>((ref) => DeviceTtsService());

/// One voice command, from recording to saving.
final voiceControllerProvider =
    NotifierProvider.autoDispose<VoiceController, VoiceState>(
      VoiceController.new,
    );
