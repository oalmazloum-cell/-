import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/features/transactions/domain/ledger_transaction.dart';
import 'package:hisabi/features/voice/domain/voice_parse_result.dart';

import 'voice_test_data.dart';

VoiceParseResult parse(String text) => testParser().parse(text);

/// `itemId: quantity unit` for each line, e.g. `tomato:1 كيلو`.
List<String> linesOf(VoiceParseResult r) => [
  for (final l in r.lines) '${l.line.itemId}:${l.line.quantity} ${l.line.unit}',
];

void main() {
  group('أمثلة المواصفات', () {
    test('سجّل على أحمد خمسين شيكل وقية كفتة وجاجة', () {
      final r = parse('سجّل على أحمد خمسين شيكل وقية كفتة وجاجة');
      expect(r.type, TxType.debt);
      expect(r.customer?.id, 'ahmad');
      expect(linesOf(r), ['kofta:1.0 وقية', 'chicken:1.0 حبة']);
      expect(r.statedAmount, 50);
      expect(r.amount, 50);
    });

    test('أحمد دفع عشرين', () {
      final r = parse('أحمد دفع عشرين');
      expect(r.type, TxType.payment);
      expect(r.customer?.id, 'ahmad');
      expect(r.lines, isEmpty);
      expect(r.amount, 20);
    });

    test('حط على أبو محمد كيلو بندورة ونص كيلو خيار', () {
      final r = parse('حط على أبو محمد كيلو بندورة ونص كيلو خيار');
      expect(r.type, TxType.debt);
      expect(r.customer?.id, 'khaled');
      expect(linesOf(r), ['tomato:1.0 كيلو', 'cucumber:0.5 كيلو']);
      expect(r.statedAmount, isNull);
      expect(r.amount, 5); // 3 + 0.5 × 4
    });
  });

  group('نوع العملية', () {
    test('"دين" يعني دين', () {
      expect(parse('دين على سمير عشرة شيكل').type, TxType.debt);
    });

    test('"سدّد" يعني دفعة', () {
      final r = parse('سمير سدّد ميه');
      expect(r.type, TxType.payment);
      expect(r.amount, 100);
    });

    test('"نزّل عن" يعني دفعة', () {
      final r = parse('نزّل عن علي تلاتين شيكل');
      expect(r.type, TxType.payment);
      expect(r.customer?.id, 'ali');
      expect(r.amount, 30);
    });

    test('"نزّل على" يعني دين', () {
      final r = parse('نزّل على محمود كيلو سكر');
      expect(r.type, TxType.debt);
      expect(r.customer?.id, 'mahmoud');
      expect(linesOf(r), ['sugar:1.0 كيلو']);
    });

    test('"دفعلي" بصيغة المتكلم', () {
      expect(parse('إبراهيم دفعلي خمسين').type, TxType.payment);
    });

    test('بدون كلمة نوع وفيه أصناف يُعتبر دين', () {
      final r = parse('أحمد ربطة خبز');
      expect(r.type, TxType.debt);
      expect(linesOf(r), ['bread:1.0 ربطة']);
    });

    test('بدون كلمة نوع ولا أصناف: النوع غير معروف', () {
      expect(parse('أحمد خمسين').type, isNull);
    });

    test('"سجّل على علي" لا يخلط حرف الجر باسم الزبون', () {
      final r = parse('سجل على علي حليب');
      expect(r.customer?.id, 'ali');
      expect(r.type, TxType.debt);
    });
  });

  group('الزبون', () {
    test('بالاسم الكامل', () {
      expect(parse('سجل على سمير النجار رز').customer?.id, 'samir');
    });

    test('مع ال التعريف والهمزات والتشكيل', () {
      expect(parse('حطّ على إِبراهيم خبز').customer?.id, 'ibrahim');
      expect(parse('حط على ابراهيم خبز').customer?.id, 'ibrahim');
    });

    test('اسم يبدأ بـ "أم"', () {
      expect(parse('سجل على ام يوسف علبة حليب').customer?.id, 'umyousef');
    });

    test('خطأ بسيط في الاسم يُقبل', () {
      // "سمبر" بدل "سمير" (حرف واحد).
      expect(parse('سمبر دفع عشرين').customer?.id, 'samir');
    });

    test('اسم مختلف كثيراً لا يطابق', () {
      expect(parse('يوسف دفع عشرين').customer, isNull);
      expect(parse('يوسف دفع عشرين').customerCandidates, isEmpty);
    });

    test('عدة زبائن بنفس الاسم: يُسأل أيهم', () {
      final parser = testParser(
        customers: [...testCustomers, customer('ahmad2', 'أحمد خليل')],
      );
      final r = parser.parse('أحمد دفع عشرين');
      expect(r.customer, isNull);
      expect(r.isCustomerAmbiguous, isTrue);
      expect(r.customerCandidates.map((c) => c.id), ['ahmad', 'ahmad2']);
    });

    test('الاسم الثاني يحسم بين المتشابهين', () {
      final parser = testParser(
        customers: [...testCustomers, customer('ahmad2', 'أحمد خليل')],
      );
      expect(parser.parse('أحمد خليل دفع عشرين').customer?.id, 'ahmad2');
    });

    test('"أبو" وحدها لا تكفي', () {
      expect(parse('سجل على أبو كيلو رز').customer, isNull);
    });
  });

  group('الأصناف والكميات', () {
    test('وقيتين', () {
      expect(linesOf(parse('حط على أحمد وقيتين كفتة')), ['kofta:2.0 وقية']);
    });

    test('حبتين جاج', () {
      expect(linesOf(parse('حط على أحمد حبتين جاج')), ['chicken:2.0 حبة']);
    });

    test('جاجتين بصيغة المثنى', () {
      expect(linesOf(parse('سجل على أحمد جاجتين')), ['chicken:2.0 حبة']);
    });

    test('كيلو ونص بندورة', () {
      final r = parse('سجل على أحمد كيلو ونص بندورة');
      expect(linesOf(r), ['tomato:1.5 كيلو']);
      expect(r.amount, 4.5);
    });

    test('كيلو إلا ربع', () {
      expect(linesOf(parse('سجل على أحمد كيلو الا ربع خيار')), [
        'cucumber:0.75 كيلو',
      ]);
    });

    test('ربع كيلو', () {
      expect(linesOf(parse('سجل على أحمد ربع كيلو سكر')), ['sugar:0.25 كيلو']);
    });

    test('رقم ثم وحدة: تلات كيلو رز', () {
      final r = parse('سجل على أحمد تلات كيلو رز');
      expect(linesOf(r), ['rice:3.0 كيلو']);
      expect(r.amount, 21);
    });

    test('أرقام عربية: ٢ كيلو بندورة', () {
      expect(linesOf(parse('سجل على أحمد ٢ كيلو بندورة')), ['tomato:2.0 كيلو']);
    });

    test('رقم بدون وحدة قبل الصنف: خمس حبات بيض', () {
      expect(linesOf(parse('سجل على أحمد خمس حبات بيض')), ['egg:5.0 حبة']);
    });

    test('صنف من كلمتين: لتر زيت زيتون', () {
      final r = parse('سجل على أحمد لتر زيت زيتون');
      expect(linesOf(r), ['oil:1.0 لتر']);
      expect(r.amount, 30);
    });

    test('اسم بديل للصنف: طماطم = بندورة', () {
      expect(linesOf(parse('سجل على أحمد كيلو طماطم')), ['tomato:1.0 كيلو']);
    });

    test('الوحدة بعد الصنف: بندورة كيلو', () {
      expect(linesOf(parse('سجل على أحمد بندورة كيلوين')), ['tomato:2.0 كيلو']);
    });

    test('عدة أصناف بحرف العطف', () {
      final r = parse('حط على سمير ربطة خبز وعلبة حليب وكيلو سكر');
      expect(linesOf(r), ['bread:1.0 ربطة', 'milk:1.0 علبة', 'sugar:1.0 كيلو']);
      expect(r.amount, 15);
    });

    test('وحدة مختلفة عن وحدة الصنف: السعر غير معروف', () {
      final r = parse('سجل على أحمد كيلو جاج');
      expect(linesOf(r), ['chicken:1.0 كيلو']);
      expect(r.hasUnknownPrices, isTrue);
      expect(r.lines.single.line.price, 0);
    });

    test('صنف غير موجود يظهر ككلمة غير مفهومة', () {
      final r = parse('سجل على أحمد كيلو موز');
      expect(r.lines, isEmpty);
      expect(r.unknownWords, contains('موز'));
    });
  });

  group('المبلغ', () {
    test('ميه وعشرين شيكل', () {
      expect(parse('أحمد دفع ميه وعشرين شيكل').amount, 120);
    });

    test('أرقام عربية مع ₪', () {
      expect(parse('أحمد دفع ٧٥ ₪').amount, 75);
    });

    test('شواكل', () {
      expect(parse('سمير دفع عشر شواكل').amount, 10);
    });

    test('شيكلين', () {
      expect(parse('سجل على علي شيكلين').amount, 2);
    });

    test('خمسطعش', () {
      expect(parse('علي دفع خمسطعش شيكل').amount, 15);
    });

    test('تلتميه وخمسين', () {
      expect(parse('محمود سدد تلتميه وخمسين').amount, 350);
    });

    test('عشرين ونص', () {
      expect(parse('أحمد دفع عشرين ونص').amount, 20.5);
    });

    test('المبلغ المذكور يغلب أسعار الأصناف', () {
      final r = parse('سجل على أحمد كيلو بندورة بعشرة');
      expect(r.itemsTotal, 3);
      expect(r.amount, 10);
    });

    test('بدون مبلغ يُحسب من الأصناف', () {
      final r = parse('سجل على أحمد وقيتين كفتة وحبتين جاج');
      expect(r.statedAmount, isNull);
      expect(r.amount, 74); // 2×12 + 2×25
    });

    test('رقم ملتصق بالكلمة: 50شيكل', () {
      expect(parse('أحمد دفع 50شيكل').amount, 50);
    });
  });
}
