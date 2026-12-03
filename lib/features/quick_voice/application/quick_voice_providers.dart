import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/channel_quick_voice_service.dart';
import '../data/device_permissions_service.dart';
import '../data/quick_voice_service.dart';

final quickVoiceServiceProvider = Provider<QuickVoiceService>(
  (ref) => ChannelQuickVoiceService(),
);

final permissionsServiceProvider = Provider<PermissionsService>(
  (ref) => DevicePermissionsService(),
);

class QuickVoiceSettings {
  const QuickVoiceSettings({
    required this.enabled,
    required this.batteryUnrestricted,
  });

  /// The notification with the microphone button is on.
  final bool enabled;

  /// The app is excluded from battery optimization.
  final bool batteryUnrestricted;
}

/// Why turning the notification on failed.
class QuickVoicePermissionDenied implements Exception {
  const QuickVoicePermissionDenied(this.message);

  final String message;
}

/// The settings toggle for the lock-screen microphone notification.
class QuickVoiceSettingsNotifier extends AsyncNotifier<QuickVoiceSettings> {
  QuickVoiceService get _service => ref.read(quickVoiceServiceProvider);
  PermissionsService get _permissions => ref.read(permissionsServiceProvider);

  @override
  Future<QuickVoiceSettings> build() => _load();

  Future<QuickVoiceSettings> _load() async => QuickVoiceSettings(
    enabled: await _service.isEnabled(),
    batteryUnrestricted: await _permissions.isIgnoringBatteryOptimizations(),
  );

  /// Turns the notification on (asking for permissions first) or off.
  /// Throws [QuickVoicePermissionDenied] when a permission is refused.
  Future<void> setEnabled(bool enabled) async {
    if (enabled) {
      if (!await _permissions.requestNotifications()) {
        throw const QuickVoicePermissionDenied(
          'لازم تسمح للتطبيق بالإشعارات حتى يظهر زر الميكروفون.',
        );
      }
      if (!await _permissions.requestMicrophone()) {
        throw const QuickVoicePermissionDenied(
          'لازم تسمح للتطبيق باستخدام الميكروفون.',
        );
      }
    }
    await _service.setEnabled(enabled);
    state = AsyncData(await _load());
  }

  Future<void> requestBatteryExemption() async {
    await _permissions.requestIgnoreBatteryOptimizations();
    state = AsyncData(await _load());
  }

  Future<void> openAppSettings() => _permissions.openAppSettings();
}

final quickVoiceSettingsProvider =
    AsyncNotifierProvider<QuickVoiceSettingsNotifier, QuickVoiceSettings>(
      QuickVoiceSettingsNotifier.new,
    );
