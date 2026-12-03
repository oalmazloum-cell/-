import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/app_lock/application/app_lock_controller.dart';
import 'package:hisabi/features/app_lock/data/app_lock_store.dart';
import 'package:hisabi/features/app_lock/domain/pin_hash.dart';

import '../../helpers/fake_app_lock.dart';

void main() {
  late FakeAppLockStore store;
  late FakeBiometricService bio;
  late DateTime now;
  late ProviderContainer container;

  ProviderContainer make() => ProviderContainer(
    overrides: [
      appLockStoreProvider.overrideWithValue(store),
      biometricServiceProvider.overrideWithValue(bio),
      appLockClockProvider.overrideWithValue(() => now),
    ],
  );

  setUp(() {
    store = FakeAppLockStore();
    bio = FakeBiometricService();
    now = DateTime(2026, 12, 3, 10);
    container = make();
  });
  tearDown(() => container.dispose());

  AppLockController ctrl() => container.read(appLockProvider.notifier);
  Future<AppLockState> state() => container.read(appLockProvider.future);

  test('الرمز يُحفظ مشفّراً وليس كما هو', () async {
    await state();
    await ctrl().setPin('1234');
    expect(store.settings.enabled, isTrue);
    expect(store.settings.pinHash, isNot(contains('1234')));
    expect(store.settings.pinHash, hashPin('1234', store.settings.salt!));
    expect((await state()).locked, isFalse);
  });

  test('عند فتح التطبيق مع قفل مفعّل يكون مقفلاً', () async {
    store.settings = AppLockSettings(
      pinHash: hashPin('1234', 'salt'),
      salt: 'salt',
    );
    expect((await state()).locked, isTrue);
    expect(await ctrl().unlockWithPin('0000'), isFalse);
    expect((await state()).locked, isTrue);
    expect(await ctrl().unlockWithPin('1234'), isTrue);
    expect((await state()).locked, isFalse);
  });

  test('بدون قفل لا يكون مقفلاً', () async {
    expect((await state()).locked, isFalse);
  });

  test('5 محاولات خاطئة توقف المحاولة 30 ثانية', () async {
    store.settings = AppLockSettings(pinHash: hashPin('1234', 's'), salt: 's');
    await state();
    for (var i = 0; i < maxPinAttempts; i++) {
      await ctrl().unlockWithPin('9999');
    }
    expect((await state()).blockedUntil, isNotNull);
    expect(await ctrl().unlockWithPin('1234'), isFalse, reason: 'blocked');
    now = now.add(pinLockout);
    expect(await ctrl().unlockWithPin('1234'), isTrue);
  });

  test('يقفل بعد 30 ثانية في الخلفية فقط', () async {
    await state();
    await ctrl().setPin('1234');

    ctrl().onBackground();
    now = now.add(const Duration(seconds: 10));
    ctrl().onForeground();
    expect((await state()).locked, isFalse);

    ctrl().onBackground();
    now = now.add(relockAfter);
    ctrl().onForeground();
    expect((await state()).locked, isTrue);
  });

  test('البصمة تفتح إذا كانت مفعّلة ومتاحة', () async {
    bio.available = true;
    store.settings = AppLockSettings(
      pinHash: hashPin('1234', 's'),
      salt: 's',
      biometricEnabled: true,
    );
    expect((await state()).canUseBiometric, isTrue);
    expect(await ctrl().unlockWithBiometric(), isTrue);
    expect((await state()).locked, isFalse);
  });

  test('البصمة الفاشلة لا تفتح', () async {
    bio
      ..available = true
      ..succeeds = false;
    store.settings = AppLockSettings(
      pinHash: hashPin('1234', 's'),
      salt: 's',
      biometricEnabled: true,
    );
    await state();
    expect(await ctrl().unlockWithBiometric(), isFalse);
    expect((await state()).locked, isTrue);
  });

  test('إيقاف القفل يمسح الرمز', () async {
    await state();
    await ctrl().setPin('1234');
    await ctrl().disable();
    expect(store.settings.enabled, isFalse);
  });

  test('صحة الرمز', () {
    expect(isValidPin('1234'), isTrue);
    expect(isValidPin('123'), isFalse);
    expect(isValidPin('12a4'), isFalse);
    expect(hashPin('1234', 'a'), isNot(hashPin('1234', 'b')));
  });
}
