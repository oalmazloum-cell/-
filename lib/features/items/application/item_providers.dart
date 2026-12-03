import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seed.dart';
import '../data/in_memory_item_repository.dart';
import '../data/item_repository.dart';
import '../domain/shop_item.dart';
import 'item_search.dart';

/// The active item repository (in-memory until phase 4).
final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  final repo = InMemoryItemRepository();
  seedDemoItems(repo);
  return repo;
});

/// All items sorted by name.
final itemsProvider = StreamProvider<List<ShopItem>>(
  (ref) => ref.watch(itemRepositoryProvider).watchAll().map(sortByName),
);

/// Current text in the items search box.
class ItemQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final itemQueryProvider =
    NotifierProvider.autoDispose<ItemQueryNotifier, String>(
      ItemQueryNotifier.new,
    );

/// Items filtered by the search query.
final filteredItemsProvider = Provider.autoDispose<AsyncValue<List<ShopItem>>>((
  ref,
) {
  final query = ref.watch(itemQueryProvider);
  return ref.watch(itemsProvider).whenData((l) => searchItems(l, query));
});
