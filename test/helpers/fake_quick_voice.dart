import 'package:hisabi/features/quick_voice/data/quick_voice_service.dart';

class FakeQuickVoiceService implements QuickVoiceService {
  bool enabled = false;
  bool locked = true;
  int closeCount = 0;
  final saved = <String>[];

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> setEnabled(bool value) async => enabled = value;

  @override
  Future<void> refresh() async {}

  @override
  Future<void> showSaved(String text) async => saved.add(text);

  @override
  Future<bool> isDeviceLocked() async => locked;

  @override
  Future<void> close() async => closeCount++;
}

class FakePermissionsService implements PermissionsService {
  bool notifications = true;
  bool microphone = true;
  bool battery = false;
  int settingsOpened = 0;

  @override
  Future<bool> requestNotifications() async => notifications;

  @override
  Future<bool> requestMicrophone() async => microphone;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => battery;

  @override
  Future<void> requestIgnoreBatteryOptimizations() async => battery = true;

  @override
  Future<void> openAppSettings() async => settingsOpened++;
}
