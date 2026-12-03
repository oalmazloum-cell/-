import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/app.dart';
import 'package:hisabi/features/auth/application/auth_providers.dart';
import 'package:hisabi/features/auth/data/auth_repository.dart';
import 'package:hisabi/features/customers/application/customer_providers.dart';
import 'package:hisabi/features/customers/data/in_memory_customer_repository.dart';
import 'package:hisabi/features/items/application/item_providers.dart';
import 'package:hisabi/features/items/data/in_memory_item_repository.dart';
import 'package:hisabi/features/items/data/item_repository.dart';
import 'package:hisabi/features/shop/application/shop_providers.dart';
import 'package:hisabi/features/shop/data/shop_repository.dart';
import 'package:hisabi/features/transactions/application/transaction_providers.dart';
import 'package:hisabi/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hisabi/features/quick_voice/application/quick_voice_providers.dart';

import 'package:hisabi/features/app_lock/application/app_lock_controller.dart';

import 'fake_app_lock.dart';
import 'fake_auth_repository.dart';
import 'fake_quick_voice.dart';

class _NoopShopRepository implements ShopRepository {
  @override
  Future<void> ensureShop() async {}
}

/// Pumps the whole app on a phone-sized screen, signed in, with empty
/// in-memory repositories (unless given).
Future<void> pumpApp(
  WidgetTester tester, {
  InMemoryCustomerRepository? customers,
  ItemRepository? items,
  InMemoryTransactionRepository? transactions,
  AuthRepository? auth,
  List<Object> extraOverrides = const [],
  FakeQuickVoiceService? quickVoice,
  FakePermissionsService? permissions,
  FakeAppLockStore? lockStore,
  FakeBiometricService? biometric,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final customerRepo = customers ?? InMemoryCustomerRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWith(
          (ref) => auth ?? FakeAuthRepository(signedInUid: 'owner'),
        ),
        shopRepositoryProvider.overrideWith((ref) => _NoopShopRepository()),
        customerRepositoryProvider.overrideWith((ref) => customerRepo),
        itemRepositoryProvider.overrideWith(
          (ref) => items ?? InMemoryItemRepository(),
        ),
        transactionRepositoryProvider.overrideWith(
          (ref) => transactions ?? InMemoryTransactionRepository(customerRepo),
        ),
        quickVoiceServiceProvider.overrideWithValue(
          quickVoice ?? FakeQuickVoiceService(),
        ),
        permissionsServiceProvider.overrideWithValue(
          permissions ?? FakePermissionsService(),
        ),
        appLockStoreProvider.overrideWithValue(lockStore ?? FakeAppLockStore()),
        biometricServiceProvider.overrideWithValue(
          biometric ?? FakeBiometricService(),
        ),
        ...extraOverrides.cast(),
      ],
      child: const HisabiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps [finder] after scrolling it into view.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
