import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/auth/data/firebase_auth_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

Finder _field(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(TextFormField),
);

void main() {
  testWidgets('signed out shows the login screen, not the data', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('مجموع الديون'), findsNothing);
  });

  testWidgets('wrong password shows an Arabic error', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    await tester.enterText(_field('البريد الإلكتروني'), 'owner@shop.ps');
    await tester.enterText(_field('كلمة السر'), 'wrong-pass');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(find.text('البريد أو كلمة السر غير صحيحة'), findsOneWidget);
    expect(find.text('مجموع الديون'), findsNothing);
  });

  testWidgets('correct password opens the app', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    await tester.enterText(_field('البريد الإلكتروني'), 'owner@shop.ps');
    await tester.enterText(_field('كلمة السر'), 'secret123');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(find.text('مجموع الديون'), findsOneWidget);
  });

  testWidgets('first time: create the owner account', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    await tester.tap(find.text('أول مرة؟ أنشئ حساب صاحب المحل'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('البريد الإلكتروني'), 'new@shop.ps');
    await tester.enterText(_field('كلمة السر'), 'abc12345');
    await tester.enterText(_field('تأكيد كلمة السر'), 'abc1234x');
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(find.text('كلمتا السر غير متطابقتين'), findsOneWidget);

    await tester.enterText(_field('تأكيد كلمة السر'), 'abc12345');
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(find.text('مجموع الديون'), findsOneWidget);
  });

  testWidgets('validates email and short password', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    await tester.enterText(_field('البريد الإلكتروني'), 'not-an-email');
    await tester.enterText(_field('كلمة السر'), '123');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب بريداً صحيحاً'), findsOneWidget);
    expect(find.text('كلمة السر 6 أحرف على الأقل'), findsOneWidget);
  });

  test('Firebase error codes map to Arabic messages', () {
    expect(
      authErrorMessage('invalid-credential'),
      'البريد أو كلمة السر غير صحيحة',
    );
    expect(authErrorMessage('network-request-failed'), contains('إنترنت'));
    expect(authErrorMessage('weak-password'), contains('6'));
    expect(authErrorMessage('something-else'), contains('something-else'));
  });
}
