import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/errors/validation_exception.dart';
import 'package:hisabi/core/firebase/firestore_paths.dart';
import 'package:hisabi/features/customers/data/firestore_customer_repository.dart';
import 'package:hisabi/features/customers/domain/customer_input.dart';
import 'package:hisabi/features/items/data/firestore_item_repository.dart';
import 'package:hisabi/features/items/domain/item_input.dart';
import 'package:hisabi/features/transactions/application/ledger_service.dart';
import 'package:hisabi/features/transactions/data/firestore_transaction_repository.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FirestorePaths paths;
  late FirestoreCustomerRepository customers;
  late FirestoreItemRepository items;
  late FirestoreTransactionRepository transactions;
  late LedgerService ledger;

  setUp(() {
    db = FakeFirebaseFirestore();
    paths = FirestorePaths(db, 'owner-uid');
    customers = FirestoreCustomerRepository(paths);
    items = FirestoreItemRepository(paths);
    transactions = FirestoreTransactionRepository(paths);
    ledger = LedgerService(customers: customers, transactions: transactions);
  });

  Future<Map<String, dynamic>> publicLedgerOf(String customerId) async {
    final c = (await customers.getById(customerId))!;
    final snap = await db.collection('publicLedgers').doc(c.publicToken).get();
    return snap.data()!;
  }

  group('customers', () {
    test('adding creates the customer and its public ledger', () async {
      final c = await customers.add(
        const CustomerInput(name: 'أحمد', nickname: 'أبو محمد'),
      );
      await pumpEventQueue();

      final doc = await db.doc('shops/owner-uid/customers/${c.id}').get();
      expect(doc.data()!['name'], 'أحمد');
      expect(doc.data()!['nickname'], 'أبو محمد');
      expect(doc.data()!['balance'], 0);
      expect((doc.data()!['publicToken'] as String).length, 40);

      final pub = await publicLedgerOf(c.id);
      expect(pub['customerName'], 'أحمد');
      expect(pub['shopName'], 'محلات السلام');
      expect(pub['ownerUid'], 'owner-uid');
      expect(pub['balance'], 0);
      expect(pub['transactions'], isEmpty);
      // Private fields never reach the public copy.
      expect(pub.containsKey('phone'), isFalse);
      expect(pub.containsKey('nickname'), isFalse);
    });

    test('changing the link moves the public ledger to a new token', () async {
      final c = await customers.add(const CustomerInput(name: 'أحمد'));
      await ledger.addDebt(
        customerId: c.id,
        lines: const [
          TxLine(itemName: 'خبز', quantity: 2, unit: 'ربطة', price: 5),
        ],
      );
      final payment = await ledger.addPayment(customerId: c.id, amount: 4);
      final deleted = await ledger.addPayment(customerId: c.id, amount: 1);
      await ledger.deleteTransaction(deleted.id);
      await pumpEventQueue();

      final before = await publicLedgerOf(c.id);
      final changed = await customers.changePublicToken(
        c.id,
        recent: await transactions.listForCustomer(c.id),
      );
      await pumpEventQueue();

      expect(changed.publicToken, isNot(c.publicToken));
      expect(changed.publicToken.length, 40);
      final old = await db.collection('publicLedgers').doc(c.publicToken).get();
      expect(old.exists, isFalse, reason: 'old link must stop working');

      final stored = (await customers.getById(c.id))!;
      expect(stored.publicToken, changed.publicToken);
      final now = await publicLedgerOf(c.id);
      expect(now['balance'], before['balance']);
      expect(now['balance'], 6);
      expect(now['totalPurchases'], 10);
      expect(now['totalPaid'], 4);
      expect(now['customerName'], 'أحمد');
      expect(now['ownerUid'], 'owner-uid');
      final txs = now['transactions'] as Map;
      expect(txs, hasLength(2));
      expect(txs.containsKey(payment.id), isTrue);
      expect(txs.containsKey(deleted.id), isFalse);

      // New transactions go to the new link.
      await ledger.addPayment(customerId: c.id, amount: 2);
      await pumpEventQueue();
      expect((await publicLedgerOf(c.id))['balance'], 4);
    });

    test('renaming updates the public ledger name', () async {
      final c = await customers.add(const CustomerInput(name: 'خالد'));
      await pumpEventQueue();
      await customers.update(c.id, const CustomerInput(name: 'خالد حمدان'));
      await pumpEventQueue();
      expect((await customers.getById(c.id))!.name, 'خالد حمدان');
      expect((await publicLedgerOf(c.id))['customerName'], 'خالد حمدان');
    });

    test('watchAll streams customers', () async {
      await customers.add(const CustomerInput(name: 'أ'));
      await customers.add(const CustomerInput(name: 'ب'));
      await pumpEventQueue();
      final list = await customers.watchAll().first;
      expect(list.map((c) => c.name), containsAll(['أ', 'ب']));
    });
  });

  group('items', () {
    test('add and update with aliases', () async {
      final i = await items.add(
        const ItemInput(
          name: 'دجاج',
          unit: 'حبة',
          price: 25,
          aliases: ['جاجة'],
        ),
      );
      await pumpEventQueue();
      await items.update(
        i.id,
        const ItemInput(
          name: 'دجاج',
          unit: 'حبة',
          price: 27,
          aliases: ['جاجة', 'فرخة'],
        ),
      );
      await pumpEventQueue();
      final list = await items.watchAll().first;
      expect(list.single.price, 27);
      expect(list.single.aliases, ['جاجة', 'فرخة']);
    });

    test('duplicate names across items are refused', () async {
      await items.add(
        const ItemInput(
          name: 'دجاج',
          unit: 'حبة',
          price: 25,
          aliases: ['فرخة'],
        ),
      );
      await pumpEventQueue();
      expect(
        () => items.add(const ItemInput(name: 'فرخه', unit: 'حبة', price: 1)),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('transactions', () {
    late String id;

    setUp(() async {
      id = (await customers.add(const CustomerInput(name: 'أحمد'))).id;
      await pumpEventQueue();
    });

    test(
      'debt and payment update the customer and the public ledger',
      () async {
        final debt = await ledger.addDebt(
          customerId: id,
          lines: const [
            TxLine(itemName: 'دجاج', quantity: 2, unit: 'حبة', price: 25),
          ],
        );
        await pumpEventQueue();
        await ledger.addPayment(customerId: id, amount: 20);
        await pumpEventQueue();

        final c = (await customers.getById(id))!;
        expect(c.totalPurchases, 50);
        expect(c.totalPaid, 20);
        expect(c.balance, 30);

        final pub = await publicLedgerOf(id);
        expect(pub['balance'], 30);
        expect(pub['totalPurchases'], 50);
        expect(pub['totalPaid'], 20);
        final entries = pub['transactions'] as Map;
        expect(entries.length, 2);
        final entry = entries[debt.id] as Map;
        expect(entry['type'], 'debt');
        expect(entry['amount'], 50);
        expect((entry['lines'] as List).single['itemName'], 'دجاج');
      },
    );

    test('history stream is newest first and hides deleted', () async {
      await ledger.addDebt(
        customerId: id,
        amount: 10,
        createdAt: DateTime(2026, 1, 1),
      );
      final b = await ledger.addDebt(
        customerId: id,
        amount: 20,
        createdAt: DateTime(2026, 2, 1),
      );
      await ledger.addPayment(
        customerId: id,
        amount: 5,
        createdAt: DateTime(2026, 3, 1),
      );
      await pumpEventQueue();
      await ledger.deleteTransaction(b.id);
      await pumpEventQueue();

      final list = await transactions.watchForCustomer(id).first;
      expect(list.map((t) => t.amount), [5, 10]);
    });

    test(
      'soft delete reverses totals and hides it from the customer',
      () async {
        await ledger.addDebt(customerId: id, amount: 100);
        final pay = await ledger.addPayment(customerId: id, amount: 40);
        await pumpEventQueue();
        await ledger.deleteTransaction(pay.id);
        await pumpEventQueue();

        expect((await customers.getById(id))!.balance, 100);
        final stored = await db
            .doc('shops/owner-uid/transactions/${pay.id}')
            .get();
        expect(stored.exists, isTrue, reason: 'never removed for good');
        expect(stored.data()!['deleted'], isTrue);
        expect(stored.data()!['deletedAt'], isNotNull);

        final pub = await publicLedgerOf(id);
        expect(pub['balance'], 100);
        expect((pub['transactions'] as Map).containsKey(pay.id), isFalse);
      },
    );

    test('settle brings balance to zero everywhere', () async {
      await ledger.addDebt(customerId: id, amount: 33.3);
      await ledger.addDebt(customerId: id, amount: 0.1);
      await pumpEventQueue();
      await ledger.settleAccount(id);
      await pumpEventQueue();
      expect((await customers.getById(id))!.balance, 0);
      expect(
        ((await publicLedgerOf(id))['balance'] as num).abs() < 0.001,
        isTrue,
      );
    });

    test('the public page keeps only the newest 200 transactions', () async {
      for (var i = 0; i < 203; i++) {
        await ledger.addDebt(
          customerId: id,
          amount: 1,
          createdAt: DateTime(2026, 1, 1).add(Duration(minutes: i)),
        );
        await pumpEventQueue();
      }
      final pub = await publicLedgerOf(id);
      final entries = pub['transactions'] as Map;
      expect(entries.length, 200);
      expect(pub['balance'], 203, reason: 'totals still count everything');
    });
  });
}
