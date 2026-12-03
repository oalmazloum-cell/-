import 'package:material_ui/material_ui.dart';

import '../../app_lock/presentation/app_lock_settings_section.dart';
import '../../quick_voice/presentation/quick_voice_settings_view.dart';

/// App settings: lock, then the lock-screen microphone notification.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: QuickVoiceSettingsView(
        header: [
          Text('الأمان', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          const AppLockSettingsSection(),
          const SizedBox(height: 24),
          Text('التسجيل السريع', style: textTheme.titleLarge),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
