/// Kind of a ledger operation.
enum TxType { debt, payment }

/// How the operation was entered.
enum TxSource { manual, voice }

/// One purchased item inside a debt.
class TxLine {
  const TxLine({
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.price,
  });

  final String itemName;
  final double quantity;
  final String unit;

  /// Price per one [unit].
  final double price;

  double get total => roundMoney(quantity * price);
}

/// A debt or a payment for one customer.
class LedgerTransaction {
  const LedgerTransaction({
    required this.id,
    required this.customerId,
    required this.type,
    required this.lines,
    required this.amount,
    required this.note,
    required this.source,
    required this.createdAt,
    this.deleted = false,
    this.deletedAt,
  });

  final String id;
  final String customerId;
  final TxType type;

  /// Purchased items (debts only; empty for payments).
  final List<TxLine> lines;

  /// Amount in shekels (always positive).
  final double amount;
  final String note;
  final TxSource source;
  final DateTime createdAt;

  /// Soft-delete flag: transactions are never removed for good.
  final bool deleted;
  final DateTime? deletedAt;

  bool get isDebt => type == TxType.debt;

  LedgerTransaction markDeleted(DateTime at) => LedgerTransaction(
    id: id,
    customerId: customerId,
    type: type,
    lines: lines,
    amount: amount,
    note: note,
    source: source,
    createdAt: createdAt,
    deleted: true,
    deletedAt: at,
  );
}

/// Rounds to whole agorot (2 decimals) to avoid floating-point drift.
double roundMoney(num value) => (value * 100).round() / 100;
