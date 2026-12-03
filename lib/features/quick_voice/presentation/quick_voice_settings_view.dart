import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../application/quick_voice_providers.dart';
import 'widgets/battery_tips.dart';
import 'widgets/quick_voice_switch.dart';

/// Settings of the lock-screen microphone notification, with battery notes.
class QuickVoiceSettingsView extends ConsumerStatefulWidget {
  const QuickVoiceSettingsView({super.key, this.header = const []});

  /// Shown above the notification switch (other settings sections).
  final List<Widget> header;

  @override
  ConsumerState<QuickVoiceSettingsView> createState() =>
      _QuickVoiceSettingsViewState();
}

class _QuickVoiceSettingsViewState
    extends ConsumerState<QuickVoiceSettingsView> {
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(quickVoiceSettingsProvider.notifier).setEnabled(on);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            on ? 'تم تشغيل زر الميكروفون في الإشعار' : 'تم إيقاف الإشعار',
          ),
        ),
      );
    } on QuickVoicePermissionDenied catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(quickVoiceSettingsProvider).value;
    final notifier = ref.read(quickVoiceSettingsProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final batteryOk = settings?.batteryUnrestricted ?? false;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ...widget.header,
        QuickVoiceSwitch(
          value: settings?.enabled ?? false,
          busy: _busy || settings == null,
          onChanged: _toggle,
        ),
        const SizedBox(height: 24),
        Text('البطارية', style: textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'بعض الجوالات توقف الإشعارات لتوفير البطارية، فيختفي زر '
          'الميكروفون. لتبقيه دائماً:',
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(
              batteryOk
                  ? Icons.check_circle_outline_rounded
                  : Icons.battery_alert_outlined,
              color: batteryOk ? AppColors.green : AppColors.yellow,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                batteryOk
                    ? 'حسابي مستثنى من توفير البطارية'
                    : 'حسابي غير مستثنى من توفير البطارية',
                style: textTheme.titleMedium?.copyWith(
                  color: batteryOk ? AppColors.green : AppColors.yellow,
                ),
              ),
            ),
          ],
        ),
        if (!batteryOk) ...[
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: notifier.requestBatteryExemption,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.yellow,
              foregroundColor: AppColors.background,
            ),
            icon: const Icon(Icons.battery_charging_full_outlined),
            label: const Text('استثناء حسابي من توفير البطارية'),
          ),
        ],
        const SizedBox(height: 16),
        const BatteryTips(),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: notifier.openAppSettings,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(kMinTapSize, 52),
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
          ),
          icon: const Icon(Icons.settings_outlined),
          label: const Text('فتح إعدادات التطبيق في الجوال'),
        ),
      ],
    );
  }
}
