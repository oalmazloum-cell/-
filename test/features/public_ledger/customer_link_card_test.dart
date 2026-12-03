import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/public_ledger/application/public_link_providers.dart';

import '../../helpers/ledger_fixture.dart';
import '../../helpers/pump_app.dart';

class _Launcher {
  final opened = <Uri>[];
  bool result = true;

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

Future<String> _open(
  WidgetTester tester,
  LedgerFixture f,
  _Launcher launcher, {
  String phone = '0599123456',
}) async {
  final id = await f.addCustomer('أحمد سالم', phone: phone);
  await pumpApp(
    tester,
    customers: f.customers,
    transactions: f.transactions,
    extraOverrides: [linkLauncherProvider.overrideWithValue(launcher.call)],
  );
  await tester.tap(find.text('أحمد سالم'));
  await tester.pumpAndSettle();
  return id;
}

void main() {
  testWidgets('إرسال الرابط يفتح واتساب برقم الزبون والرابط', (tester) async {
    final f = LedgerFixture();
    final launcher = _Launcher();
    final id = await _open(tester, f, launcher);
    final token = (await f.customers.getById(id))!.publicToken;

    await tapVisible(tester, find.text('إرسال الرابط'));

    final uri = launcher.opened.single;
    expect(uri.host, 'wa.me');
    expect(uri.path, '/970599123456');
    expect(
      uri.queryParameters['text'],
      contains('https://hisabi-alsalam.web.app/c/$token'),
    );
  });

  testWidgets('بدون رقم: يفتح واتساب لاختيار جهة الاتصال', (tester) async {
    final launcher = _Launcher();
    await _open(tester, LedgerFixture(), launcher, phone: '');
    await tapVisible(tester, find.text('إرسال الرابط'));
    expect(launcher.opened.single.path, '/');
  });

  testWidgets('واتساب غير موجود: رسالة', (tester) async {
    final launcher = _Launcher()..result = false;
    await _open(tester, LedgerFixture(), launcher);
    await tapVisible(tester, find.text('إرسال الرابط'));
    expect(find.text('تعذّر فتح واتساب على هذا الجوال'), findsOneWidget);
  });

  testWidgets('تغيير الرابط بعد التأكيد يولّد رابطاً جديداً', (tester) async {
    final f = LedgerFixture();
    final launcher = _Launcher();
    final id = await _open(tester, f, launcher);
    final oldToken = (await f.customers.getById(id))!.publicToken;

    await tapVisible(tester, find.text('تغيير الرابط'));
    expect(find.text('تغيير الرابط؟'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect((await f.customers.getById(id))!.publicToken, oldToken);

    await tapVisible(tester, find.text('تغيير الرابط'));
    await tester.tap(find.text('تغيير الرابط').last);
    await tester.pumpAndSettle();

    final newToken = (await f.customers.getById(id))!.publicToken;
    expect(newToken, isNot(oldToken));
    expect(newToken.length, 40);
    expect(find.text('تم تغيير الرابط، أرسل الرابط الجديد'), findsOneWidget);

    await tapVisible(tester, find.text('إرسال الرابط'));
    expect(launcher.opened.single.queryParameters['text'], contains(newToken));
  });
}
