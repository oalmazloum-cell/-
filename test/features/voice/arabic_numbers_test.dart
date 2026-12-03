import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/voice/domain/arabic_numbers.dart';

void main() {
  const cases = {
    'واحد': 1.0,
    'تلاتة': 3.0,
    'عشرة': 10.0,
    'حداش': 11.0,
    'اطنعش': 12.0,
    'خمسطعش': 15.0,
    'تمنطعش': 18.0,
    'خمسة عشر': 15.0,
    'عشرين': 20.0,
    'خمسة وعشرين': 25.0,
    'خمسة و عشرين': 25.0,
    'ميه': 100.0,
    'مية وعشرين': 120.0,
    'ميتين': 200.0,
    'تلتميه': 300.0,
    'تلات ميه': 300.0,
    'خمسميه وخمسين': 550.0,
    'ألف': 1000.0,
    'ألفين وخمسميه': 2500.0,
    'خمس آلاف': 5000.0,
    'عشرين ونص': 20.5,
    '١٢٠': 120.0,
    '12.5': 12.5,
    '٧٫٥': 7.5,
  };
  for (final entry in cases.entries) {
    test('${entry.key} = ${entry.value}', () {
      expect(parseSpokenNumber(entry.key), entry.value);
    });
  }

  test('كلام ليس رقماً', () {
    expect(parseSpokenNumber('بندورة'), isNull);
    expect(parseSpokenNumber('خمسين بندورة'), isNull);
  });

  test('رقمان بدون واو لا يُجمعان', () {
    expect(parseSpokenNumber('تلاتة خمسة'), isNull);
  });
}
