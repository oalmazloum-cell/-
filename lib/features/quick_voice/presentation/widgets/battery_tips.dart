import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Steps that keep the notification alive on Samsung and Xiaomi phones.
class BatteryTips extends StatelessWidget {
  const BatteryTips({super.key});

  static const _samsung = [
    'الإعدادات » التطبيقات » حسابي » البطارية » اختر «غير مقيّد».',
    'الإعدادات » العناية بالجهاز (أو البطارية) » حدود استخدام الخلفية » '
        '«تطبيقات لا تدخل في وضع السكون أبداً» » أضف حسابي.',
    'الإعدادات » الإشعارات » إشعارات شاشة القفل » «إظهار المحتوى».',
  ];

  static const _xiaomi = [
    'الإعدادات » التطبيقات » إدارة التطبيقات » حسابي » فعّل «التشغيل التلقائي».',
    'في نفس الصفحة » توفير البطارية » اختر «بلا قيود».',
    'في نفس الصفحة » الإشعارات » فعّل «إشعارات شاشة القفل».',
    'افتح التطبيقات الأخيرة، اضغط مطوّلاً على حسابي واختر القفل '
        'حتى لا يغلقه تنظيف الذاكرة.',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        _Brand(title: 'جوالات سامسونج', steps: _samsung),
        SizedBox(height: 12),
        _Brand(title: 'جوالات شاومي وريدمي وبوكو', steps: _xiaomi),
      ],
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.title, required this.steps});

  final String title;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.yellow,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
