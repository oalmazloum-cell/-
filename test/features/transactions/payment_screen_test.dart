import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/ledger_fixture.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('records a payment and warns about over-payment', (tester) async {
    final f = LedgerFixture();
    final id = await f.addCustomer('أحمد');
    await f.ledger.addDebt(customerId: id, amount: 50);
    await pumpApp(tester, customers: f.customers, transactions: f.transactions);

    await tester.tap(find.text('دفعة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختر الزبون'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أحمد').last);
    await tester.pumpAndSettle();
    expect(find.text('المتبقي: 50 ₪'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '60');
    await tester.pumpAndSettle();
    expect(find.textContaining('المبلغ أكبر من المتبقي'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '20');
    await tester.pumpAndSettle();
    expect(find.textContaining('المبلغ أكبر من المتبقي'), findsNothing);
    await tester.tap(find.text('حفظ الدفعة'));
    await tester.pumpAndSettle();

    expect(await f.balanceOf(id), 30);
    expect(find.text('تم تسجيل دفعة 20 ₪ من أحمد'), findsOneWidget);
  });
}
