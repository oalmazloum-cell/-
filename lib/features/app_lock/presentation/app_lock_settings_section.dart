import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../application/app_lock_controller.dart';
import 'set_pin_screen.dart';

/// "قفل التطبيق" in the settings: PIN on/off, change PIN, fingerprint.
class AppLockSettingsSection extends ConsumerWidget {
  const AppLockSettingsSection({super.key});

  Future<void> _setPin(BuildContext context, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const SetPinScreen()));
    if (saved ?? false) {
      messenger.showSnackBar(SnackBar(content: Text(done)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appLockProvider).value;
    final notifier = ref.read(appLockProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final enabled = s?.enabled ?? false;

    return Material(
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        side: BorderSide(
          color: enabled
              ? AppColors.green.withValues(alpha: 0.6)
              : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: enabled,
            onChanged: s == null
                ? null
                : (on) => on
                      ? _setPin(context, 'تم تشغيل قفل التطبيق')
                      : notifier.disable(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            secondary: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.green,
            ),
            title: Text('قفل التطبيق برمز', style: textTheme.titleMedium),
            subtitle: Text(
              'يطلب رمزاً من 4 أرقام عند فتح التطبيق. زر الميكروفون في '
              'الإشعار يبقى يعمل للتسجيل فقط.',
              style: textTheme.bodySmall?.copyWith(height: 1.5),
            ),
          ),
          if (enabled) ...[
            const Divider(height: 1),
            ListTile(
              minTileHeight: kMinTapSize + 8,
              leading: const Icon(Icons.password_rounded),
              title: const Text('تغيير الرمز'),
              onTap: () => _setPin(context, 'تم تغيير الرمز'),
            ),
            if (s!.biometricAvailable) ...[
              const Divider(height: 1),
              SwitchListTile(
                value: s.settings.biometricEnabled,
                onChanged: notifier.setBiometric,
                secondary: const Icon(Icons.fingerprint),
                title: const Text('الفتح بالبصمة'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
