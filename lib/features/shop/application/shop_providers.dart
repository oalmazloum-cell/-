import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../data/firestore_shop_repository.dart';
import '../data/shop_repository.dart';

final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => FirestoreShopRepository(ref.watch(firestorePathsProvider)),
);

/// Runs once per signed-in user to create the shop document if needed.
final shopSetupProvider = FutureProvider<void>(
  (ref) => ref.watch(shopRepositoryProvider).ensureShop(),
);
