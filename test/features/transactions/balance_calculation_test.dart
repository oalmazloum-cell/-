import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/transactions/domain/account_totals.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';

var _n = 0;

LedgerTransaction _tx(TxType type, double amount, {bool deleted = false}) =>
    LedgerTransaction(
      id: '${_n++}',
      customerId: 'c',
      type: type,
      lines: const [],
      amount: amount,
      note: '',
      source: TxSource.manual,
      createdAt: DateTime(2026),
      deleted: deleted,
    );

LedgerTransaction _debt(double a, {bool deleted = false}) =>
    _tx(TxType.debt, a, deleted: deleted);
LedgerTransaction _pay(double a, {bool deleted = false}) =>
    _tx(TxType.payment, a, deleted: deleted);

void main() {
  test('no transactions → zero', () {
    final t = computeTotals(const []);
    expect(t, AccountTotals.zero);
    expect(t.balance, 0);
  });

  test('debts add to purchases and balance', () {
    final t = computeTotals([_debt(50), _debt(25)]);
    expect(t.totalPurchases, 75);
    expect(t.totalPaid, 0);
    expect(t.balance, 75);
  });

  test('payments reduce the balance', () {
    final t = computeTotals([_debt(100), _pay(30), _pay(20)]);
    expect(t.totalPurchases, 100);
    expect(t.totalPaid, 50);
    expect(t.balance, 50);
  });

  test('order does not matter', () {
    final a = computeTotals([_pay(20), _debt(100), _debt(5)]);
    final b = computeTotals([_debt(5), _debt(100), _pay(20)]);
    expect(a, b);
    expect(a.balance, 85);
  });

  test('deleted transactions are ignored', () {
    final t = computeTotals([
      _debt(100),
      _debt(40, deleted: true),
      _pay(30),
      _pay(70, deleted: true),
    ]);
    expect(t.totalPurchases, 100);
    expect(t.totalPaid, 30);
    expect(t.balance, 70);
  });

  test('paying everything gives zero', () {
    expect(computeTotals([_debt(62.5), _pay(62.5)]).balance, 0);
  });

  test('over-payment gives a negative balance (credit)', () {
    expect(computeTotals([_debt(20), _pay(50)]).balance, -30);
  });

  test('decimal amounts do not drift', () {
    final txs = [for (var i = 0; i < 10; i++) _debt(0.1)];
    final t = computeTotals([...txs, _pay(0.3)]);
    expect(t.totalPurchases, 1.0);
    expect(t.balance, 0.7);
  });

  test('line totals are quantity × price', () {
    const line = TxLine(
      itemName: 'خيار',
      quantity: 0.5,
      unit: 'كيلو',
      price: 3,
    );
    expect(line.total, 1.5);
    const line2 = TxLine(
      itemName: 'كفتة',
      quantity: 3,
      unit: 'وقية',
      price: 12.35,
    );
    expect(line2.total, 37.05);
  });

  test('roundMoney rounds to 2 decimals', () {
    expect(roundMoney(0.1 + 0.2), 0.3);
    expect(roundMoney(10.005), anyOf(10.0, 10.01));
    expect(roundMoney(7), 7);
  });
}
