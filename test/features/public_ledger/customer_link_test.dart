import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/public_ledger/domain/customer_link.dart';

void main() {
  test('رابط صفحة الزبون', () {
    expect(customerLinkUrl('abc'), 'https://hisabi-alsalam.web.app/c/abc');
  });

  group('رقم واتساب', () {
    const cases = {
      '0599123456': '970599123456',
      '0569123456': '970569123456',
      '٠٥٩٩١٢٣٤٥٦': '970599123456',
      '059-912-3456': '970599123456',
      '0521234567': '972521234567',
      '+970599123456': '970599123456',
      '00972521234567': '972521234567',
      '599123456': '970599123456',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(whatsAppPhone(e.key), e.value));
    }
    test('رقم غير صالح', () {
      expect(whatsAppPhone(''), isNull);
      expect(whatsAppPhone('1234'), isNull);
      expect(whatsAppPhone('082345678'), isNull);
    });
  });

  test('رسالة الرابط', () {
    final m = customerLinkMessage(customerName: 'أحمد', url: 'https://x/c/t');
    expect(m, startsWith('مرحباً أحمد،'));
    expect(m, contains('محلات السلام'));
    expect(m, endsWith('https://x/c/t'));
  });

  test('رابط واتساب', () {
    final uri = whatsAppUri(phone: '970599123456', message: 'مرحبا رابط');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/970599123456');
    expect(uri.queryParameters['text'], 'مرحبا رابط');
    expect(whatsAppUri(phone: null, message: 'x').path, '/');
  });
}
