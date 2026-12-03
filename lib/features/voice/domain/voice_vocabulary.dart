/// Fixed spoken words the voice parser understands (all normalized with
/// `normalizeArabic`: ة→ه, ى→ي, no hamza on alef).
library;

/// A unit as it should be shown/saved, keyed by its normalized form.
const Map<String, String> unitDisplay = {
  'كيلو': 'كيلو',
  'وقيه': 'وقية',
  'حبه': 'حبة',
  'علبه': 'علبة',
  'كيس': 'كيس',
  'ربطه': 'ربطة',
  'لتر': 'لتر',
};

/// Spoken unit word → (normalized unit, quantity it implies by itself;
/// null for plurals, which need a number before them).
const Map<String, (String, double?)> unitWords = {
  'كيلو': ('كيلو', 1),
  'كيلوغرام': ('كيلو', 1),
  'كيلوين': ('كيلو', 2),
  'كيلوات': ('كيلو', null),
  'كيلويات': ('كيلو', null),
  'كيلوهات': ('كيلو', null),
  'وقيه': ('وقيه', 1),
  'اوقيه': ('وقيه', 1),
  'وقيتين': ('وقيه', 2),
  'وقيات': ('وقيه', null),
  'اواق': ('وقيه', null),
  'حبه': ('حبه', 1),
  'حبتين': ('حبه', 2),
  'حبات': ('حبه', null),
  'علبه': ('علبه', 1),
  'علبتين': ('علبه', 2),
  'علب': ('علبه', null),
  'كيس': ('كيس', 1),
  'كيسين': ('كيس', 2),
  'اكياس': ('كيس', null),
  'ربطه': ('ربطه', 1),
  'ربطتين': ('ربطه', 2),
  'ربطات': ('ربطه', null),
  'لتر': ('لتر', 1),
  'لترين': ('لتر', 2),
  'لترات': ('لتر', null),
};

/// Currency words → the amount they imply by themselves (dual forms).
const Map<String, double?> currencyWords = {
  'شيكل': null,
  'شيقل': null,
  'شيكلات': null,
  'شيقلات': null,
  'شواكل': null,
  'شواقل': null,
  'شيكلين': 2,
  'شيقلين': 2,
  '₪': null,
};

/// Fractions said before a unit or item: "نص كيلو", "ربع كيلو".
const Map<String, double> fractionWords = {'نص': 0.5, 'نصف': 0.5, 'ربع': 0.25};

/// Verbs that mean "record a debt on …".
const Set<String> debtVerbs = {
  'سجل', 'سجلي', 'سجله', 'سجلها', 'سجللي', //
  'حط', 'حطي', 'حطه', 'حطها', 'حطلي', //
  'اكتب', 'اكتبي', 'اكتبله', 'اكتبلي', //
  'قيد', 'قيدي', 'دين', 'دينه', 'ديني', 'استدان', //
  'اخد', 'اخذ', 'اخدت', 'اخذت', 'اشتري', 'اشترت', 'اشترى',
};

/// Verbs that mean "… paid".
const Set<String> paymentVerbs = {
  'دفع', 'دفعت', 'دفعلي', 'دفعتلي', 'دافع', 'دافعه', //
  'سدد', 'سددت', 'سددلي', 'سد', 'مسدد', //
  'قبضت', 'قبضنا', 'استلمت', 'استلمنا', 'وصلني',
};

/// "نزّل" needs a preposition to tell its meaning:
/// "نزّل عن أحمد" = payment, "نزّل على أحمد" = debt.
const Set<String> lowerVerbs = {'نزل', 'نزلي', 'نزله', 'نزللي'};

/// Prepositions right after a verb ("سجّل على", "نزّل عن").
const Set<String> onWords = {'علي', 'ع', 'عل', 'عليه', 'عليها'};
const Set<String> fromWords = {'عن', 'من'};

/// Words that carry no information for the parser.
const Set<String> fillerWords = {
  'يا', 'له', 'لها', 'لي', 'الي', 'اللي', 'في', 'هاد', 'هذا', 'هاي', //
  'كمان', 'بس', 'مع', 'حساب', 'حسابه', 'حسابها', 'عحساب', 'الحساب', //
  'و', 'او', 'كل', 'شي', 'اشي', 'عنده', 'عليه', 'عليها', 'علي', 'ع', //
  'عن', 'من', 'لو', 'سمحت', 'الله', 'يخليك', 'الدين', 'دين', 'مبلغ', //
  'بقيمه', 'قيمته', 'سعره', 'حقه', 'حقها', 'المجموع', 'الكل', 'اليوم',
};
