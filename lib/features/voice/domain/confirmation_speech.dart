import '../../transactions/domain/ledger_transaction.dart';

/// Formats an amount for text-to-speech: "50 شيكل", "12.5 شيكل".
String spokenMoney(double amount) {
  final v = roundMoney(amount);
  final s = v == v.truncateToDouble()
      ? v.toInt().toString()
      : v.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
  return '$s شيكل';
}

/// The sentence read aloud on the confirmation screen, e.g.
/// "دين على أحمد: وقية كفتة، حبة جاج. المبلغ 50 شيكل. أحفظ؟ قل نعم أو لا".
String buildConfirmationSpeech({
  required TxType type,
  required String customerName,
  required double amount,
  List<({double quantity, String unit, String itemName})> lines = const [],
}) {
  final head = type == TxType.debt
      ? 'دين على $customerName'
      : 'دفعة من $customerName';
  final items = [
    for (final l in lines)
      '${spokenQuantity(l.quantity, l.unit)} ${l.itemName}',
  ];
  final itemsPart = items.isEmpty ? '' : ': ${items.join('، ')}';
  return '$head$itemsPart. المبلغ ${spokenMoney(amount)}. '
      'أحفظ؟ قل نعم أو لا';
}

/// A quantity said the way people say it: "كيلو", "نص كيلو",
/// "2 كيلو ونص", "3 حبة".
String spokenQuantity(double quantity, String unit) {
  const fractions = {25: 'ربع', 50: 'نص', 75: 'تلت ارباع'};
  final whole = quantity.truncate();
  final frac = ((quantity - whole) * 100).round();
  final fracWord = fractions[frac];
  if (fracWord == null) {
    if (quantity == 1) return unit;
    final s = quantity == whole ? '$whole' : quantity.toStringAsFixed(2);
    return '$s $unit';
  }
  if (whole == 0) return '$fracWord $unit';
  final base = whole == 1 ? unit : '$whole $unit';
  return frac == 50 ? '$base ونص' : '$base و$fracWord';
}
