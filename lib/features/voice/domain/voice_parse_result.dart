import '../../customers/domain/customer.dart';
import '../../transactions/domain/debt_draft.dart';
import '../../transactions/domain/ledger_transaction.dart';

/// A recognized item line. [priceKnown] is false when the spoken unit
/// differs from the item's selling unit (e.g. "نص كيلو" of an item sold by
/// the piece): its price is then 0 and the amount must be confirmed.
class VoiceLine {
  const VoiceLine({required this.line, this.priceKnown = true});

  final DraftLine line;
  final bool priceKnown;
}

/// Everything understood from one spoken sentence. Nothing here is saved
/// until the owner confirms it.
class VoiceParseResult {
  const VoiceParseResult({
    required this.transcript,
    this.type,
    this.customerCandidates = const [],
    this.lines = const [],
    this.statedAmount,
    this.unknownWords = const [],
  });

  final String transcript;

  /// Debt or payment; null when no keyword was heard.
  final TxType? type;

  /// Customers matching the spoken name, best first. One entry means a
  /// clear match; several mean the owner must choose; empty means none.
  final List<Customer> customerCandidates;

  final List<VoiceLine> lines;

  /// Amount said explicitly ("خمسين شيكل"); it wins over item prices.
  final double? statedAmount;

  /// Words that matched nothing (unknown items, noise).
  final List<String> unknownWords;

  Customer? get customer =>
      customerCandidates.length == 1 ? customerCandidates.first : null;

  bool get isCustomerAmbiguous => customerCandidates.length > 1;

  /// Sum of the known item prices.
  double get itemsTotal =>
      roundMoney(lines.fold<double>(0, (sum, l) => sum + l.line.total));

  bool get hasUnknownPrices => lines.any((l) => !l.priceKnown);

  /// The stated amount, otherwise the computed items total.
  double get amount => statedAmount ?? itemsTotal;
}
