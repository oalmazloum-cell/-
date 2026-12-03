import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/ledger_fixture.dart';
import '../../helpers/pump_app.dart';

Future<String> _open(WidgetTester tester, LedgerFixture f) async {
  final id = await f.addCustomer('أحمد سالم', phone: '0599123456');
  await f.ledger.addDebt(
    customerId: id,
    lines: const [
      TxLine(itemName: 'دجاج', quantity: 2, unit: 'حبة', price: 25),
    ],
    createdAt: DateTime(2026, 1, 1),
  );
  await f.ledger.addPayment(
    customerId: id,
    amount: 20,
    createdAt: DateTime(2026, 1, 2),
  );
  await pumpApp(tester, customers: f.customers, transactions: f.transactions);
  await tester.tap(find.text('أحمد سالم'));
  await tester.pumpAndSettle();
  return id;
}

void main() {
  testWidgets('shows balance, totals and history', (tester) async {
    await _open(tester, LedgerFixture());
    expect(find.text('المتبقي'), findsOneWidget);
    expect(find.text('30 ₪'), findsOneWidget); // balance
    expect(find.text('50 ₪'), findsOneWidget); // purchases
    expect(find.text('20 ₪'), findsOneWidget); // paid
    expect(find.text('2 حبة دجاج'), findsOneWidget);
    expect(find.text('+50 ₪'), findsOneWidget);
    expect(find.text('−20 ₪'), findsOneWidget);
    for (final label in [
      'إضافة دين',
      'تسجيل دفعة',
      'اتصال',
      'تعديل',
      'تسوية الحساب',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('add debt from the customer screen keeps the customer', (
    tester,
  ) async {
    final f = LedgerFixture();
    final id = await _open(tester, f);
    await tester.tap(find.text('إضافة دين'));
    await tester.pumpAndSettle();
    expect(find.text('أحمد سالم'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '15');
    await tester.tap(find.text('حفظ الدين'));
    await tester.pumpAndSettle();
    expect(await f.balanceOf(id), 45);
    expect(find.text('45 ₪'), findsOneWidget);
  });

  testWidgets('settle asks for confirmation then zeroes the balance', (
    tester,
  ) async {
    final f = LedgerFixture();
    final id = await _open(tester, f);

    await tapVisible(tester, find.text('تسوية الحساب'));
    expect(find.text('هل أنت متأكد؟'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(await f.balanceOf(id), 30);

    await tapVisible(tester, find.text('تسوية الحساب'));
    await tester.tap(find.text('تسوية'));
    await tester.pumpAndSettle();
    expect(await f.balanceOf(id), 0);
    expect(find.text('تسوية الحساب'), findsWidgets);
  });

  testWidgets('deleting asks "هل أنت متأكد؟" and only soft-deletes', (
    tester,
  ) async {
    final f = LedgerFixture();
    final id = await _open(tester, f);

    await tapVisible(tester, find.text('−20 ₪'));
    await tester.tap(find.text('حذف العملية'));
    await tester.pumpAndSettle();
    expect(find.text('هل أنت متأكد؟'), findsOneWidget);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    expect(find.text('−20 ₪'), findsNothing);
    expect(await f.balanceOf(id), 50);
    final all = await f.transactions.listForCustomer(id);
    expect(all.length, 2, reason: 'nothing is removed for good');
    expect(all.where((t) => t.deleted).length, 1);
  });

  testWidgets('cancelling the delete keeps the transaction', (tester) async {
    final f = LedgerFixture();
    final id = await _open(tester, f);
    await tapVisible(tester, find.text('−20 ₪'));
    await tester.tap(find.text('حذف العملية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('−20 ₪'), findsOneWidget);
    expect(await f.balanceOf(id), 30);
  });
}
