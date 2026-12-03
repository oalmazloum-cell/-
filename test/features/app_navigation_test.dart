import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/app.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: HisabiApp()));
  await tester.pumpAndSettle();
}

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
    expect(find.text('مجموع الديون'), findsNothing);

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('مجموع الديون'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('تسجيل بالصوت'));
    await tester.pumpAndSettle();
    expect(find.text('التسجيل بالصوت'), findsOneWidget);
  });

  testWidgets('notifications button opens its screen', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('الإشعارات'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('الإشعارات'),
      ),
      findsOneWidget,
    );
  });
}
