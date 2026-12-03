import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/voice/domain/yes_no.dart';

void main() {
  for (final w in ['نعم', 'آه', 'ايوه', 'أكيد', 'تمام', 'احفظ', 'نعم احفظ']) {
    test('"$w" = نعم', () => expect(parseYesNo(w), YesNo.yes));
  }
  for (final w in ['لا', 'لأ', 'إلغاء', 'بلاش', 'لا لا', 'لا تحفظ']) {
    test('"$w" = لا', () => expect(parseYesNo(w), YesNo.no));
  }
  test('كلام غير واضح', () {
    expect(parseYesNo('بندورة'), isNull);
    expect(parseYesNo(''), isNull);
  });
}
