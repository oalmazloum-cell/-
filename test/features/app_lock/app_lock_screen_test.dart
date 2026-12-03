import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/app_lock/data/app_lock_store.dart';
import 'package:hisabi/features/app_lock/domain/pin_hash.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_app_lock.dart';
import '../../helpers/pump_app.dart';

Future<void> _type(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(find.widgetWithText(OutlinedButton, d));
    await tester.pumpAndSettle();
  }
}

FakeAppLockStore _locked({bool bio = false}) => FakeAppLockStore(
  AppLockSettings(
    pinHash: hashPin('2468', 'salt'),
    salt: 'salt',
    biometricEnabled: bio,
  ),
);

void main() {
  testWidgets('القفل يغطي التطبيق حتى إدخال الرمز الصحيح', (tester) async {
    await pumpApp(tester, lockStore: _locked());

    expect(find.text('حسابي مقفل'), findsOneWidget);
    expect(find.text('مجموع الديون'), findsNothing);

    await _type(tester, '1111');
    expect(find.text('الرمز غير صحيح'), findsOneWidget);

    await _type(tester, '2468');
    expect(find.text('حسابي مقفل'), findsNothing);
    expect(find.text('مجموع الديون'), findsOneWidget);
  });

  testWidgets('البصمة تفتح تلقائياً عند الظهور', (tester) async {
    final bio = FakeBiometricService(available: true);
    await pumpApp(tester, lockStore: _locked(bio: true), biometric: bio);

    expect(bio.prompts, 1);
    expect(find.text('حسابي مقفل'), findsNothing);
  });

  testWidgets('نسيت الرمز يشرح طريقة الاسترجاع', (tester) async {
    await pumpApp(tester, lockStore: _locked());
    await tester.tap(find.text('نسيت الرمز؟'));
    await tester.pumpAndSettle();
    expect(find.textContaining('مسح البيانات'), findsOneWidget);
  });

  testWidgets('تشغيل القفل من الإعدادات بإدخال الرمز مرتين', (tester) async {
    final store = FakeAppLockStore();
    await pumpApp(tester, lockStore: store);
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('قفل التطبيق برمز'));
    await tester.pumpAndSettle();
    expect(find.text('اختر رمزاً من 4 أرقام'), findsOneWidget);
    await _type(tester, '1357');
    expect(find.text('أعد كتابة الرمز'), findsOneWidget);
    await _type(tester, '1300');
    expect(find.text('الرمزان غير متطابقين، أعد المحاولة'), findsOneWidget);
    await _type(tester, '1357');
    await _type(tester, '1357');

    expect(find.text('تم تشغيل قفل التطبيق'), findsOneWidget);
    expect(store.settings.enabled, isTrue);
    expect(store.settings.pinHash, hashPin('1357', store.settings.salt!));
    expect(find.text('تغيير الرمز'), findsOneWidget);

    await tester.tap(find.text('قفل التطبيق برمز'));
    await tester.pumpAndSettle();
    expect(store.settings.enabled, isFalse);
  });
}
