import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../voice/application/voice_providers.dart';
import '../../voice/application/voice_state.dart';
import '../../voice/presentation/voice_screen.dart';
import '../application/quick_voice_providers.dart';
import 'widgets/locked_badge.dart';

/// Record-only voice screen opened from the notification (also over the
/// lock screen). After saving, the notification shows "تم الحفظ: …".
class LockVoiceScreen extends ConsumerStatefulWidget {
  const LockVoiceScreen({super.key});

  @override
  ConsumerState<LockVoiceScreen> createState() => _LockVoiceScreenState();
}

class _LockVoiceScreenState extends ConsumerState<LockVoiceScreen> {
  bool _locked = true;

  @override
  void initState() {
    super.initState();
    ref.read(quickVoiceServiceProvider).isDeviceLocked().then((locked) {
      if (mounted) setState(() => _locked = locked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.read(quickVoiceServiceProvider);
    ref.listen(voiceControllerProvider, (previous, next) {
      if (next.stage == VoiceStage.saved &&
          previous?.stage != VoiceStage.saved &&
          next.message != null) {
        service.showSaved(next.message!);
      }
    });
    return VoiceScreen(
      lockMode: true,
      onClose: service.close,
      banner: LockedBadge(locked: _locked),
    );
  }
}
