import '../../../core/errors/validation_exception.dart';
import '../../../core/text/arabic_normalizer.dart';
import 'item_input.dart';
import 'shop_item.dart';

/// Validates [input] against the other items. [editingId] is skipped.
void validateItem(
  ItemInput input,
  Iterable<ShopItem> existing, {
  String? editingId,
}) {
  if (input.name.isEmpty) {
    throw const ValidationException('اكتب اسم الصنف');
  }
  if (input.unit.isEmpty) {
    throw const ValidationException('اختر الوحدة');
  }
  if (input.price.isNaN || input.price <= 0) {
    throw const ValidationException('اكتب سعراً صحيحاً أكبر من صفر');
  }
  // A name or alias must point to one item only, so voice matching
  // is never ambiguous.
  final taken = <String, String>{};
  for (final item in existing) {
    if (item.id == editingId) continue;
    for (final n in item.allNames) {
      taken[normalizeArabic(n)] = item.name;
    }
  }
  for (final n in [input.name, ...input.aliases]) {
    final owner = taken[normalizeArabic(n)];
    if (owner != null) {
      throw ValidationException('الاسم "$n" مستخدم للصنف "$owner"');
    }
  }
}
