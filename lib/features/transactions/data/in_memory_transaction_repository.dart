import '../../../core/data/in_memory_collection.dart';
import '../../customers/data/in_memory_customer_repository.dart';
import '../domain/account_totals.dart';
import '../domain/ledger_transaction.dart';
import 'transaction_repository.dart';

/// In-memory [TransactionRepository] used by tests.
class InMemoryTransactionRepository implements TransactionRepository {
  InMemoryTransactionRepository(this._customers);

  final InMemoryCustomerRepository _customers;
  final _store = InMemoryCollection<LedgerTransaction>((t) => t.id);

  @override
  Stream<List<LedgerTransaction>> watchForCustomer(String customerId) =>
      _store.watch().map(
        (all) =>
            all.where((t) => t.customerId == customerId && !t.deleted).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  @override
  Stream<List<LedgerTransaction>> watchSince(DateTime from) =>
      _store.watch().map(
        (all) =>
            all.where((t) => !t.deleted && !t.createdAt.isBefore(from)).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  @override
  Future<List<LedgerTransaction>> listForCustomer(String customerId) async =>
      _store.snapshot.where((t) => t.customerId == customerId).toList();

  @override
  Future<LedgerTransaction?> getById(String id) async => _store.get(id);

  @override
  Future<void> record(LedgerTransaction tx) async {
    _store.put(tx);
    await _recompute(tx.customerId);
  }

  @override
  Future<void> markDeleted(String id, DateTime at) async {
    final tx = _store.get(id);
    if (tx == null) throw StateError('Transaction $id not found');
    if (tx.deleted) return;
    _store.put(tx.markDeleted(at));
    await _recompute(tx.customerId);
  }

  Future<void> _recompute(String customerId) async {
    final totals = computeTotals(await listForCustomer(customerId));
    await _customers.setTotals(customerId, totals);
  }
}
