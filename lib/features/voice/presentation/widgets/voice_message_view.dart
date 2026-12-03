import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// A centered result message (error or "تم الحفظ") with two actions.
class VoiceMessageView extends StatelessWidget {
  const VoiceMessageView({
    super.key,
    required this.icon,
    required this.color,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final IconData icon;
  final Color color;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Icon(icon, size: 52, color: color),
          ),
          const SizedBox(height: 24),
          Text(
            message,
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPrimary,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: AppColors.textPrimary,
              ),
              icon: const Icon(Icons.mic_none_rounded),
              label: Text(primaryLabel),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onSecondary,
              style: TextButton.styleFrom(
                minimumSize: const Size(kMinTapSize, 52),
                foregroundColor: AppColors.textSecondary,
              ),
              child: Text(secondaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}
