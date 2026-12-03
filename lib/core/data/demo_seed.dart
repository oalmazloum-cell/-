import '../../features/customers/data/customer_repository.dart';
import '../../features/customers/domain/customer_input.dart';
import '../../features/items/data/item_repository.dart';
import '../../features/items/domain/item_input.dart';

/// Sample data loaded into the temporary in-memory storage so the screens
/// are not empty while testing. Removed when Firestore is added (phase 4).
Future<void> seedDemoCustomers(CustomerRepository repo) async {
  const customers = [
    CustomerInput(name: 'أحمد سالم', nickname: 'أبو محمد', phone: '0599123456'),
    CustomerInput(name: 'أحمد سالم', nickname: 'الحلاق', phone: '0598765432'),
    CustomerInput(name: 'سمير النجار', nickname: 'أبو خليل'),
    CustomerInput(name: 'خالد حمدان', phone: '0597111222'),
  ];
  for (final c in customers) {
    await repo.add(c);
  }
}

Future<void> seedDemoItems(ItemRepository repo) async {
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
