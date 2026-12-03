import '../../../core/data/clock.dart';
import '../../../core/errors/validation_exception.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/token_generator.dart';
import '../../customers/data/customer_repository.dart';
import '../data/transaction_repository.dart';
import '../domain/account_totals.dart';
import '../domain/ledger_transaction.dart';

/// Records debts and payments and keeps each customer's totals in sync.
///
/// Totals are always recomputed from the customer's transactions, so they
/// can never drift from the history.
class LedgerService {
  LedgerService({
    required this._customers,
    required this._transactions,
    this._clock = systemClock,
  });

  final CustomerRepository _customers;
  final TransactionRepository _transactions;
  final Clock _clock;

  static const settleNote = 'تسوية الحساب';

  /// Records a debt. The amount is [amount] when given, otherwise the sum
  /// of [lines].
  Future<LedgerTransaction> addDebt({
    required String customerId,
    List<TxLine> lines = const [],
    double? amount,
    String note = '',
    TxSource source = TxSource.manual,
    DateTime? createdAt,
  }) {
    final total = roundMoney(
      amount ?? lines.fold<double>(0, (sum, l) => sum + l.total),
    );
    return _record(
      customerId: customerId,
      type: TxType.debt,
      lines: List.unmodifiable(lines),
      amount: total,
      note: note,
      source: source,
      createdAt: createdAt,
    );
  }

  /// Records a payment from the customer.
  Future<LedgerTransaction> addPayment({
    required String customerId,
    required double amount,
    String note = '',
    TxSource source = TxSource.manual,
    DateTime? createdAt,
  }) {
    return _record(
      customerId: customerId,
      type: TxType.payment,
      lines: const [],
      amount: roundMoney(amount),
      note: note,
      source: source,
      createdAt: createdAt,
    );
  }

  /// Settles the account: records a payment equal to the remaining balance.
  Future<LedgerTransaction> settleAccount(String customerId) async {
    final customer = await _customers.getById(customerId);
    if (customer == null) throw const ValidationException('الزبون غير موجود');
    if (customer.balance <= 0) {
      throw const ValidationException('لا يوجد مبلغ متبقٍ على هذا الزبون');
    }
    return addPayment(
      customerId: customerId,
      amount: customer.balance,
      note: settleNote,
    );
  }

  /// Soft-deletes a transaction and updates the customer's totals.
  Future<void> deleteTransaction(String transactionId) async {
    final tx = await _transactions.getById(transactionId);
    if (tx == null || tx.deleted) return;
    await _transactions.markDeleted(transactionId, _clock());
    await _recompute(tx.customerId);
  }

  Future<LedgerTransaction> _record({
    required String customerId,
    required TxType type,
    required List<TxLine> lines,
    required double amount,
    required String note,
    required TxSource source,
    DateTime? createdAt,
  }) async {
    if (amount.isNaN || amount <= 0) {
      throw const ValidationException('المبلغ يجب أن يكون أكبر من صفر');
    }
    if (await _customers.getById(customerId) == null) {
      throw const ValidationException('اختر الزبون');
    }
    final tx = LedgerTransaction(
      id: generateId(),
      customerId: customerId,
      type: type,
      lines: lines,
      amount: amount,
      note: note.trim(),
      source: source,
      createdAt: createdAt ?? _clock(),
    );
    await _transactions.add(tx);
    await _recompute(customerId);
    return tx;
  }

  Future<AccountTotals> _recompute(String customerId) async {
    final all = await _transactions.listForCustomer(customerId);
    final totals = computeTotals(all);
    await _customers.setTotals(customerId, totals);
    return totals;
  }
}

/// Short confirmation text, e.g. `دين 50 ₪` / `دفعة 20 ₪`.
String describeTransaction(LedgerTransaction tx) =>
    '${tx.isDebt ? 'دين' : 'دفعة'} ${formatMoney(tx.amount)}';
