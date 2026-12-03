import '../../../core/text/arabic_normalizer.dart';
import '../../../core/utils/number_parse.dart';

/// Splits recognized speech into normalized tokens.
///
/// Arabic letters are normalized, Arabic digits become Western digits,
/// punctuation is dropped and digits glued to words are separated
/// ("50شيكل" → "50 شيكل").
List<String> tokenize(String text) {
  var s = normalizeArabic(toWesternDigits(text));
  s = s.replaceAll(RegExp(r'[،,؟?!:؛;"()\[\]«»\-_/\\]'), ' ');
  // A dot is kept only inside a number ("12.5").
  s = s.replaceAll(RegExp(r'(?<!\d)\.|\.(?!\d)'), ' ');
  s = s.replaceAllMapped(
    RegExp(r'(\d)([^\d\s.])|([^\d\s.])(\d)'),
    (m) => m[1] != null ? '${m[1]} ${m[2]}' : '${m[3]} ${m[4]}',
  );
  return s.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
}

/// Drops a leading "ال" (definite article) from longer words.
String bare(String word) =>
    word.length > 3 && word.startsWith('ال') ? word.substring(2) : word;

/// The forms a spoken token may stand for, after removing attached
/// particles: و (and), ب (with/for), ل (for), ع (on), ف, and ال.
/// e.g. "وبالخيار" → {وبالخيار, بالخيار, خيار, …}.
Set<String> variants(String token) {
  final out = <String>{token, bare(token)};
  var current = {token};
  // Up to two stacked particles, e.g. "وب…", "ول…".
  for (var round = 0; round < 2; round++) {
    final next = <String>{};
    for (final t in current) {
      for (final p in const ['و', 'ب', 'ل', 'ع', 'ف']) {
        if (t.length > p.length + 1 && t.startsWith(p)) {
          final rest = t.substring(p.length);
          next.add(rest);
          out
            ..add(rest)
            ..add(bare(rest));
          // "للخيار" = "ل" + "الخيار".
          if (p == 'ل' && rest.startsWith('ل') && rest.length > 2) {
            out.add(rest.substring(1));
          }
        }
      }
    }
    current = next;
  }
  return out;
}

/// Edit distance between two short words.
int levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// How well [token] matches the dictionary word [target] (both
/// normalized): 2 = exact, 1 = one small typo (words of 4+ letters),
/// 0 = no match.
int wordScore(String token, String target) {
  final t = bare(target);
  final forms = variants(token);
  if (forms.contains(t) || forms.contains(target)) return 2;
  if (t.length >= 4) {
    for (final f in forms) {
      if ((f.length - t.length).abs() <= 1 && levenshtein(f, t) <= 1) {
        return 1;
      }
    }
  }
  return 0;
}
