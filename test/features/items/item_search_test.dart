import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/items/application/item_search.dart';
import 'package:hisabi/features/items/domain/shop_item.dart';

ShopItem _i(String name, [List<String> aliases = const []]) =>
    ShopItem(id: name, name: name, aliases: aliases, unit: 'كيلو', price: 1);

void main() {
  final items = [
    _i('دجاج', ['جاجة', 'فرخة']),
    _i('بندورة', ['طماطم']),
    _i('أرز'),
  ];

  test('finds by alias with different spelling', () {
    expect(searchItems(items, 'جاجه').single.name, 'دجاج');
    expect(searchItems(items, 'فرخه').single.name, 'دجاج');
  });

  test('finds by name without hamza and with diacritics', () {
    expect(searchItems(items, 'ارز').single.name, 'أرز');
    expect(searchItems(items, 'بَنْدورة').single.name, 'بندورة');
  });

  test('empty query returns all; unknown returns none', () {
    expect(searchItems(items, ''), items);
    expect(searchItems(items, 'سكر'), isEmpty);
  });

  test('sortByName orders by normalized name', () {
    expect(sortByName(items).map((i) => i.name), ['أرز', 'بندورة', 'دجاج']);
  });
}
