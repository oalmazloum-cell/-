/// Saved lock settings (on this phone only).
class AppLockSettings {
  const AppLockSettings({
    this.pinHash,
    this.salt,
    this.biometricEnabled = false,
  });

  final String? pinHash;
  final String? salt;
  final bool biometricEnabled;

  bool get enabled => pinHash != null && salt != null;
}

abstract class AppLockStore {
  Future<AppLockSettings> load();

  Future<void> save(AppLockSettings settings);
}

/// Fingerprint / face unlock.
abstract class BiometricService {
  Future<bool> isAvailable();

  /// Shows the system prompt; true when recognized.
  Future<bool> authenticate();
}
