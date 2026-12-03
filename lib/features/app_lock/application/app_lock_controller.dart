import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/clock.dart';
import '../../../core/utils/token_generator.dart';
import '../data/app_lock_store.dart';
import '../data/device_biometric_service.dart';
import '../data/prefs_app_lock_store.dart';
import '../domain/pin_hash.dart';

final appLockStoreProvider = Provider<AppLockStore>(
  (ref) => PrefsAppLockStore(),
);

final biometricServiceProvider = Provider<BiometricService>(
  (ref) => DeviceBiometricService(),
);

final appLockClockProvider = Provider<Clock>((ref) => systemClock);

/// Wrong PINs allowed before a short wait.
const maxPinAttempts = 5;
const pinLockout = Duration(seconds: 30);

/// The app locks again after being in the background this long.
const relockAfter = Duration(seconds: 30);

class AppLockState {
  const AppLockState({
    required this.settings,
    required this.locked,
    this.biometricAvailable = false,
    this.failedAttempts = 0,
    this.blockedUntil,
  });

  final AppLockSettings settings;
  final bool locked;
  final bool biometricAvailable;
  final int failedAttempts;
  final DateTime? blockedUntil;

  bool get enabled => settings.enabled;

  bool get canUseBiometric => settings.biometricEnabled && biometricAvailable;

  AppLockState copyWith({
    AppLockSettings? settings,
    bool? locked,
    int? failedAttempts,
    DateTime? Function()? blockedUntil,
  }) => AppLockState(
    settings: settings ?? this.settings,
    locked: locked ?? this.locked,
    biometricAvailable: biometricAvailable,
    failedAttempts: failedAttempts ?? this.failedAttempts,
    blockedUntil: blockedUntil != null ? blockedUntil() : this.blockedUntil,
  );
}

/// Optional PIN (and fingerprint) lock for the whole app.
class AppLockController extends AsyncNotifier<AppLockState> {
  AppLockStore get _store => ref.read(appLockStoreProvider);
  DateTime? _backgroundSince;
  bool _authenticating = false;

  @override
  Future<AppLockState> build() async {
    final settings = await _store.load();
    final bio = await ref.read(biometricServiceProvider).isAvailable();
    return AppLockState(
      settings: settings,
      locked: settings.enabled,
      biometricAvailable: bio,
    );
  }

  AppLockState? get _s => state.value;
  DateTime _now() => ref.read(appLockClockProvider)();

  /// Checks [pin]; unlocks when correct. Returns false when wrong or while
  /// blocked after too many attempts.
  Future<bool> unlockWithPin(String pin) async {
    final s = _s;
    if (s == null || !s.enabled) return true;
    final until = s.blockedUntil;
    if (until != null && _now().isBefore(until)) return false;
    if (hashPin(pin, s.settings.salt!) == s.settings.pinHash) {
      state = AsyncData(
        s.copyWith(locked: false, failedAttempts: 0, blockedUntil: () => null),
      );
      return true;
    }
    final failed = s.failedAttempts + 1;
    state = AsyncData(
      failed >= maxPinAttempts
          ? s.copyWith(
              failedAttempts: 0,
              blockedUntil: () => _now().add(pinLockout),
            )
          : s.copyWith(failedAttempts: failed),
    );
    return false;
  }

  Future<bool> unlockWithBiometric() async {
    final s = _s;
    if (s == null || !s.canUseBiometric || _authenticating) return false;
    _authenticating = true;
    try {
      final ok = await ref.read(biometricServiceProvider).authenticate();
      if (ok) {
        state = AsyncData(
          _s!.copyWith(
            locked: false,
            failedAttempts: 0,
            blockedUntil: () => null,
          ),
        );
      }
      return ok;
    } finally {
      _authenticating = false;
    }
  }

  /// Turns the lock on with a new PIN (or changes the PIN).
  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) throw ArgumentError('PIN must be $pinLength digits');
    final salt = generateToken(24);
    final old = _s?.settings ?? const AppLockSettings();
    final settings = AppLockSettings(
      pinHash: hashPin(pin, salt),
      salt: salt,
      biometricEnabled: old.biometricEnabled,
    );
    await _store.save(settings);
    state = AsyncData(_s!.copyWith(settings: settings, locked: false));
  }

  Future<void> disable() async {
    const settings = AppLockSettings();
    await _store.save(settings);
    state = AsyncData(_s!.copyWith(settings: settings, locked: false));
  }

  Future<void> setBiometric(bool enabled) async {
    final s = _s!;
    final settings = AppLockSettings(
      pinHash: s.settings.pinHash,
      salt: s.settings.salt,
      biometricEnabled: enabled,
    );
    await _store.save(settings);
    state = AsyncData(s.copyWith(settings: settings));
  }

  // ---- app lifecycle ----

  void onBackground() {
    if (_authenticating) return;
    _backgroundSince ??= _now();
  }

  void onForeground() {
    final since = _backgroundSince;
    _backgroundSince = null;
    final s = _s;
    if (s == null || !s.enabled || since == null || _authenticating) return;
    if (_now().difference(since) >= relockAfter) {
      state = AsyncData(s.copyWith(locked: true));
    }
  }
}

final appLockProvider = AsyncNotifierProvider<AppLockController, AppLockState>(
  AppLockController.new,
);
