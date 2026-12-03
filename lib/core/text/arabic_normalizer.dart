/// Normalizes Arabic text so that different spellings of the same word match.
///
/// Used by every search and matching operation in the app:
/// - أ إ آ ٱ → ا
/// - ة → ه
/// - ى → ي
/// - removes diacritics (tashkeel) and tatweel (ـ)
/// - lower-cases Latin letters, trims and collapses spaces
String normalizeArabic(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (_isDiacritic(rune) || rune == _tatweel) continue;
    buffer.writeCharCode(_replacements[rune] ?? rune);
  }
  return buffer.toString().toLowerCase().replaceAll(_spaces, ' ').trim();
}

/// Whether [text] contains [query] after normalizing both.
bool matchesArabic(String text, String query) {
  final q = normalizeArabic(query);
  if (q.isEmpty) return true;
  return normalizeArabic(text).contains(q);
}

const _tatweel = 0x0640;

const _replacements = <int, int>{
  0x0623: 0x0627, // أ → ا
  0x0625: 0x0627, // إ → ا
  0x0622: 0x0627, // آ → ا
  0x0671: 0x0627, // ٱ → ا
  0x0629: 0x0647, // ة → ه
  0x0649: 0x064A, // ى → ي
};

final _spaces = RegExp(r'\s+');

bool _isDiacritic(int rune) =>
    (rune >= 0x064B && rune <= 0x065F) || // fathatan … sukun & extras
    rune == 0x0670 || // superscript alef
    (rune >= 0x0610 && rune <= 0x061A) || // Quranic marks
    (rune >= 0x06D6 && rune <= 0x06ED); // Quranic annotation signs
