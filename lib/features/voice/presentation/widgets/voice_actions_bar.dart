import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// حفظ / تعديل / إعادة التسجيل / إلغاء.
class VoiceActionsBar extends StatelessWidget {
  const VoiceActionsBar({
    super.key,
    required this.canSave,
    required this.busy,
    required this.editing,
    this.canEdit = true,
    required this.onSave,
    required this.onEdit,
    required this.onRetry,
    required this.onCancel,
  });

  final bool canSave;
  final bool busy;
  final bool editing;

  /// False in record-only mode: the "تعديل" button is hidden.
  final bool canEdit;
  final VoidCallback onSave;
  final VoidCallback onEdit;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: canSave && !busy ? onSave : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text('حفظ'),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (canEdit && !editing) ...[
                Expanded(
                  child: _secondary(
                    'تعديل',
                    Icons.edit_outlined,
                    AppColors.blue,
                    onEdit,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: _secondary(
                  'إعادة التسجيل',
                  Icons.mic_none_rounded,
                  AppColors.orange,
                  onRetry,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _secondary(
                  'إلغاء',
                  Icons.close_rounded,
                  AppColors.textSecondary,
                  onCancel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _secondary(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return OutlinedButton.icon(
      onPressed: busy ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(kMinTapSize, 52),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        foregroundColor: color,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.medium),
        ),
      ),
      icon: Icon(icon, size: 20),
      label: FittedBox(child: Text(label)),
    );
  }
}
