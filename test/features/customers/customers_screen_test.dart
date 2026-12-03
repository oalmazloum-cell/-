import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/customers/data/in_memory_customer_repository.dart';
import 'package:hisabi/features/customers/domain/customer_input.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

Finder _field(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(TextFormField),
);

void main() {
  testWidgets('shows empty state, then adds a customer', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('الزبائن'));
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد زبائن بعد'), findsOneWidget);

    await tester.tap(find.text('زبون جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('الاسم'), 'أحمد سالم');
    await tester.enterText(_field('اللقب (اختياري)'), 'أبو محمد');
    await tester.enterText(_field('رقم الجوال (اختياري)'), '٠٥٩٩١٢٣٤٥٦');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('أحمد سالم'), findsOneWidget);
    expect(find.textContaining('أبو محمد'), findsOneWidget);
  });

  testWidgets('name is required', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('الزبائن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('زبون جديد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب اسم الزبون'), findsOneWidget);
  });

  testWidgets('rejects an invalid phone number', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('الزبائن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('زبون جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('الاسم'), 'خالد');
    await tester.enterText(_field('رقم الجوال (اختياري)'), '12ab');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('رقم الجوال غير صحيح'), findsOneWidget);
  });

  testWidgets('search filters with Arabic normalization', (tester) async {
    final repo = InMemoryCustomerRepository();
    await repo.add(
      const CustomerInput(name: 'أحمد سالم', nickname: 'أبو محمد'),
    );
    await repo.add(const CustomerInput(name: 'مصطفى عيسى'));
    await pumpApp(tester, customers: repo);
    await tester.tap(find.text('الزبائن'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'مصطفي');
    await tester.pumpAndSettle();
    expect(find.text('مصطفى عيسى'), findsOneWidget);
    expect(find.text('أحمد سالم'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'ابو محمد');
    await tester.pumpAndSettle();
    expect(find.text('أحمد سالم'), findsOneWidget);
    expect(find.text('مصطفى عيسى'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'سمير');
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد زبون بهذا الاسم'), findsOneWidget);
  });

  testWidgets('edits an existing customer', (tester) async {
    final repo = InMemoryCustomerRepository();
    await repo.add(const CustomerInput(name: 'خالد'));
    await pumpApp(tester, customers: repo);
    await tester.tap(find.text('الزبائن'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('خالد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تعديل'));
    await tester.pumpAndSettle();
    expect(find.text('تعديل الزبون'), findsOneWidget);
    await tester.enterText(_field('الاسم'), 'خالد حمدان');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    // Back on the customer screen, the title shows the new name.
    expect(find.text('خالد حمدان'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('خالد حمدان'), findsOneWidget);
    expect(find.text('خالد'), findsNothing);
  });
}
