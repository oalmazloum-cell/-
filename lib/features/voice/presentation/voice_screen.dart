import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../application/voice_providers.dart';
import '../application/voice_state.dart';
import 'widgets/voice_actions_bar.dart';
import 'widgets/voice_confirm_view.dart';
import 'widgets/voice_listening_view.dart';
import 'widgets/voice_message_view.dart';

/// Voice command: records, shows "هذا ما فهمته", and saves only after
/// "حفظ" or a spoken "نعم".
class VoiceScreen extends ConsumerStatefulWidget {
  const VoiceScreen({super.key});

  @override
  ConsumerState<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends ConsumerState<VoiceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(voiceControllerProvider.notifier).start(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(voiceControllerProvider.select((s) => s.stage), (_, stage) {
      if (stage == VoiceStage.cancelled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم الإلغاء، لم يُحفظ شيء')),
        );
        Navigator.of(context).pop();
      }
    });
    final state = ref.watch(voiceControllerProvider);
    final controller = ref.read(voiceControllerProvider.notifier);

    final Widget body;
    Widget? bottom;
    switch (state.stage) {
      case VoiceStage.listening:
        body = VoiceListeningView(
          partialText: state.partialText,
          onCancel: controller.cancel,
        );
      case VoiceStage.failed:
        body = VoiceMessageView(
          icon: Icons.mic_off_outlined,
          color: AppColors.yellow,
          message: state.message ?? '',
          primaryLabel: 'إعادة التسجيل',
          onPrimary: controller.start,
          secondaryLabel: 'رجوع',
          onSecondary: () => Navigator.of(context).pop(),
        );
      case VoiceStage.saved:
        body = VoiceMessageView(
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.green,
          message: state.message ?? '',
          primaryLabel: 'تسجيل جديد',
          onPrimary: controller.start,
          secondaryLabel: 'رجوع',
          onSecondary: () => Navigator.of(context).pop(),
        );
      case VoiceStage.confirming || VoiceStage.saving || VoiceStage.cancelled:
        body = VoiceConfirmView(state: state);
        bottom = VoiceActionsBar(
          canSave: state.draft?.isComplete ?? false,
          busy: state.stage != VoiceStage.confirming,
          editing: state.editing,
          onSave: controller.save,
          onEdit: controller.edit,
          onRetry: controller.start,
          onCancel: controller.cancel,
        );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('التسجيل بالصوت')),
      body: body,
      bottomNavigationBar: bottom,
    );
  }
}
