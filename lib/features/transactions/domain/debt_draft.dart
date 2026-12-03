import '../../items/domain/shop_item.dart';
import 'ledger_transaction.dart';
import 'quantity.dart';

/// A line being edited on the new-debt screen.
class DraftLine {
  const DraftLine({
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.price,
    required this.quantity,
  });

  factory DraftLine.fromItem(ShopItem item) => DraftLine(
    itemId: item.id,
    itemName: item.name,
    unit: item.unit,
    price: item.price,
    quantity: 1,
  );

  final String itemId;
  final String itemName;
  final String unit;
  final double price;
  final double quantity;

  double get total => roundMoney(quantity * price);

  DraftLine withQuantity(double q) => DraftLine(
    itemId: itemId,
    itemName: itemName,
    unit: unit,
    price: price,
    quantity: q,
  );

  TxLine toTxLine() =>
      TxLine(itemName: itemName, quantity: quantity, unit: unit, price: price);
}

/// Immutable state of the new-debt form's item lines.
class DebtDraft {
  const DebtDraft([this.lines = const []]);

  final List<DraftLine> lines;

  double get itemsTotal =>
      roundMoney(lines.fold<double>(0, (sum, l) => sum + l.total));

  /// Adds [item] with quantity 1, or steps up its quantity if already added.
  DebtDraft addItem(ShopItem item) {
    final i = lines.indexWhere((l) => l.itemId == item.id);
    if (i >= 0) return increment(i);
    return DebtDraft([...lines, DraftLine.fromItem(item)]);
  }

  DebtDraft increment(int index) {
    final line = lines[index];
    return _replace(index, line.withQuantity(stepUp(line.quantity, line.unit)));
  }

  /// Steps the quantity down; removes the line when below its minimum.
  DebtDraft decrement(int index) {
    final line = lines[index];
    final q = stepDown(line.quantity, line.unit);
    if (q == null) return DebtDraft([...lines]..removeAt(index));
    return _replace(index, line.withQuantity(q));
  }

  DebtDraft _replace(int index, DraftLine line) =>
      DebtDraft([...lines]..[index] = line);

  /// The amount to save: [manualAmount] if given, else the items total.
  double amount(double? manualAmount) => manualAmount ?? itemsTotal;
}
