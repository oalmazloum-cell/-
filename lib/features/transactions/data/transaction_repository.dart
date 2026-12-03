import '../domain/ledger_transaction.dart';

/// Storage-agnostic access to debts and payments.
///
/// Writes also update the customer's totals (and the customer's public
/// page) in the same step, so balances never drift from the history.
abstract interface class TransactionRepository {
  /// A customer's transactions that are not deleted, newest first.
  Stream<List<LedgerTransaction>> watchForCustomer(String customerId);

  /// All of a customer's transactions, including soft-deleted ones.
  Future<List<LedgerTransaction>> listForCustomer(String customerId);

  /// All customers' non-deleted transactions made at or after [from],
  /// newest first (for reports).
  Stream<List<LedgerTransaction>> watchSince(DateTime from);

  Future<LedgerTransaction?> getById(String id);

  /// Saves [tx] and applies it to the customer's totals.
  Future<void> record(LedgerTransaction tx);

  /// Soft delete: marks the transaction deleted at [at] and reverses its
  /// effect on the customer's totals. The record is never removed.
  Future<void> markDeleted(String id, DateTime at);
}
