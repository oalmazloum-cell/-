import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Raised round microphone button with an orange glow.
class MicButton extends StatelessWidget {
  const MicButton({super.key, required this.onPressed, this.size = 70});

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'تسجيل بالصوت',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppGradients.mic,
          border: Border.all(color: AppColors.background, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.55),
              blurRadius: 26,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: const Icon(
              Icons.mic_none_rounded,
              size: 32,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
