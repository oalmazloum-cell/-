import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// The on/off card for the lock-screen microphone notification.
class QuickVoiceSwitch extends StatelessWidget {
  const QuickVoiceSwitch({
    super.key,
    required this.value,
    required this.busy,
    required this.onChanged,
  });

  final bool value;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        side: BorderSide(
          color: value
              ? AppColors.orange.withValues(alpha: 0.6)
              : AppColors.border,
        ),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: busy ? null : onChanged,
        activeThumbColor: AppColors.orange,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
        ),
        secondary: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppGradients.mic,
          ),
          child: const Icon(Icons.mic_none_rounded),
        ),
        title: Text('زر الميكروفون في الإشعار', style: textTheme.titleMedium),
        subtitle: Text(
          'إشعار دائم فيه زر تسجيل يعمل حتى والجوال مقفل. '
          'يفتح شاشة تسجيل فقط، ولا يُظهر حسابات الزبائن.',
          style: textTheme.bodySmall?.copyWith(height: 1.5),
        ),
      ),
    );
  }
}
