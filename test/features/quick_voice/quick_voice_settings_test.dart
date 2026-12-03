import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_quick_voice.dart';
import '../../helpers/pump_app.dart';

Future<void> _openSettings(
  WidgetTester tester,
  FakeQuickVoiceService service,
  FakePermissionsService permissions,
) async {
  await pumpApp(tester, quickVoice: service, permissions: permissions);
  await tester.tap(find.byTooltip('الإعدادات'));
  await tester.pumpAndSettle();
}

final _micSwitch = find.descendant(
  of: find.widgetWithText(SwitchListTile, 'زر الميكروفون في الإشعار'),
  matching: find.byType(Switch),
);

void main() {
  testWidgets('تشغيل زر الميكروفون يطلب الأذونات ويشغّل الإشعار', (
    tester,
  ) async {
    final service = FakeQuickVoiceService();
    await _openSettings(tester, service, FakePermissionsService());

    expect(find.text('زر الميكروفون في الإشعار'), findsOneWidget);
    await tester.tap(_micSwitch);
    await tester.pumpAndSettle();

    expect(service.enabled, isTrue);
    expect(find.text('تم تشغيل زر الميكروفون في الإشعار'), findsOneWidget);

    await tester.tap(_micSwitch);
    await tester.pumpAndSettle();
    expect(service.enabled, isFalse);
  });

  testWidgets('رفض إذن الإشعارات: لا يتشغّل ويظهر السبب', (tester) async {
    final service = FakeQuickVoiceService();
    final permissions = FakePermissionsService()..notifications = false;
    await _openSettings(tester, service, permissions);

    await tester.tap(_micSwitch);
    await tester.pumpAndSettle();

    expect(service.enabled, isFalse);
    expect(find.textContaining('تسمح للتطبيق بالإشعارات'), findsOneWidget);
  });

  testWidgets('رفض إذن الميكروفون: لا يتشغّل', (tester) async {
    final service = FakeQuickVoiceService();
    final permissions = FakePermissionsService()..microphone = false;
    await _openSettings(tester, service, permissions);

    await tester.tap(_micSwitch);
    await tester.pumpAndSettle();
    expect(service.enabled, isFalse);
    expect(find.textContaining('باستخدام الميكروفون'), findsOneWidget);
  });

  testWidgets('ملاحظات البطارية لسامسونج وشاومي وزر الاستثناء', (tester) async {
    final permissions = FakePermissionsService();
    await _openSettings(tester, FakeQuickVoiceService(), permissions);

    await tester.scrollUntilVisible(find.text('جوالات سامسونج'), 300);
    expect(find.text('جوالات سامسونج'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('جوالات شاومي وريدمي وبوكو'),
      300,
    );
    expect(find.text('جوالات شاومي وريدمي وبوكو'), findsOneWidget);
    expect(
      find.text('حسابي غير مستثنى من توفير البطارية', skipOffstage: false),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('استثناء حسابي من توفير البطارية'),
      -300,
    );

    await tapVisible(tester, find.text('استثناء حسابي من توفير البطارية'));
    expect(permissions.battery, isTrue);
    expect(
      find.text('حسابي مستثنى من توفير البطارية', skipOffstage: false),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('فتح إعدادات التطبيق في الجوال'),
      200,
    );
    await tapVisible(tester, find.text('فتح إعدادات التطبيق في الجوال'));
    expect(permissions.settingsOpened, 1);
  });
}
