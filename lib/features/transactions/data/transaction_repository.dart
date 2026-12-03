import '../domain/ledger_transaction.dart';

/// Storage-agnostic access to debts and payments.
///
/// The in-memory implementation is temporary; Firestore replaces it in
/// phase 4 without changing any screen.
abstract interface class TransactionRepository {
  /// A customer's transactions that are not deleted, newest first.
  Stream<List<LedgerTransaction>> watchForCustomer(String customerId);

  /// All of a customer's transactions, including soft-deleted ones.
  Future<List<LedgerTransaction>> listForCustomer(String customerId);

  Future<LedgerTransaction?> getById(String id);

  Future<void> add(LedgerTransaction tx);

  /// Soft delete: marks the transaction as deleted at [at].
  Future<void> markDeleted(String id, DateTime at);
}
