import 'voice_text.dart';

enum YesNo { yes, no }

const _yes = {
  'نعم', 'اه', 'ايوه', 'ايوا', 'اي', 'ايه', 'اكيد', 'صح', 'تمام', //
  'احفظ', 'احفظه', 'احفظها', 'حفظ', 'اوكي', 'اوك', 'طيب', 'يلا', //
  'موافق', 'ماشي', 'مزبوط', 'زابط', 'سجل', 'سجله',
};

const _no = {
  'لا', 'لاء', 'لأ', 'لع', 'كلا', 'الغي', 'الغيه', 'الغاء', 'بلاش', //
  'مش', 'غلط', 'خطا', 'ارجع', 'وقف', 'لاتحفظ',
};

/// Reads a spoken confirmation: "نعم" / "آه" → yes, "لا" / "إلغاء" → no.
/// Returns null when unclear (both or neither were heard).
YesNo? parseYesNo(String text) {
  final tokens = tokenize(text);
  final hasNo = tokens.any(_no.contains);
  final hasYes = tokens.any(_yes.contains);
  if (hasNo && !hasYes) return YesNo.no;
  if (hasYes && !hasNo) return YesNo.yes;
  // "لا تحفظ" / "لا، احفظ": the first word decides.
  if (hasNo && hasYes && tokens.isNotEmpty) {
    if (_no.contains(tokens.first)) return YesNo.no;
    if (_yes.contains(tokens.first)) return YesNo.yes;
  }
  return null;
}
