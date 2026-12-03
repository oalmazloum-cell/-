import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Large round microphone with the brand gradient and an orange glow.
class VoiceMicBadge extends StatelessWidget {
  const VoiceMicBadge({super.key, this.active = true, this.size = 132});

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.mic,
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: active ? 0.6 : 0.25),
            blurRadius: active ? 48 : 20,
            spreadRadius: active ? 6 : 0,
          ),
        ],
      ),
      child: Icon(
        active ? Icons.mic_none_rounded : Icons.mic_off_outlined,
        size: size * 0.42,
        color: AppColors.textPrimary,
      ),
    );
  }
}
