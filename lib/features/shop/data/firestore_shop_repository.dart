import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/config/app_config.dart';
import '../../../core/firebase/firestore_helpers.dart';
import '../../../core/firebase/firestore_paths.dart';
import 'shop_repository.dart';

class FirestoreShopRepository implements ShopRepository {
  FirestoreShopRepository(this._paths);

  final FirestorePaths _paths;

  @override
  Future<void> ensureShop() async {
    final batch = _paths.db.batch()
      ..set(_paths.shop, {
        'name': AppConfig.shopName,
        'ownerUid': _paths.shopId,
      }, SetOptions(merge: true));
    commitInBackground(batch);
  }
}
