import 'package:material_ui/material_ui.dart';

import '../../quick_voice/presentation/quick_voice_settings_view.dart';

/// Notification settings: the lock-screen microphone notification.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: const QuickVoiceSettingsView(),
    );
  }
}
