import 'voice_text.dart';

/// A number found in a token list: its [value] and how many tokens it
/// used.
class NumberMatch {
  const NumberMatch(this.value, this.length);

  final double value;
  final int length;
}

enum _Kind { plain, hundred, thousand, ten }

class _Atom {
  const _Atom(this.value, [this.kind = _Kind.plain]);

  final int value;
  final _Kind kind;
}

/// Spoken Arabic number words (normalized), including Gaza/Levantine
/// forms: تلات، تمنطعش، ميه، ميتين…
final Map<String, _Atom> _atoms = {
  for (final w in ['واحد', 'وحده']) w: const _Atom(1),
  for (final w in ['اتنين', 'اثنين', 'تنين', 'ثنتين', 'تنتين', 'اثنتين'])
    w: const _Atom(2),
  for (final w in ['تلاته', 'ثلاثه', 'تلات', 'ثلاث']) w: const _Atom(3),
  for (final w in ['اربعه', 'اربع']) w: const _Atom(4),
  for (final w in ['خمسه', 'خمس']) w: const _Atom(5),
  for (final w in ['سته', 'ست']) w: const _Atom(6),
  for (final w in ['سبعه', 'سبع']) w: const _Atom(7),
  for (final w in ['تمانيه', 'ثمانيه', 'تماني', 'ثماني', 'تمن'])
    w: const _Atom(8),
  for (final w in ['تسعه', 'تسع']) w: const _Atom(9),
  'عشره': const _Atom(10),
  'عشر': const _Atom(10, _Kind.ten),
  for (final w in ['احدعش', 'احدعشر', 'حدعش', 'حداش', 'احداشر', 'احداش'])
    w: const _Atom(11),
  for (final w in [
    'اتنعش',
    'اثنعش',
    'اطنعش',
    'طنعش',
    'اتناشر',
    'اتناعش',
    'اثناعشر',
  ])
    w: const _Atom(12),
  ..._teens(13, ['تلت', 'تلات', 'ثلاث', 'ثلث', 'تل']),
  ..._teens(14, ['اربع']),
  ..._teens(15, ['خمس']),
  ..._teens(16, ['ست', 'س']),
  ..._teens(17, ['سبع']),
  ..._teens(18, ['تمن', 'ثمان', 'تمان']),
  ..._teens(19, ['تسع']),
  'عشرين': const _Atom(20),
  for (final w in ['تلاتين', 'ثلاثين']) w: const _Atom(30),
  'اربعين': const _Atom(40),
  'خمسين': const _Atom(50),
  'ستين': const _Atom(60),
  'سبعين': const _Atom(70),
  for (final w in ['تمانين', 'ثمانين']) w: const _Atom(80),
  'تسعين': const _Atom(90),
  for (final w in ['ميه', 'مايه', 'مائه', 'مئه', 'ميت'])
    w: const _Atom(100, _Kind.hundred),
  for (final w in ['ميتين', 'مئتين', 'ميتان', 'مايتين', 'مائتين', 'مئتان'])
    w: const _Atom(200),
  ..._hundreds(300, ['تلت', 'تلات', 'ثلاث', 'ثلث']),
  ..._hundreds(400, ['اربع']),
  ..._hundreds(500, ['خمس']),
  ..._hundreds(600, ['ست']),
  ..._hundreds(700, ['سبع']),
  ..._hundreds(800, ['تمن', 'ثمان', 'تمان']),
  ..._hundreds(900, ['تسع']),
  'الف': const _Atom(1000, _Kind.thousand),
  'الاف': const _Atom(1000, _Kind.thousand),
  'الوف': const _Atom(1000, _Kind.thousand),
  'الفين': const _Atom(2000),
};

Map<String, _Atom> _teens(int value, List<String> stems) => {
  for (final s in stems)
    for (final end in ['طعش', 'تعش', 'طاش', 'تاش', 'تاشر', 'طعشر', 'عشر'])
      if (!(s.length < 3 && end == 'عشر')) '$s$end': _Atom(value),
};

Map<String, _Atom> _hundreds(int value, List<String> stems) => {
  for (final s in stems)
    for (final end in ['ميه', 'مايه', 'مائه', 'مئه', 'مية'])
      '$s$end': _Atom(value),
};

/// Whether [token] (or a particle-stripped form) is a number word or digits.
bool isNumberToken(String token) =>
    _atomOf(token, allowParticles: true) != null;

_Atom? _atomOf(String token, {required bool allowParticles}) {
  final digits = double.tryParse(token);
  if (digits != null) return null;
  if (_atoms[token] case final a?) return a;
  if (!allowParticles) return null;
  for (final p in const ['و', 'ب']) {
    if (token.startsWith(p) && token.length > 2) {
      final a = _atoms[token.substring(1)];
      if (a != null) return a;
    }
  }
  return null;
}

double? _digits(String token) {
  for (final t in [token, if (token.length > 1) token.substring(1)]) {
    final v = double.tryParse(t);
    if (v != null && (t == token || 'وب'.contains(token[0]))) return v;
  }
  return null;
}

/// Reads a number that starts at [start]: digits ("120", "بـ50") or words
/// ("ميه وعشرين", "خمسه وتلاتين", "الفين وخمسميه", "خمسطعش").
/// A trailing "ونص" adds a half ("عشرين ونص" = 20.5).
NumberMatch? readNumber(List<String> tokens, int start) {
  if (start >= tokens.length) return null;
  final first = tokens[start];

  final d = _digits(first);
  if (d != null) return _withHalf(tokens, start, d, 1);

  var total = 0;
  var current = 0;
  var i = start;
  var lastWasPlainUnit = false; // 1–9 said without "و", e.g. "تلات" ميه

  while (i < tokens.length) {
    var tok = tokens[i];
    var joined = false; // token started with "و"
    if (i > start && tok == 'و' && i + 1 < tokens.length) {
      final nextAtom = _atomOf(tokens[i + 1], allowParticles: false);
      if (nextAtom == null) break;
      i++;
      tok = tokens[i];
      joined = true;
    }
    _Atom? atom;
    if (i == start) {
      atom = _atomOf(tok, allowParticles: true);
    } else {
      atom = _atoms[tok];
      if (atom == null && tok.startsWith('و') && tok.length > 2) {
        atom = _atoms[tok.substring(1)];
        joined = true;
      }
      // Without "و" only a multiplier may follow ("تلات ميه", "خمس الاف",
      // "خمسه عشر").
      if (atom != null && !joined && atom.kind == _Kind.plain) break;
    }
    if (atom == null) break;

    switch (atom.kind) {
      case _Kind.hundred:
        if (lastWasPlainUnit && !joined && current > 0 && current < 10) {
          current *= 100;
        } else {
          current += 100;
        }
      case _Kind.thousand:
        total += (current == 0 ? 1 : current) * 1000;
        current = 0;
      case _Kind.ten:
        if (!joined && lastWasPlainUnit && current > 0 && current < 10) {
          current += 10; // "خمسه عشر"
        } else {
          current += 10;
        }
      case _Kind.plain:
        current += atom.value;
    }
    lastWasPlainUnit = atom.kind == _Kind.plain && atom.value < 10 && !joined;
    i++;
  }
  if (i == start) return null;
  return _withHalf(tokens, start, (total + current).toDouble(), i - start);
}

NumberMatch _withHalf(List<String> tokens, int start, double value, int len) {
  final i = start + len;
  if (i < tokens.length && tokens[i] == 'ونص') {
    return NumberMatch(value + 0.5, len + 1);
  }
  if (i + 1 < tokens.length && tokens[i] == 'و' && tokens[i + 1] == 'نص') {
    return NumberMatch(value + 0.5, len + 2);
  }
  return NumberMatch(value, len);
}

/// Parses a whole phrase as one number, e.g. "ميه وعشرين" → 120.
double? parseSpokenNumber(String text) {
  final tokens = tokenize(text);
  final m = readNumber(tokens, 0);
  return m != null && m.length == tokens.length ? m.value : null;
}
