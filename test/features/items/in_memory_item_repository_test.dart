import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/errors/validation_exception.dart';
import 'package:hisabi/features/items/data/in_memory_item_repository.dart';
import 'package:hisabi/features/items/domain/item_input.dart';

void main() {
  late InMemoryItemRepository repo;

  setUp(() => repo = InMemoryItemRepository());

  test('add stores name, unit, price and cleaned aliases', () async {
    final item = await repo.add(
      const ItemInput(
        name: ' دجاج ',
        unit: 'حبة',
        price: 25,
        aliases: ['جاجة', ' ', 'جاجه', 'دجاج', 'فرخة'],
      ),
    );
    expect(item.name, 'دجاج');
    expect(item.unit, 'حبة');
    expect(item.price, 25);
    // empty, duplicate (جاجه = جاجة) and same-as-name aliases are dropped.
    expect(item.aliases, ['جاجة', 'فرخة']);
  });

  test('rejects missing name, unit or non-positive price', () {
    expect(
      () => repo.add(const ItemInput(name: '', unit: 'كيلو', price: 1)),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => repo.add(const ItemInput(name: 'رز', unit: ' ', price: 1)),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => repo.add(const ItemInput(name: 'رز', unit: 'كيلو', price: 0)),
      throwsA(isA<ValidationException>()),
    );
  });

  test('a name or alias cannot belong to two items', () async {
    await repo.add(
      const ItemInput(name: 'دجاج', unit: 'حبة', price: 25, aliases: ['فرخة']),
    );
    expect(
      () => repo.add(const ItemInput(name: 'فرخه', unit: 'حبة', price: 20)),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => repo.add(
        const ItemInput(
          name: 'لحمة',
          unit: 'كيلو',
          price: 50,
          aliases: ['دجاج'],
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('update keeps the id and may reuse its own names', () async {
    final item = await repo.add(
      const ItemInput(name: 'بندورة', unit: 'كيلو', price: 4),
    );
    final updated = await repo.update(
      item.id,
      const ItemInput(
        name: 'بندورة',
        unit: 'كيلو',
        price: 5,
        aliases: ['طماطم'],
      ),
    );
    expect(updated.id, item.id);
    expect(updated.price, 5);
    expect(updated.aliases, ['طماطم']);
  });
}
