import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/items/domain/item_input.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/ledger_fixture.dart';
import '../../helpers/pump_app.dart';

Future<void> _pump(WidgetTester tester, LedgerFixture f) => pumpApp(
  tester,
  customers: f.customers,
  items: f.items,
  transactions: f.transactions,
);

Future<void> _pickCustomer(WidgetTester tester, String name) async {
  await tester.tap(find.text('اختر الزبون'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> _pickItem(WidgetTester tester, String name) async {
  await tapVisible(tester, find.text('إضافة صنف'));
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('debt from items with ➕ ➖ is computed and saved', (tester) async {
    final f = LedgerFixture();
    final id = await f.addCustomer('أحمد سالم');
    await f.items.add(const ItemInput(name: 'دجاج', unit: 'حبة', price: 25));
    await f.items.add(const ItemInput(name: 'خيار', unit: 'كيلو', price: 3));
    await _pump(tester, f);

    await tester.tap(find.text('دين جديد'));
    await tester.pumpAndSettle();
    await _pickCustomer(tester, 'أحمد سالم');
    await _pickItem(tester, 'دجاج');
    await _pickItem(tester, 'خيار');

    await tapVisible(tester, find.byTooltip('زيادة دجاج')); // 2 حبة = 50
    await tapVisible(tester, find.byTooltip('إنقاص خيار')); // ¾ كيلو = 2.25
    expect(find.text('½'), findsNothing);
    expect(find.text('¾'), findsOneWidget);
    expect(find.text('52.25 ₪'), findsOneWidget);

    await tester.tap(find.text('حفظ الدين'));
    await tester.pumpAndSettle();

    expect(await f.balanceOf(id), 52.25);
    expect(find.text('تم تسجيل دين 52.25 ₪ على أحمد سالم'), findsOneWidget);
  });

  testWidgets('a manual amount is used as-is', (tester) async {
    final f = LedgerFixture();
    final id = await f.addCustomer('سمير');
    await f.items.add(const ItemInput(name: 'دجاج', unit: 'حبة', price: 25));
    await _pump(tester, f);

    await tester.tap(find.text('دين جديد'));
    await tester.pumpAndSettle();
    await _pickCustomer(tester, 'سمير');
    await _pickItem(tester, 'دجاج');
    await tester.enterText(find.byType(TextFormField), '٢٠');
    await tester.pumpAndSettle();
    expect(find.text('مبلغ مكتوب يدوياً'), findsOneWidget);

    await tester.tap(find.text('حفظ الدين'));
    await tester.pumpAndSettle();
    expect(await f.balanceOf(id), 20);
  });

  testWidgets('removing the last unit removes the item line', (tester) async {
    final f = LedgerFixture();
    await f.items.add(const ItemInput(name: 'دجاج', unit: 'حبة', price: 25));
    await _pump(tester, f);

    await tester.tap(find.text('دين جديد'));
    await tester.pumpAndSettle();
    await _pickItem(tester, 'دجاج');
    expect(find.byTooltip('إنقاص دجاج'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('إنقاص دجاج'));
    expect(find.byTooltip('إنقاص دجاج'), findsNothing);
  });

  testWidgets('asks for a customer before saving', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('دين جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '10');
    await tester.tap(find.text('حفظ الدين'));
    await tester.pumpAndSettle();
    expect(find.text('اختر الزبون'), findsNWidgets(2)); // card + snackbar
  });

  testWidgets('refuses a zero amount', (tester) async {
    final f = LedgerFixture();
    await f.addCustomer('سمير');
    await _pump(tester, f);
    await tester.tap(find.text('دين جديد'));
    await tester.pumpAndSettle();
    await _pickCustomer(tester, 'سمير');
    await tester.tap(find.text('حفظ الدين'));
    await tester.pumpAndSettle();
    expect(find.text('المبلغ يجب أن يكون أكبر من صفر'), findsOneWidget);
  });
}
