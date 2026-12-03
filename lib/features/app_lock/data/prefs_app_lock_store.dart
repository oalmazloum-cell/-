import 'package:shared_preferences/shared_preferences.dart';

import 'app_lock_store.dart';

/// [AppLockStore] in the app's private SharedPreferences.
class PrefsAppLockStore implements AppLockStore {
  static const _hash = 'app_lock_pin_hash';
  static const _salt = 'app_lock_salt';
  static const _bio = 'app_lock_biometric';

  @override
  Future<AppLockSettings> load() async {
    final p = SharedPreferencesAsync();
    return AppLockSettings(
      pinHash: await p.getString(_hash),
      salt: await p.getString(_salt),
      biometricEnabled: await p.getBool(_bio) ?? false,
    );
  }

  @override
  Future<void> save(AppLockSettings s) async {
    final p = SharedPreferencesAsync();
    if (s.enabled) {
      await p.setString(_hash, s.pinHash!);
      await p.setString(_salt, s.salt!);
    } else {
      await p.remove(_hash);
      await p.remove(_salt);
    }
    await p.setBool(_bio, s.biometricEnabled);
  }
}
