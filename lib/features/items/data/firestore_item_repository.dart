import '../../../core/firebase/firestore_helpers.dart';
import '../../../core/firebase/firestore_paths.dart';
import '../domain/item_input.dart';
import '../domain/item_validation.dart';
import '../domain/shop_item.dart';
import 'item_mapper.dart';
import 'item_repository.dart';

/// Items in `shops/{shopId}/items`, with offline persistence.
class FirestoreItemRepository implements ItemRepository {
  FirestoreItemRepository(this._paths);

  final FirestorePaths _paths;

  @override
  Stream<List<ShopItem>> watchAll() => _paths.items.snapshots().map(
    (s) => [for (final d in s.docs) itemFromDoc(d)],
  );

  Future<List<ShopItem>> _current() async {
    final snap = await queryCacheFirst(_paths.items);
    return [for (final d in snap.docs) itemFromDoc(d)];
  }

  @override
  Future<ShopItem> add(ItemInput input) async {
    final data = input.cleaned();
    validateItem(data, await _current());
    final ref = _paths.items.doc();
    commitInBackground(_paths.db.batch()..set(ref, itemInputToMap(data)));
    return _toItem(ref.id, data);
  }

  @override
  Future<ShopItem> update(String id, ItemInput input) async {
    final data = input.cleaned();
    validateItem(data, await _current(), editingId: id);
    commitInBackground(
      _paths.db.batch()..set(_paths.items.doc(id), itemInputToMap(data)),
    );
    return _toItem(id, data);
  }

  ShopItem _toItem(String id, ItemInput d) => ShopItem(
    id: id,
    name: d.name,
    aliases: List.unmodifiable(d.aliases),
    unit: d.unit,
    price: d.price,
  );
}
