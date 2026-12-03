import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/items/domain/shop_item.dart';
import 'package:hisabi/features/transactions/domain/debt_draft.dart';

const chicken = ShopItem(
  id: '1',
  name: 'دجاج',
  aliases: [],
  unit: 'حبة',
  price: 25,
);
const cucumber = ShopItem(
  id: '2',
  name: 'خيار',
  aliases: [],
  unit: 'كيلو',
  price: 3,
);

void main() {
  test('adding items computes the total', () {
    final d = const DebtDraft().addItem(chicken).addItem(cucumber);
    expect(d.lines.length, 2);
    expect(d.itemsTotal, 28);
  });

  test('adding the same item again increases its quantity', () {
    final d = const DebtDraft().addItem(chicken).addItem(chicken);
    expect(d.lines.single.quantity, 2);
    expect(d.itemsTotal, 50);
  });

  test('+ and − change the quantity and the total', () {
    var d = const DebtDraft().addItem(cucumber); // 1 كيلو
    d = d.decrement(0); // ¾
    expect(d.lines.single.quantity, 0.75);
    expect(d.itemsTotal, 2.25);
    d = d.increment(0).increment(0); // 1 → 1.5
    expect(d.lines.single.quantity, 1.5);
    expect(d.itemsTotal, 4.5);
  });

  test('− at the minimum removes the line', () {
    final d = const DebtDraft().addItem(chicken).decrement(0);
    expect(d.lines, isEmpty);
    expect(d.itemsTotal, 0);
  });

  test('manual amount wins over the items total', () {
    final d = const DebtDraft().addItem(chicken);
    expect(d.amount(null), 25);
    expect(d.amount(20), 20);
  });

  test('converts to transaction lines', () {
    final line = const DebtDraft().addItem(cucumber).lines.single.toTxLine();
    expect(line.itemName, 'خيار');
    expect(line.unit, 'كيلو');
    expect(line.quantity, 1);
    expect(line.price, 3);
  });
}
