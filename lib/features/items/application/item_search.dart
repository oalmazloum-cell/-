import '../../../core/text/arabic_normalizer.dart';
import '../domain/shop_item.dart';

/// Filters items by name or any alias using Arabic normalization.
List<ShopItem> searchItems(List<ShopItem> items, String query) {
  final q = normalizeArabic(query);
  if (q.isEmpty) return items;
  return items
      .where((i) => i.allNames.any((n) => normalizeArabic(n).contains(q)))
      .toList();
}

/// Sorts alphabetically by normalized name.
List<ShopItem> sortByName(List<ShopItem> items) => [...items]
  ..sort((a, b) => normalizeArabic(a.name).compareTo(normalizeArabic(b.name)));
