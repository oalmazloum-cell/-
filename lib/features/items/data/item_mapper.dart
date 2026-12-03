import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_helpers.dart';
import '../domain/item_input.dart';
import '../domain/shop_item.dart';

ShopItem itemFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final d = doc.data() ?? const {};
  return ShopItem(
    id: doc.id,
    name: d['name'] as String? ?? '',
    aliases: List.unmodifiable(
      (d['aliases'] as List?)?.whereType<String>() ?? const <String>[],
    ),
    unit: d['unit'] as String? ?? '',
    price: readDouble(d['price']),
  );
}

Map<String, Object?> itemInputToMap(ItemInput i) => {
  'name': i.name,
  'aliases': i.aliases,
  'unit': i.unit,
  'price': i.price,
};
