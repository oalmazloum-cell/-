import 'package:hisabi/features/app_lock/data/app_lock_store.dart';

class FakeAppLockStore implements AppLockStore {
  FakeAppLockStore([this.settings = const AppLockSettings()]);

  AppLockSettings settings;

  @override
  Future<AppLockSettings> load() async => settings;

  @override
  Future<void> save(AppLockSettings s) async => settings = s;
}

class FakeBiometricService implements BiometricService {
  FakeBiometricService({this.available = false, this.succeeds = true});

  bool available;
  bool succeeds;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate() async {
    prompts++;
    return succeeds;
  }
}
