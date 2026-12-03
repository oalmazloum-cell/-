import 'package:permission_handler/permission_handler.dart' as ph;

import 'quick_voice_service.dart';

/// [PermissionsService] using the permission_handler plugin.
class DevicePermissionsService implements PermissionsService {
  @override
  Future<bool> requestNotifications() async =>
      (await ph.Permission.notification.request()).isGranted;

  @override
  Future<bool> requestMicrophone() async =>
      (await ph.Permission.microphone.request()).isGranted;

  @override
  Future<bool> isIgnoringBatteryOptimizations() =>
      ph.Permission.ignoreBatteryOptimizations.isGranted;

  @override
  Future<void> requestIgnoreBatteryOptimizations() =>
      ph.Permission.ignoreBatteryOptimizations.request();

  @override
  Future<void> openAppSettings() => ph.openAppSettings();
}
