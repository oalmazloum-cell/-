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
  const VoiceScreen({
    super.key,
    this.lockMode = false,
    this.onClose,
    this.banner,
  });

  /// Record-only mode (over the lock screen): no manual editing, no
  /// customer list, and closing ends the screen via [onClose].
  final bool lockMode;

  /// How to leave the screen; defaults to popping the route.
  final VoidCallback? onClose;

  /// Shown above the content, e.g. "الجوال مقفل · تسجيل فقط".
  final Widget? banner;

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

  void _close() =>
      widget.onClose != null ? widget.onClose!() : Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    ref.listen(voiceControllerProvider.select((s) => s.stage), (_, stage) {
      if (stage == VoiceStage.cancelled) {
        if (widget.onClose != null) {
          widget.onClose!();
          return;
        }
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
          secondaryLabel: widget.lockMode ? 'إغلاق' : 'رجوع',
          onSecondary: _close,
        );
      case VoiceStage.saved:
        body = VoiceMessageView(
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.green,
          message: state.message ?? '',
          primaryLabel: 'تسجيل جديد',
          onPrimary: controller.start,
          secondaryLabel: widget.lockMode ? 'إغلاق' : 'رجوع',
          onSecondary: _close,
        );
      case VoiceStage.confirming || VoiceStage.saving || VoiceStage.cancelled:
        body = VoiceConfirmView(state: state, lockMode: widget.lockMode);
        bottom = VoiceActionsBar(
          canSave: state.draft?.isComplete ?? false,
          busy: state.stage != VoiceStage.confirming,
          editing: state.editing,
          canEdit: !widget.lockMode,
          onSave: controller.save,
          onEdit: controller.edit,
          onRetry: controller.start,
          onCancel: controller.cancel,
        );
    }

    final banner = widget.banner;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lockMode ? 'تسجيل سريع' : 'التسجيل بالصوت'),
        automaticallyImplyLeading: !widget.lockMode,
        leading: widget.lockMode
            ? IconButton(
                tooltip: 'إغلاق',
                onPressed: _close,
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
      body: banner == null
          ? body
          : Column(
              children: [
                banner,
                Expanded(child: body),
              ],
            ),
      bottomNavigationBar: bottom,
    );
  }
}
