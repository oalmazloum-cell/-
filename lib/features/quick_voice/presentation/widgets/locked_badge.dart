import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// "الجوال مقفل · تسجيل فقط" strip on the record-only screen.
class LockedBadge extends StatelessWidget {
  const LockedBadge({super.key, required this.locked});

  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 4, 18, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.yellow.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.small),
        border: Border.all(color: AppColors.yellow.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            locked ? Icons.lock_outline_rounded : Icons.mic_none_rounded,
            size: 20,
            color: AppColors.yellow,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              locked ? 'الجوال مقفل · تسجيل فقط' : 'تسجيل سريع · تسجيل فقط',
              style: const TextStyle(
                color: AppColors.yellow,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
