import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/customers/domain/customer_input.dart';
import 'package:hisabi/features/items/domain/item_input.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';
import 'package:hisabi/features/voice/application/voice_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_speech.dart';
import '../../helpers/ledger_fixture.dart';
import '../../helpers/pump_app.dart';

class _Setup {
  _Setup(List<String> phrases) : speech = FakeSpeechService(phrases);

  final f = LedgerFixture();
  final FakeSpeechService speech;
  final tts = FakeTtsService();
  late String ahmad;

  Future<void> pump(WidgetTester tester) async {
    ahmad = await f.addCustomer('أحمد سالم');
    await f.items.add(const ItemInput(name: 'بندورة', unit: 'كيلو', price: 3));
    await f.items.add(
      const ItemInput(name: 'دجاج', unit: 'حبة', price: 25, aliases: ['جاجة']),
    );
    await pumpApp(
      tester,
      customers: f.customers,
      items: f.items,
      transactions: f.transactions,
      extraOverrides: [
        speechServiceProvider.overrideWithValue(speech),
        ttsServiceProvider.overrideWithValue(tts),
      ],
    );
    await tester.tap(find.bySemanticsLabel('تسجيل بالصوت'));
    await tester.pumpAndSettle();
  }

  Future<List<LedgerTransaction>> txs() =>
      f.transactions.listForCustomer(ahmad);
}

void main() {
  testWidgets('يعرض "هذا ما فهمته" ولا يحفظ قبل الضغط على حفظ', (tester) async {
    final s = _Setup(['سجل على أحمد كيلو بندورة وجاجة', 'امم']);
    await s.pump(tester);

    expect(find.text('هذا ما فهمته'), findsOneWidget);
    expect(find.text('أحمد سالم'), findsOneWidget);
    expect(find.text('دين'), findsOneWidget);
    expect(find.text('1 كيلو بندورة'), findsOneWidget);
    expect(find.text('28 ₪'), findsOneWidget);
    expect(s.tts.spoken.first, startsWith('دين على أحمد سالم'));
    expect(await s.txs(), isEmpty, reason: 'لا حفظ بدون تأكيد');

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('تم الحفظ: أحمد سالم · 28 ₪'), findsOneWidget);
    final saved = await s.txs();
    expect(saved.single.source, TxSource.voice);
    expect(saved.single.amount, 28);
    expect(saved.single.lines, hasLength(2));
    expect(await s.f.balanceOf(s.ahmad), 28);
  });

  testWidgets('قول "نعم" يحفظ', (tester) async {
    final s = _Setup(['أحمد دفع عشرين', 'نعم']);
    await s.pump(tester);

    expect(find.text('تم الحفظ: أحمد سالم · 20 ₪'), findsOneWidget);
    final saved = await s.txs();
    expect(saved.single.type, TxType.payment);
    expect(saved.single.amount, 20);
  });

  testWidgets('قول "لا" يلغي ولا يحفظ شيئاً', (tester) async {
    final s = _Setup(['أحمد دفع عشرين', 'لا']);
    await s.pump(tester);

    expect(find.text('هذا ما فهمته'), findsNothing);
    expect(find.text('تم الإلغاء، لم يُحفظ شيء'), findsOneWidget);
    expect(await s.txs(), isEmpty);
  });

  testWidgets('زر إلغاء لا يحفظ شيئاً', (tester) async {
    final s = _Setup(['أحمد دفع عشرين', '']);
    await s.pump(tester);

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(await s.txs(), isEmpty);
    expect(find.text('هذا ما فهمته'), findsNothing);
  });

  testWidgets('إعادة التسجيل تستبدل ما فُهم', (tester) async {
    final s = _Setup(['أحمد دفع عشرين', '', 'أحمد دفع تلاتين', '']);
    await s.pump(tester);
    expect(find.text('20 ₪'), findsOneWidget);

    await tester.tap(find.text('إعادة التسجيل'));
    await tester.pumpAndSettle();
    expect(find.text('30 ₪'), findsOneWidget);
    expect(await s.txs(), isEmpty);
  });

  testWidgets('تعديل المبلغ ثم الحفظ', (tester) async {
    final s = _Setup(['سجل على أحمد كيلو بندورة', '']);
    await s.pump(tester);

    await tester.tap(find.text('تعديل'));
    await tester.pumpAndSettle();
    expect(find.text('زيادة بندورة'), findsNothing); // tooltip only
    await tester.tap(find.byTooltip('زيادة بندورة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '١٠');
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final tx = (await s.txs()).single;
    expect(tx.amount, 10);
    expect(tx.lines.single.quantity, 1.5);
  });

  testWidgets('زبونان بنفس الاسم: يختار المالك ثم يحفظ', (tester) async {
    final s = _Setup(['أحمد دفع عشرين', '']);
    final other = await s.f.customers.add(
      const CustomerInput(name: 'أحمد خليل'),
    );
    await s.pump(tester);

    expect(find.text('أي زبون تقصد؟'), findsOneWidget);
    expect(s.tts.spoken.last, contains('أكتر من زبون'));
    await tester.tap(find.text('أحمد خليل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(await s.f.balanceOf(other.id), -20);
    expect(await s.txs(), isEmpty);
  });

  testWidgets('زبون غير معروف: حفظ معطّل حتى يُختار', (tester) async {
    final s = _Setup(['يوسف دفع عشرين', '']);
    await s.pump(tester);

    expect(find.text('ناقص: الزبون'), findsOneWidget);
    final save = tester.widget<FilledButton>(
      find.ancestor(of: find.text('حفظ'), matching: find.byType(FilledButton)),
    );
    expect(save.onPressed, isNull);
  });

  testWidgets('لم يُسمع شيء: رسالة وإعادة التسجيل', (tester) async {
    final s = _Setup(['', 'أحمد دفع عشرين', '']);
    await s.pump(tester);

    expect(find.textContaining('لم أسمع شيئاً'), findsOneWidget);
    await tester.tap(find.text('إعادة التسجيل'));
    await tester.pumpAndSettle();
    expect(find.text('هذا ما فهمته'), findsOneWidget);
  });

  testWidgets('الميكروفون غير متاح: رسالة واضحة', (tester) async {
    final s = _Setup([])..speech.unavailable = true;
    await s.pump(tester);

    expect(find.textContaining('الميكروفون'), findsOneWidget);
    expect(find.text('إعادة التسجيل'), findsOneWidget);
  });
}
