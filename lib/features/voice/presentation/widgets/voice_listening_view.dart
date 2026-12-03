import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'voice_mic_badge.dart';

/// Shown while recording: the mic and the words heard so far.
class VoiceListeningView extends StatelessWidget {
  const VoiceListeningView({
    super.key,
    required this.partialText,
    required this.onCancel,
  });

  final String partialText;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          const VoiceMicBadge(),
          const SizedBox(height: 28),
          Text('تكلّم الآن…', style: textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'مثال: سجّل على أحمد كيلو بندورة وجاجة',
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadii.medium),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              partialText.isEmpty ? '…' : partialText,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(kMinTapSize, 52),
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.medium),
                ),
              ),
              icon: const Icon(Icons.close_rounded),
              label: const Text('إلغاء'),
            ),
          ),
        ],
      ),
    );
  }
}
