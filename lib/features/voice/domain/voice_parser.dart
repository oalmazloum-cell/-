import '../../../core/text/arabic_normalizer.dart';
import '../../customers/domain/customer.dart';
import '../../items/domain/shop_item.dart';
import '../../transactions/domain/debt_draft.dart';
import '../../transactions/domain/ledger_transaction.dart';
import 'arabic_numbers.dart';
import 'voice_parse_result.dart';
import 'voice_text.dart';
import 'voice_vocabulary.dart';

/// Understands a spoken Gaza-dialect sentence such as
/// "سجّل على أحمد خمسين شيكل وقية كفتة وجاجة" or "أحمد دفع عشرين".
///
/// Pure Dart: no Flutter, no I/O, so it is fully unit-tested.
class VoiceParser {
  VoiceParser({required this._customers, required List<ShopItem> items})
    : _items = [
        for (final item in items)
          for (final name in item.allNames)
            if (normalizeArabic(name).isNotEmpty)
              _ItemName(item, normalizeArabic(name).split(' ')),
      ]..sort((a, b) => b.words.length.compareTo(a.words.length));

  final List<Customer> _customers;
  final List<_ItemName> _items;

  VoiceParseResult parse(String transcript) {
    final s = _State(tokenize(transcript));
    final type = _readType(s);
    final candidates = _matchCustomer(s);
    final lines = <VoiceLine>[];
    double? stated;
    double? loose;

    var i = 0;
    while (i < s.length) {
      if (s.used[i]) {
        i++;
        continue;
      }
      final m = _readMeasure(s, i);
      if (m != null) {
        if (m.isMoney) {
          stated = (stated ?? 0) + m.quantity!;
          s.use(i, m.length);
          i += m.length;
          continue;
        }
        final next = s.nextFree(i + m.length);
        final item = next == null ? null : _matchItem(s, next);
        if (item != null && (m.unit != null || m.quantity != null)) {
          s.use(i, m.length);
          s.use(next!, item.length);
          final qty = (m.quantity ?? 1) * (item.dual ? 2 : 1);
          lines.add(_line(item.item, qty, m.unit));
          i = next + item.length;
          continue;
        }
        if (m.unit == null && m.quantity != null) {
          // A bare number not followed by an item: the amount.
          loose ??= m.quantity;
          s.use(i, m.length);
          i += m.length;
          continue;
        }
      }
      final item = _matchItem(s, i);
      if (item != null) {
        s.use(i, item.length);
        var end = i + item.length;
        // "بندورة كيلو": a unit right after the item.
        final after = s.nextFree(end);
        final trailing = after == null ? null : _readMeasure(s, after);
        if (trailing != null &&
            trailing.unit != null &&
            _matchItem(s, after! + trailing.length) == null) {
          s.use(after, trailing.length);
          end = after + trailing.length;
          lines.add(_line(item.item, trailing.quantity ?? 1, trailing.unit));
        } else {
          lines.add(_line(item.item, item.dual ? 2 : 1, null));
        }
        i = end;
        continue;
      }
      i++;
    }

    final unknown = [
      for (var k = 0; k < s.length; k++)
        if (!s.used[k] && !fillerWords.contains(s.tokens[k])) s.tokens[k],
    ];

    return VoiceParseResult(
      transcript: transcript,
      type: type ?? (lines.isNotEmpty ? TxType.debt : null),
      customerCandidates: candidates,
      lines: _merge(lines),
      statedAmount: stated ?? loose,
      unknownWords: unknown,
    );
  }

  // ---------------------------------------------------------------- type

  TxType? _readType(_State s) {
    TxType? debt;
    TxType? payment;
    for (var i = 0; i < s.length; i++) {
      final t = _stripWa(s.tokens[i]);
      final next = i + 1 < s.length ? s.tokens[i + 1] : null;
      if (paymentVerbs.contains(t) || t.startsWith('دفع')) {
        payment = TxType.payment;
        s.use(i, 1);
        if (next != null && (fromWords.contains(next) || next == 'لي')) {
          s.use(i + 1, 1);
        }
      } else if (lowerVerbs.contains(t) && next != null) {
        if (fromWords.contains(next)) {
          payment = TxType.payment;
          s.use(i, 2);
        } else if (onWords.contains(next)) {
          debt = TxType.debt;
          s.use(i, 2);
        }
      } else if (debtVerbs.contains(t)) {
        // "اخدت من أحمد عشرين" = I took money from him: a payment.
        if ((t == 'اخدت' || t == 'اخذت') &&
            next != null &&
            fromWords.contains(next)) {
          payment = TxType.payment;
          s.use(i, 2);
          continue;
        }
        debt = TxType.debt;
        s.use(i, 1);
        if (next != null && onWords.contains(next)) s.use(i + 1, 1);
      }
    }
    return payment ?? debt;
  }

  static String _stripWa(String t) =>
      t.length > 2 && t.startsWith('و') ? t.substring(1) : t;

  // ------------------------------------------------------------ customer

  List<Customer> _matchCustomer(_State s) {
    final scored = <(Customer, _Span)>[];
    for (final c in _customers) {
      _Span? best;
      for (final phrase in [
        normalizeArabic(c.name).split(' '),
        if (c.nickname.trim().isNotEmpty)
          normalizeArabic(c.nickname).split(' '),
      ]) {
        final span = _findPhrase(s, phrase);
        if (span != null && (best == null || span.score > best.score)) {
          best = span;
        }
      }
      if (best != null) scored.add((c, best));
    }
    if (scored.isEmpty) return const [];
    final top = scored.map((e) => e.$2.score).reduce((a, b) => a > b ? a : b);
    final winners = [
      for (final e in scored)
        if (e.$2.score == top) e,
    ];
    for (final w in winners) {
      s.use(w.$2.start, w.$2.length);
    }
    return [for (final w in winners) w.$1];
  }

  /// Finds [phrase] (a name) in the free tokens. Matches the first word and
  /// as many following words as were said; "أبو …"/"أم …" and nicknames
  /// must be said whole.
  _Span? _findPhrase(_State s, List<String> phrase) {
    if (phrase.isEmpty || phrase.first.isEmpty) return null;
    final needsWhole = const {'ابو', 'ام', 'بنت', 'ابن'}.contains(phrase.first);
    _Span? best;
    for (var start = 0; start < s.length; start++) {
      if (s.used[start] || _isReserved(s.tokens[start])) continue;
      final first = _nameScore(s.tokens[start], phrase.first);
      if (first == 0) continue;
      var score = first;
      var len = 1;
      while (len < phrase.length &&
          start + len < s.length &&
          !s.used[start + len]) {
        final w = _nameScore(s.tokens[start + len], phrase[len]);
        if (w == 0) break;
        score += w;
        len++;
      }
      if (needsWhole && len < phrase.length) continue;
      if (best == null || score > best.score) {
        best = _Span(start, len, score);
      }
    }
    return best;
  }

  /// Like [wordScore] but item names never count as a fuzzy person name.
  int _nameScore(String token, String word) {
    final score = wordScore(token, word);
    if (score == 1 && _matchItemToken(token) != null) return 0;
    return score;
  }

  bool _isReserved(String t) =>
      isNumberToken(t) ||
      double.tryParse(t) != null ||
      unitWords.containsKey(t) ||
      unitWords.containsKey(_stripWa(t)) ||
      currencyWords.containsKey(t) ||
      fractionWords.containsKey(t) ||
      fractionWords.containsKey(_stripWa(t));

  // ------------------------------------------------------------ measures

  /// Reads a quantity or an amount at [i]:
  /// "كيلو", "كيلوين", "نص كيلو", "كيلو ونص", "كيلو الا ربع", "تلات حبات",
  /// "2 كيلو", "خمسين شيكل", "شيكلين", "بعشرين".
  _Measure? _readMeasure(_State s, int i) {
    if (i >= s.length || s.used[i]) return null;
    final tok = s.tokens[i];
    final bare = _stripWa(tok);

    // Dual currency: "شيكلين".
    final money = currencyWords[tok];
    if (money != null) {
      return _Measure(quantity: money, length: 1, isMoney: true);
    }

    // Fraction: "نص كيلو", "ربع".
    final frac = fractionWords[tok] ?? fractionWords[bare];
    if (frac != null) {
      final unit = i + 1 < s.length ? unitWords[s.tokens[i + 1]] : null;
      if (unit != null) {
        return _Measure(quantity: frac, unit: unit.$1, length: 2);
      }
      return _Measure(quantity: frac, length: 1);
    }

    // Unit alone: "كيلو", "وقيتين", optionally "ونص" / "الا ربع".
    final unit = unitWords[tok] ?? unitWords[bare];
    if (unit != null && unit.$2 != null) {
      return _withExtra(s, i + 1, unit.$2!, unit.$1, 1);
    }

    // Number, then maybe a unit or a currency word.
    final n = readNumber(s.tokens, i);
    if (n == null) return null;
    final j = i + n.length;
    final after = j < s.length ? s.tokens[j] : null;
    if (after != null && currencyWords.containsKey(after)) {
      return _Measure(quantity: n.value, length: n.length + 1, isMoney: true);
    }
    final u = after == null ? null : unitWords[after];
    if (u != null) {
      return _withExtra(s, j + 1, n.value, u.$1, n.length + 1);
    }
    // "بعشرين" = for twenty: an amount.
    if (tok.startsWith('ب') && n.length == 1 && double.tryParse(tok) == null) {
      return _Measure(quantity: n.value, length: 1, isMoney: true);
    }
    return _Measure(quantity: n.value, length: n.length);
  }

  _Measure _withExtra(_State s, int j, double q, String unit, int len) {
    final a = j < s.length ? s.tokens[j] : null;
    final b = j + 1 < s.length ? s.tokens[j + 1] : null;
    if (a == 'ونص' || a == 'ونصف') {
      return _Measure(quantity: q + 0.5, unit: unit, length: len + 1);
    }
    if (a == 'وربع') {
      return _Measure(quantity: q + 0.25, unit: unit, length: len + 1);
    }
    if (a == 'و' && (b == 'نص' || b == 'نصف')) {
      return _Measure(quantity: q + 0.5, unit: unit, length: len + 2);
    }
    if ((a == 'الا' || a == 'غير') && b == 'ربع') {
      return _Measure(quantity: q - 0.25, unit: unit, length: len + 2);
    }
    return _Measure(quantity: q, unit: unit, length: len);
  }

  // --------------------------------------------------------------- items

  _ItemHit? _matchItem(_State s, int i) {
    if (i >= s.length || s.used[i]) return null;
    _ItemHit? best;
    for (final name in _items) {
      if (i + name.words.length > s.length) continue;
      var score = 0;
      var dual = false;
      var ok = true;
      for (var k = 0; k < name.words.length; k++) {
        if (s.used[i + k]) {
          ok = false;
          break;
        }
        final tok = s.tokens[i + k];
        var w = wordScore(tok, name.words[k]);
        if (w == 0 && k == name.words.length - 1) {
          final d = _dualScore(tok, name.words[k]);
          if (d > 0) {
            w = d;
            dual = true;
          }
        }
        if (w == 0) {
          ok = false;
          break;
        }
        score += w;
      }
      if (!ok) continue;
      final hit = _ItemHit(name.item, name.words.length, score, dual);
      if (best == null ||
          hit.length > best.length ||
          (hit.length == best.length && hit.score > best.score)) {
        best = hit;
      }
    }
    return best;
  }

  ShopItem? _matchItemToken(String token) {
    for (final name in _items) {
      if (name.words.length == 1 && wordScore(token, name.words.first) > 0) {
        return name.item;
      }
    }
    return null;
  }

  /// Dual or plural of an item word: "جاجتين"/"جاجات" for "جاجه",
  /// "كعكتين" for "كعكه".
  int _dualScore(String token, String word) {
    final w = bare(word);
    for (final t in variants(token)) {
      if (t.endsWith('تين') && w.endsWith('ه')) {
        if (t.substring(0, t.length - 3) == w.substring(0, w.length - 1)) {
          return 2;
        }
      } else if (t.endsWith('ين') && t.length > 4) {
        if (t.substring(0, t.length - 2) == w) return 2;
      }
    }
    return 0;
  }

  VoiceLine _line(ShopItem item, double quantity, String? spokenUnit) {
    final itemUnit = normalizeArabic(item.unit);
    final sameUnit = spokenUnit == null || spokenUnit == itemUnit;
    return VoiceLine(
      priceKnown: sameUnit,
      line: DraftLine(
        itemId: item.id,
        itemName: item.name,
        unit: sameUnit ? item.unit : (unitDisplay[spokenUnit] ?? spokenUnit),
        price: sameUnit ? item.price : 0,
        quantity: quantity,
      ),
    );
  }

  /// Joins repeated mentions of the same item in the same unit.
  List<VoiceLine> _merge(List<VoiceLine> lines) {
    final out = <VoiceLine>[];
    for (final l in lines) {
      final i = out.indexWhere(
        (o) => o.line.itemId == l.line.itemId && o.line.unit == l.line.unit,
      );
      if (i < 0) {
        out.add(l);
      } else {
        final o = out[i];
        out[i] = VoiceLine(
          priceKnown: o.priceKnown,
          line: o.line.withQuantity(o.line.quantity + l.line.quantity),
        );
      }
    }
    return out;
  }
}

class _State {
  _State(this.tokens) : used = List.filled(tokens.length, false);

  final List<String> tokens;
  final List<bool> used;

  int get length => tokens.length;

  void use(int start, int length) {
    for (var k = start; k < start + length && k < used.length; k++) {
      used[k] = true;
    }
  }

  int? nextFree(int from) {
    for (var k = from; k < length; k++) {
      if (!used[k] && !fillerWords.contains(tokens[k])) return k;
    }
    return null;
  }
}

class _Span {
  const _Span(this.start, this.length, this.score);

  final int start;
  final int length;
  final int score;
}

class _Measure {
  const _Measure({
    required this.length,
    this.quantity,
    this.unit,
    this.isMoney = false,
  });

  final double? quantity;

  /// Normalized unit, or null when only a number/fraction was said.
  final String? unit;
  final int length;
  final bool isMoney;
}

class _ItemName {
  const _ItemName(this.item, this.words);

  final ShopItem item;
  final List<String> words;
}

class _ItemHit {
  const _ItemHit(this.item, this.length, this.score, this.dual);

  final ShopItem item;
  final int length;
  final int score;
  final bool dual;
}
