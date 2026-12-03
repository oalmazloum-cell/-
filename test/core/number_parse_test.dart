import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/utils/number_parse.dart';

void main() {
  test('converts Arabic-Indic and Persian digits', () {
    expect(toWesternDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    expect(toWesternDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
    expect(toWesternDigits('٠٥٩٩١٢٣'), '0599123');
  });

  test('parses amounts with Arabic digits and separators', () {
    expect(parseAmount('٢٥'), 25);
    expect(parseAmount('١٢٫٥'), 12.5);
    expect(parseAmount(' 7.25 '), 7.25);
  });

  test('returns null for invalid input', () {
    expect(parseAmount(''), isNull);
    expect(parseAmount('abc'), isNull);
  });
}
