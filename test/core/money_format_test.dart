import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/utils/money_format.dart';

void main() {
  test('formats whole amounts with thousands separators', () {
    expect(formatMoney(0), '0 ₪');
    expect(formatMoney(50), '50 ₪');
    expect(formatMoney(1250), '1,250 ₪');
    expect(formatMoney(1234567), '1,234,567 ₪');
  });

  test('keeps fractions without trailing zeros', () {
    expect(formatMoney(145.5), '145.5 ₪');
    expect(formatMoney(12.25), '12.25 ₪');
  });

  test('handles negative amounts', () {
    expect(formatMoney(-30), '-30 ₪');
  });

  test('rounds floating-point noise', () {
    expect(formatMoney(36.9999999), '37 ₪');
    expect(formatMoney(0.1 + 0.2), '0.3 ₪');
  });
}
