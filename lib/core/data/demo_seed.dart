import '../../features/customers/data/customer_repository.dart';
import '../../features/customers/domain/customer_input.dart';
import '../../features/items/data/item_repository.dart';
import '../../features/items/domain/item_input.dart';
import '../../features/transactions/application/ledger_service.dart';
import '../../features/transactions/domain/ledger_transaction.dart';

/// Sample data loaded into the temporary in-memory storage so the screens
/// are not empty while testing. Removed when Firestore is added (phase 4).
Future<void> seedDemoData({
  required CustomerRepository customers,
  required ItemRepository items,
  required LedgerService ledger,
}) async {
  await _seedItems(items);

  final now = DateTime.now();
  DateTime daysAgo(int d, int hour) =>
      DateTime(now.year, now.month, now.day - d, hour, 15);

  final ahmad = await customers.add(
    const CustomerInput(
      name: 'أحمد سالم',
      nickname: 'أبو محمد',
      phone: '0599123456',
    ),
  );
  await ledger.addDebt(
    customerId: ahmad.id,
    lines: const [
      TxLine(itemName: 'دجاج', quantity: 2, unit: 'حبة', price: 25),
      TxLine(itemName: 'بندورة', quantity: 1, unit: 'كيلو', price: 4),
    ],
    createdAt: daysAgo(3, 10),
  );
  await ledger.addPayment(
    customerId: ahmad.id,
    amount: 30,
    createdAt: daysAgo(1, 18),
  );
  await ledger.addDebt(
    customerId: ahmad.id,
    lines: const [
      TxLine(itemName: 'كفتة', quantity: 1, unit: 'وقية', price: 12),
      TxLine(itemName: 'خيار', quantity: 0.5, unit: 'كيلو', price: 3),
    ],
    createdAt: daysAgo(0, 9),
  );

  final ahmad2 = await customers.add(
    const CustomerInput(
      name: 'أحمد سالم',
      nickname: 'الحلاق',
      phone: '0598765432',
    ),
  );
  await ledger.addDebt(
    customerId: ahmad2.id,
    amount: 50,
    note: 'خبز وحليب',
    createdAt: daysAgo(2, 8),
  );

  final samir = await customers.add(
    const CustomerInput(name: 'سمير النجار', nickname: 'أبو خليل'),
  );
  await ledger.addDebt(
    customerId: samir.id,
    lines: const [TxLine(itemName: 'رز', quantity: 5, unit: 'كيلو', price: 7)],
    createdAt: daysAgo(5, 17),
  );

  await customers.add(
    const CustomerInput(name: 'خالد حمدان', phone: '0597111222'),
  );
}

Future<void> _seedItems(ItemRepository repo) async {
  const items = [
    ItemInput(
      name: 'دجاج',
      unit: 'حبة',
      price: 25,
      aliases: ['جاجة', 'دجاجة', 'فرخة'],
    ),
    ItemInput(name: 'كفتة', unit: 'وقية', price: 12),
    ItemInput(name: 'بندورة', unit: 'كيلو', price: 4, aliases: ['طماطم']),
    ItemInput(name: 'خيار', unit: 'كيلو', price: 3),
    ItemInput(name: 'رز', unit: 'كيلو', price: 7, aliases: ['أرز']),
  ];
  for (final i in items) {
    await repo.add(i);
  }
}
