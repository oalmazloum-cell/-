import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/reports/application/report_providers.dart';
import 'package:hisabi/features/reports/domain/report_period.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';

import '../../helpers/ledger_fixture.dart';
import '../../helpers/pump_app.dart';

LedgerTransaction _tx(TxType type, double amount, {bool deleted = false}) =>
    LedgerTransaction(
      id: '$type$amount',
      customerId: 'c',
      type: type,
      lines: const [],
      amount: amount,
      note: '',
      source: TxSource.manual,
      createdAt: DateTime(2026),
      deleted: deleted,
    );

void main() {
  group('الفترات', () {
    final now = DateTime(2026, 12, 3, 15, 30);
    test('اليوم', () {
      expect(ReportPeriod.today.start(now), DateTime(2026, 12, 3));
    });
    test('آخر 7 أيام تشمل اليوم', () {
      expect(ReportPeriod.week.start(now), DateTime(2026, 11, 27));
    });
    test('هذا الشهر', () {
      expect(ReportPeriod.month.start(now), DateTime(2026, 12));
    });
  });

  test('ملخص الفترة يتجاهل المحذوف', () {
    final s = summarize([
      _tx(TxType.debt, 50),
      _tx(TxType.debt, 25.5),
      _tx(TxType.payment, 20),
      _tx(TxType.debt, 999, deleted: true),
    ]);
    expect(s.debts, 75.5);
    expect(s.debtCount, 2);
    expect(s.payments, 20);
    expect(s.paymentCount, 1);
    expect(s.net, 55.5);
  });

  testWidgets('شاشة التقارير: الفترة وأكثر الزبائن ديناً', (tester) async {
    final now = DateTime(2026, 12, 3, 12);
    final f = LedgerFixture();
    final a = await f.addCustomer('أحمد سالم');
    final b = await f.addCustomer('سمير النجار');
    await f.addCustomer('علي حسن');
    await f.ledger.addDebt(customerId: a, amount: 40, createdAt: now);
    await f.ledger.addDebt(customerId: b, amount: 90, createdAt: now);
    await f.ledger.addPayment(customerId: b, amount: 15, createdAt: now);
    // Earlier this month, not today.
    await f.ledger.addDebt(
      customerId: a,
      amount: 100,
      createdAt: DateTime(2026, 12, 1),
    );

    await pumpApp(
      tester,
      customers: f.customers,
      transactions: f.transactions,
      extraOverrides: [reportClockProvider.overrideWithValue(() => now)],
    );
    await tester.tap(find.text('التقارير'));
    await tester.pumpAndSettle();

    expect(find.text('130 ₪'), findsOneWidget); // today's debts
    expect(find.text('15 ₪'), findsOneWidget); // today's payments
    expect(find.text('زادت الديون بمقدار'), findsOneWidget);
    expect(find.text('عدد الزبائن: 3'), findsOneWidget);

    await tester.tap(find.text('هذا الشهر'));
    await tester.pumpAndSettle();
    expect(find.text('230 ₪'), findsOneWidget);

    // Top debtors: أحمد (140) before سمير (75); علي owes nothing.
    final ahmad = tester.getTopLeft(find.text('أحمد سالم').last);
    final samir = tester.getTopLeft(find.text('سمير النجار').last);
    expect(ahmad.dy, lessThan(samir.dy));
    expect(find.text('علي حسن'), findsNothing);
  });
}
