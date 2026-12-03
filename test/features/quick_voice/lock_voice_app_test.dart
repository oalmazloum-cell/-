import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/auth/application/auth_providers.dart';
import 'package:hisabi/features/customers/application/customer_providers.dart';
import 'package:hisabi/features/items/application/item_providers.dart';
import 'package:hisabi/features/items/domain/item_input.dart';
import 'package:hisabi/features/quick_voice/application/quick_voice_providers.dart';
import 'package:hisabi/features/quick_voice/presentation/lock_voice_app.dart';
import 'package:hisabi/features/transactions/application/transaction_providers.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';
import 'package:hisabi/features/voice/application/voice_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_quick_voice.dart';
import '../../helpers/fake_speech.dart';
import '../../helpers/ledger_fixture.dart';

class _Lock {
  _Lock(List<String> phrases) : speech = FakeSpeechService(phrases);

  final f = LedgerFixture();
  final FakeSpeechService speech;
  final service = FakeQuickVoiceService();
  late String ahmad;

  Future<void> pump(WidgetTester tester, {bool signedIn = true}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ahmad = await f.addCustomer('أحمد سالم');
    await f.addCustomer('سمير النجار');
    await f.items.add(const ItemInput(name: 'بندورة', unit: 'كيلو', price: 3));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWith(
            (ref) => FakeAuthRepository(signedInUid: signedIn ? 'owner' : null),
          ),
          customerRepositoryProvider.overrideWithValue(f.customers),
          itemRepositoryProvider.overrideWithValue(f.items),
          transactionRepositoryProvider.overrideWithValue(f.transactions),
          speechServiceProvider.overrideWithValue(speech),
          ttsServiceProvider.overrideWithValue(FakeTtsService()),
          quickVoiceServiceProvider.overrideWithValue(service),
        ],
        child: const LockVoiceApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<List<LedgerTransaction>> txs() =>
      f.transactions.listForCustomer(ahmad);
}

void main() {
  testWidgets('شاشة القفل: شارة "تسجيل فقط" وبدون تعديل', (tester) async {
    final s = _Lock(['سجل على أحمد كيلو بندورة', '']);
    await s.pump(tester);

    expect(find.text('الجوال مقفل · تسجيل فقط'), findsOneWidget);
    expect(find.text('هذا ما فهمته'), findsOneWidget);
    expect(find.text('تعديل'), findsNothing);
    expect(find.text('حفظ'), findsOneWidget);
    // Nothing else of the app is reachable.
    expect(find.text('سمير النجار'), findsNothing);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('بعد الحفظ يظهر "تم الحفظ" في الإشعار', (tester) async {
    final s = _Lock(['أحمد دفع خمسين', 'نعم']);
    await s.pump(tester);

    expect(find.text('تم الحفظ: أحمد سالم · 50 ₪'), findsOneWidget);
    expect(s.service.saved, ['تم الحفظ: أحمد سالم · 50 ₪']);
    expect((await s.txs()).single.source, TxSource.voice);

    await tester.tap(find.text('إغلاق').last);
    await tester.pumpAndSettle();
    expect(s.service.closeCount, 1);
  });

  testWidgets('الإلغاء يغلق الشاشة بدون حفظ', (tester) async {
    final s = _Lock(['أحمد دفع خمسين', 'لا']);
    await s.pump(tester);

    expect(s.service.closeCount, 1);
    expect(await s.txs(), isEmpty);
    expect(s.service.saved, isEmpty);
  });

  testWidgets('زبون غير معروف: لا تظهر قائمة الزبائن', (tester) async {
    final s = _Lock(['يوسف دفع عشرين', '']);
    await s.pump(tester);

    expect(find.textContaining('لم أعرف الزبون'), findsOneWidget);
    expect(find.text('اختر الزبون'), findsNothing);
    expect(find.text('سمير النجار'), findsNothing);
  });

  testWidgets('الجوال غير مقفل: شارة تسجيل سريع', (tester) async {
    final s = _Lock(['أحمد دفع خمسين', '']);
    s.service.locked = false;
    await s.pump(tester);
    expect(find.text('تسجيل سريع · تسجيل فقط'), findsOneWidget);
  });

  testWidgets('غير مسجّل الدخول: يطلب فتح التطبيق', (tester) async {
    final s = _Lock([]);
    await s.pump(tester, signedIn: false);

    expect(find.text('سجّل الدخول أولاً'), findsOneWidget);
    expect(s.speech.listenCount, 0);
  });
}
