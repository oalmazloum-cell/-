import '../../../core/data/in_memory_collection.dart';
import '../../../core/utils/token_generator.dart';
import '../domain/item_input.dart';
import '../domain/item_validation.dart';
import '../domain/shop_item.dart';
import 'item_repository.dart';

/// Temporary in-memory [ItemRepository] (data is lost on restart).
class InMemoryItemRepository implements ItemRepository {
  final _store = InMemoryCollection<ShopItem>((i) => i.id);

  @override
  Stream<List<ShopItem>> watchAll() => _store.watch();

  @override
  Future<ShopItem> add(ItemInput input) async {
    final data = input.cleaned();
    validateItem(data, _store.snapshot);
    final item = _build(generateId(), data);
    _store.put(item);
    return item;
  }

  @override
  Future<ShopItem> update(String id, ItemInput input) async {
    if (_store.get(id) == null) throw StateError('Item $id not found');
    final data = input.cleaned();
    validateItem(data, _store.snapshot, editingId: id);
    final item = _build(id, data);
    _store.put(item);
    return item;
  }

  ShopItem _build(String id, ItemInput data) => ShopItem(
    id: id,
    name: data.name,
    aliases: List.unmodifiable(data.aliases),
    unit: data.unit,
    price: data.price,
  );
}
