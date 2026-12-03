import '../../../core/text/arabic_normalizer.dart';

/// Common selling units offered in the item form.
const commonUnits = ['كيلو', 'وقية', 'حبة', 'علبة', 'كيس', 'ربطة', 'لتر'];

/// Editable fields of an item, as entered in the form.
class ItemInput {
  const ItemInput({
    required this.name,
    required this.unit,
    required this.price,
    this.aliases = const [],
  });

  final String name;
  final String unit;
  final double price;
  final List<String> aliases;

  /// Trims fields and drops empty or duplicate aliases (and any alias equal
  /// to the name), comparing with Arabic normalization.
  ItemInput cleaned() {
    final cleanName = _clean(name);
    final seen = {normalizeArabic(cleanName)};
    final cleanAliases = <String>[];
    for (final alias in aliases.map(_clean)) {
      if (alias.isEmpty) continue;
      if (seen.add(normalizeArabic(alias))) cleanAliases.add(alias);
    }
    return ItemInput(
      name: cleanName,
      unit: _clean(unit),
      price: price,
      aliases: cleanAliases,
    );
  }

  static String _clean(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');
}
