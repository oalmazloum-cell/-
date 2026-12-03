import '../../customers/domain/customer.dart';
import '../../items/domain/shop_item.dart';
import '../../transactions/domain/debt_draft.dart';
import '../../transactions/domain/ledger_transaction.dart';
import 'voice_parse_result.dart';

/// The editable outcome of a voice command shown on the confirmation
/// screen. Saving is only possible once it [isComplete].
class VoiceDraft {
  const VoiceDraft({
    required this.transcript,
    this.type,
    this.customer,
    this.candidates = const [],
    this.items = const DebtDraft(),
    this.amount,
    this.unknownWords = const [],
  });

  factory VoiceDraft.fromResult(VoiceParseResult r) => VoiceDraft(
    transcript: r.transcript,
    type: r.type,
    customer: r.customer,
    candidates: r.isCustomerAmbiguous ? r.customerCandidates : const [],
    items: DebtDraft([for (final l in r.lines) l.line]),
    amount: r.statedAmount,
    unknownWords: r.unknownWords,
  );

  final String transcript;
  final TxType? type;
  final Customer? customer;

  /// Customers to choose from when the spoken name matched several.
  final List<Customer> candidates;
  final DebtDraft items;

  /// Amount said or typed; when null the items total is used.
  final double? amount;
  final List<String> unknownWords;

  /// Items are only kept for debts.
  List<DraftLine> get lines => type == TxType.payment ? const [] : items.lines;

  double get total => roundMoney(amount ?? items.itemsTotal);

  bool get isAmountStated => amount != null;

  /// Lines whose price is unknown (spoken in another unit).
  bool get hasUnpricedLines => lines.any((l) => l.price == 0);

  /// What is still missing before saving, in Arabic.
  List<String> get missing => [
    if (type == null) 'نوع العملية (دين أو دفعة)',
    if (customer == null) 'الزبون',
    if (total <= 0) 'المبلغ',
  ];

  bool get isComplete => missing.isEmpty;

  VoiceDraft copyWith({
    TxType? type,
    Customer? customer,
    DebtDraft? items,
    double? Function()? amount,
  }) => VoiceDraft(
    transcript: transcript,
    type: type ?? this.type,
    customer: customer ?? this.customer,
    candidates: customer != null ? const [] : candidates,
    items: items ?? this.items,
    amount: amount != null ? amount() : this.amount,
    unknownWords: unknownWords,
  );

  VoiceDraft addItem(ShopItem item) => copyWith(items: items.addItem(item));
}
