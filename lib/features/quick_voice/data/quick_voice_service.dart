/// The always-on notification with the microphone button (Android side).
abstract class QuickVoiceService {
  Future<bool> isEnabled();

  /// Shows or removes the notification and remembers the choice (it comes
  /// back after a reboot).
  Future<void> setEnabled(bool enabled);

  /// Re-posts the notification if it is enabled.
  Future<void> refresh();

  /// Shows "تم الحفظ: …" in the notification.
  Future<void> showSaved(String text);

  /// Whether the phone is locked right now.
  Future<bool> isDeviceLocked();

  /// Closes the record-only screen.
  Future<void> close();
}

/// Runtime permissions needed by the quick-voice notification.
abstract class PermissionsService {
  /// Asks for the notification permission (Android 13+). True if granted.
  Future<bool> requestNotifications();

  /// Asks for the microphone permission. True if granted.
  Future<bool> requestMicrophone();

  Future<bool> isIgnoringBatteryOptimizations();

  /// Shows the system dialog to stop battery optimization for the app.
  Future<void> requestIgnoreBatteryOptimizations();

  /// Opens the app's page in the phone settings.
  Future<void> openAppSettings();
}
