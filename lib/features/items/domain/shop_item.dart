/// A product sold in the shop.
class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.aliases,
    required this.unit,
    required this.price,
  });

  final String id;
  final String name;

  /// Other names for the same item (e.g. جاجة، فرخة for دجاج).
  final List<String> aliases;

  /// Selling unit: كيلو، وقية، حبة…
  final String unit;

  /// Price per one [unit], in shekels.
  final double price;

  /// Name plus all aliases.
  List<String> get allNames => [name, ...aliases];
}
