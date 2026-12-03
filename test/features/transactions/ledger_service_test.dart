import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/errors/validation_exception.dart';
import 'package:hisabi/features/customers/data/in_memory_customer_repository.dart';
import 'package:hisabi/features/customers/domain/customer_input.dart';
import 'package:hisabi/features/transactions/application/ledger_service.dart';
import 'package:hisabi/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';

void main() {
  late InMemoryCustomerRepository customers;
  late InMemoryTransactionRepository transactions;
  late LedgerService ledger;
  late String id;

  setUp(() async {
    customers = InMemoryCustomerRepository();
    transactions = InMemoryTransactionRepository(customers);
    ledger = LedgerService(customers: customers, transactions: transactions);
    id = (await customers.add(const CustomerInput(name: 'أحمد'))).id;
  });

  Future<double> balance() async => (await customers.getById(id))!.balance;

  test(
    'debt from lines sums quantity × price and updates the customer',
    () async {
      final tx = await ledger.addDebt(
        customerId: id,
        lines: const [
          TxLine(itemName: 'دجاج', quantity: 2, unit: 'حبة', price: 25),
          TxLine(itemName: 'خيار', quantity: 0.5, unit: 'كيلو', price: 3),
        ],
      );
      expect(tx.amount, 51.5);
      expect(tx.type, TxType.debt);
      expect(tx.lines.length, 2);
      final c = (await customers.getById(id))!;
      expect(c.totalPurchases, 51.5);
      expect(c.totalPaid, 0);
      expect(c.balance, 51.5);
    },
  );

  test('a manual amount overrides the items total', () async {
    final tx = await ledger.addDebt(
      customerId: id,
      lines: const [
        TxLine(itemName: 'دجاج', quantity: 2, unit: 'حبة', price: 25),
      ],
      amount: 45,
    );
    expect(tx.amount, 45);
    expect(await balance(), 45);
  });

  test('payment reduces the balance', () async {
    await ledger.addDebt(customerId: id, amount: 100);
    await ledger.addPayment(customerId: id, amount: 40);
    final c = (await customers.getById(id))!;
    expect(c.totalPurchases, 100);
    expect(c.totalPaid, 40);
    expect(c.balance, 60);
  });

  test('soft delete keeps the record and restores the balance', () async {
    await ledger.addDebt(customerId: id, amount: 100);
    final pay = await ledger.addPayment(customerId: id, amount: 40);
    await ledger.deleteTransaction(pay.id);

    expect(await balance(), 100);
    final stored = await transactions.getById(pay.id);
    expect(stored, isNotNull, reason: 'never removed for good');
    expect(stored!.deleted, isTrue);
    expect(stored.deletedAt, isNotNull);

    final visible = await transactions.watchForCustomer(id).first;
    expect(visible.map((t) => t.id), isNot(contains(pay.id)));
  });

  test('deleting twice has no further effect', () async {
    final d = await ledger.addDebt(customerId: id, amount: 30);
    await ledger.deleteTransaction(d.id);
    await ledger.deleteTransaction(d.id);
    expect(await balance(), 0);
  });

  test('settle records a payment equal to the balance', () async {
    await ledger.addDebt(customerId: id, amount: 87.5);
    await ledger.addPayment(customerId: id, amount: 7.5);
    final tx = await ledger.settleAccount(id);
    expect(tx.type, TxType.payment);
    expect(tx.amount, 80);
    expect(tx.note, LedgerService.settleNote);
    expect(await balance(), 0);
  });

  test('settle is refused when nothing is owed', () {
    expect(() => ledger.settleAccount(id), throwsA(isA<ValidationException>()));
  });

  test('rejects zero or negative amounts', () {
    expect(
      () => ledger.addDebt(customerId: id),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => ledger.addPayment(customerId: id, amount: -5),
      throwsA(isA<ValidationException>()),
    );
  });

  test('rejects an unknown customer', () {
    expect(
      () => ledger.addDebt(customerId: 'nope', amount: 10),
      throwsA(isA<ValidationException>()),
    );
  });

  test('history is newest first', () async {
    await ledger.addDebt(
      customerId: id,
      amount: 1,
      createdAt: DateTime(2026, 1, 1),
    );
    await ledger.addDebt(
      customerId: id,
      amount: 2,
      createdAt: DateTime(2026, 3, 1),
    );
    await ledger.addPayment(
      customerId: id,
      amount: 1,
      createdAt: DateTime(2026, 2, 1),
    );
    final list = await transactions.watchForCustomer(id).first;
    expect(list.map((t) => t.createdAt.month), [3, 2, 1]);
  });

  test('note is trimmed and source kept', () async {
    final tx = await ledger.addDebt(
      customerId: id,
      amount: 5,
      note: '  خبز  ',
      source: TxSource.voice,
    );
    expect(tx.note, 'خبز');
    expect(tx.source, TxSource.voice);
  });
}
