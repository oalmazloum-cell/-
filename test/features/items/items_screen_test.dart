import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/items/data/in_memory_item_repository.dart';
import 'package:hisabi/features/items/domain/item_input.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

Finder _fieldUnder(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(TextField),
);

Future<void> _openNewItem(WidgetTester tester) async {
  await tester.tap(find.text('الأصناف'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('صنف جديد'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds an item with unit, Arabic-digit price and aliases', (
    tester,
  ) async {
    await pumpApp(tester);
    await _openNewItem(tester);

    await tester.enterText(_fieldUnder('اسم الصنف'), 'دجاج');
    await tester.tap(find.text('حبة'));
    await tester.pumpAndSettle();
    await tester.enterText(_fieldUnder('السعر لكل حبة'), '٢٥');

    final aliasInput = _fieldUnder('أسماء أخرى للصنف (اختياري)');
    await tester.enterText(aliasInput, 'جاجة، فرخة');
    await tapVisible(tester, find.byTooltip('إضافة اسم'));
    expect(find.text('جاجة'), findsOneWidget);
    expect(find.text('فرخة'), findsOneWidget);

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('دجاج'), findsOneWidget);
    expect(find.text('جاجة، فرخة'), findsOneWidget);
    expect(find.text('لكل حبة'), findsOneWidget);
  });

  testWidgets('custom unit via "أخرى"', (tester) async {
    await pumpApp(tester);
    await _openNewItem(tester);

    await tester.enterText(_fieldUnder('اسم الصنف'), 'بقدونس');
    await tester.tap(find.text('أخرى'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'اكتب الوحدة'),
      'ضمة',
    );
    await tester.pumpAndSettle();
    await tester.enterText(_fieldUnder('السعر لكل ضمة'), '2');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('لكل ضمة'), findsOneWidget);
  });

  testWidgets('price is required', (tester) async {
    await pumpApp(tester);
    await _openNewItem(tester);
    await tester.enterText(_fieldUnder('اسم الصنف'), 'رز');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب سعراً صحيحاً'), findsOneWidget);
  });

  testWidgets('duplicate alias shows an error and stays on the form', (
    tester,
  ) async {
    final repo = InMemoryItemRepository();
    await repo.add(
      const ItemInput(name: 'دجاج', unit: 'حبة', price: 25, aliases: ['فرخة']),
    );
    await pumpApp(tester, items: repo);
    await _openNewItem(tester);

    await tester.enterText(_fieldUnder('اسم الصنف'), 'فرخه');
    await tester.enterText(_fieldUnder('السعر لكل كيلو'), '20');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('الاسم "فرخه" مستخدم للصنف "دجاج"'), findsOneWidget);
    expect(find.text('صنف جديد'), findsOneWidget);
  });

  testWidgets('search finds an item by its alias', (tester) async {
    final repo = InMemoryItemRepository();
    await repo.add(
      const ItemInput(name: 'دجاج', unit: 'حبة', price: 25, aliases: ['جاجة']),
    );
    await repo.add(const ItemInput(name: 'خيار', unit: 'كيلو', price: 3));
    await pumpApp(tester, items: repo);
    await tester.tap(find.text('الأصناف'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'جاجه');
    await tester.pumpAndSettle();
    expect(find.text('دجاج'), findsOneWidget);
    expect(find.text('خيار'), findsNothing);
  });

  testWidgets('edits an item price', (tester) async {
    final repo = InMemoryItemRepository();
    await repo.add(const ItemInput(name: 'خيار', unit: 'كيلو', price: 3));
    await pumpApp(tester, items: repo);
    await tester.tap(find.text('الأصناف'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('خيار'));
    await tester.pumpAndSettle();
    expect(find.text('تعديل الصنف'), findsOneWidget);
    await tester.enterText(_fieldUnder('السعر لكل كيلو'), '4.5');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('4.5 ₪'), findsOneWidget);
  });
}
