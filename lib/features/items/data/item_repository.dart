import '../domain/item_input.dart';
import '../domain/shop_item.dart';

/// Storage-agnostic access to the shop's items.
abstract interface class ItemRepository {
  /// All items, emitted again on every change.
  Stream<List<ShopItem>> watchAll();

  /// Throws [ValidationException] if the input is invalid.
  Future<ShopItem> add(ItemInput input);

  /// Throws [ValidationException] if the input is invalid.
  Future<ShopItem> update(String id, ItemInput input);
}
