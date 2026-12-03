import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('home screen shows main sections in RTL', (tester) async {
    await pumpApp(tester);

    expect(find.text('حسابي'), findsOneWidget);
    expect(find.text('محلات السلام'), findsOneWidget);
    expect(find.text('مجموع الديون'), findsOneWidget);
    expect(find.text('آخر الحسابات'), findsOneWidget);
    for (final label in ['دين جديد', 'دفعة', 'الزبائن', 'الأصناف']) {
      expect(find.text(label), findsOneWidget);
    }

    final dir = Directionality.of(tester.element(find.text('حسابي')));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('quick actions open their screens', (tester) async {
    await pumpApp(tester);

    final cases = {
      'دين جديد': 'دين جديد',
      'دفعة': 'تسجيل دفعة',
      'الزبائن': 'الزبائن',
      'الأصناف': 'الأصناف',
    };
    for (final entry in cases.entries) {
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(entry.value),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('bottom bar switches tabs and opens the mic screen', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('التقارير'));
    await tester.pumpAndSettle();
    expect(find.text('أكثر الزبائن ديناً'), findsOneWidget);
    expect(find.text('آخر الحسابات'), findsNothing);

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('آخر الحسابات'), findsOneWidget);
    expect(find.text('أكثر الزبائن ديناً'), findsNothing);

    await tester.tap(find.bySemanticsLabel('تسجيل بالصوت'));
    await tester.pumpAndSettle();
    expect(find.text('التسجيل بالصوت'), findsOneWidget);
  });

  testWidgets('settings button opens its screen', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('الإعدادات'),
      ),
      findsOneWidget,
    );
  });
}
