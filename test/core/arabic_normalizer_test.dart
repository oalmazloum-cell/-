import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/text/arabic_normalizer.dart';

void main() {
  group('normalizeArabic – alef forms', () {
    test('أ → ا', () => expect(normalizeArabic('أحمد'), 'احمد'));
    test('إ → ا', () => expect(normalizeArabic('إبراهيم'), 'ابراهيم'));
    test('آ → ا', () => expect(normalizeArabic('آمنة'), 'امنه'));
    test('ٱ (wasla) → ا', () => expect(normalizeArabic('ٱلسلام'), 'السلام'));
    test('all forms in one word', () {
      expect(normalizeArabic('أإآا'), 'اااا');
    });
  });

  group('normalizeArabic – taa marbuta and alef maqsura', () {
    test('ة → ه', () => expect(normalizeArabic('دجاجة'), 'دجاجه'));
    test('ى → ي', () => expect(normalizeArabic('عيسى'), 'عيسي'));
    test('مصطفى and مصطفي match', () {
      expect(normalizeArabic('مصطفى'), normalizeArabic('مصطفي'));
    });
    test('فاطمة and فاطمه match', () {
      expect(normalizeArabic('فاطمة'), normalizeArabic('فاطمه'));
    });
  });

  group('normalizeArabic – diacritics and tatweel', () {
    test('removes fatha, damma, kasra, sukun, shadda', () {
      expect(normalizeArabic('مُحَمَّد'), 'محمد');
      expect(normalizeArabic('سَجِّلْ'), 'سجل');
    });
    test('removes tanween', () {
      expect(normalizeArabic('شيكلاً'), 'شيكلا');
      expect(normalizeArabic('كتابٌ كتابٍ'), 'كتاب كتاب');
    });
    test('removes superscript alef', () {
      expect(normalizeArabic('هٰذا'), 'هذا');
    });
    test('removes tatweel', () {
      expect(normalizeArabic('أحـــمد'), 'احمد');
      expect(normalizeArabic('كـفـتـة'), 'كفته');
    });
    test('diacritics + alef + taa together', () {
      expect(normalizeArabic('أُسَامَةُ'), 'اسامه');
    });
  });

  group('normalizeArabic – spacing and case', () {
    test('trims and collapses whitespace', () {
      expect(normalizeArabic('  أبو   محمد \n'), 'ابو محمد');
    });
    test('lower-cases Latin letters', () {
      expect(normalizeArabic('Pepsi'), 'pepsi');
    });
    test('keeps digits and other letters', () {
      expect(normalizeArabic('رز 5 كيلو'), 'رز 5 كيلو');
      expect(normalizeArabic('ؤ ئ ء'), 'ؤ ئ ء');
    });
    test('empty and whitespace-only input', () {
      expect(normalizeArabic(''), '');
      expect(normalizeArabic('   '), '');
    });
    test('is idempotent', () {
      const s = 'إِبْرَاهِيمُ أبو الـعـبـد';
      expect(normalizeArabic(normalizeArabic(s)), normalizeArabic(s));
    });
  });

  group('matchesArabic', () {
    test('matches regardless of hamza and taa', () {
      expect(matchesArabic('أحمد سالم', 'احمد'), isTrue);
      expect(matchesArabic('دجاجة', 'دجاجه'), isTrue);
      expect(matchesArabic('أبو محمد', 'ابو محمد'), isTrue);
    });
    test('matches with diacritics in either side', () {
      expect(matchesArabic('مُحَمَّد', 'محمد'), isTrue);
      expect(matchesArabic('محمد', 'مُحَمَّد'), isTrue);
    });
    test('empty query matches everything', () {
      expect(matchesArabic('أي شيء', ''), isTrue);
      expect(matchesArabic('أي شيء', '  '), isTrue);
    });
    test('does not match different words', () {
      expect(matchesArabic('أحمد', 'محمود'), isFalse);
    });
  });
}
