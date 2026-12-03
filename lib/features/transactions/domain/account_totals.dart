import 'ledger_transaction.dart';

/// A customer's totals derived from their transactions.
class AccountTotals {
  const AccountTotals({required this.totalPurchases, required this.totalPaid});

  static const zero = AccountTotals(totalPurchases: 0, totalPaid: 0);

  final double totalPurchases;
  final double totalPaid;

  /// Remaining amount: positive means the customer owes the shop.
  double get balance => roundMoney(totalPurchases - totalPaid);

  @override
  bool operator ==(Object other) =>
      other is AccountTotals &&
      other.totalPurchases == totalPurchases &&
      other.totalPaid == totalPaid;

  @override
  int get hashCode => Object.hash(totalPurchases, totalPaid);

  @override
  String toString() =>
      'AccountTotals(purchases: $totalPurchases, paid: $totalPaid, '
      'balance: $balance)';
}

/// Computes totals from [transactions], ignoring soft-deleted ones.
AccountTotals computeTotals(Iterable<LedgerTransaction> transactions) {
  var purchases = 0.0;
  var paid = 0.0;
  for (final tx in transactions) {
    if (tx.deleted) continue;
    if (tx.isDebt) {
      purchases += tx.amount;
    } else {
      paid += tx.amount;
    }
  }
  return AccountTotals(
    totalPurchases: roundMoney(purchases),
    totalPaid: roundMoney(paid),
  );
}
