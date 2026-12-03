/// Units that can be sold in fractions (¼, ½, ¾…).
const _fractionalUnits = {'كيلو', 'لتر'};

bool isFractionalUnit(String unit) => _fractionalUnits.contains(unit.trim());

/// Smallest quantity allowed for [unit].
double minQuantity(String unit) => isFractionalUnit(unit) ? 0.25 : 1;

/// Next quantity when pressing ➕: steps of ¼ below 1 for fractional units,
/// then ½; whole units step by 1.
double stepUp(double quantity, String unit) {
  if (!isFractionalUnit(unit)) return quantity.floorToDouble() + 1;
  return quantity < 1 ? quantity + 0.25 : quantity + 0.5;
}

/// Previous quantity when pressing ➖, or null when the line should be
/// removed (already at the minimum).
double? stepDown(double quantity, String unit) {
  if (quantity <= minQuantity(unit)) return null;
  if (!isFractionalUnit(unit)) return quantity.ceilToDouble() - 1;
  return quantity <= 1 ? quantity - 0.25 : quantity - 0.5;
}

/// Formats a quantity with fraction glyphs: `¼`, `½`, `1½`, `2`, `0.3`.
String formatQuantity(double q) {
  final whole = q.truncate();
  final frac = ((q - whole) * 100).round();
  const glyphs = {25: '¼', 50: '½', 75: '¾'};
  if (frac == 0) return '$whole';
  final glyph = glyphs[frac];
  if (glyph != null) return whole == 0 ? glyph : '$whole$glyph';
  final s = q.toStringAsFixed(2);
  return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

/// e.g. `½ كيلو بندورة`.
String describeLine(double quantity, String unit, String itemName) =>
    '${formatQuantity(quantity)} $unit $itemName';
