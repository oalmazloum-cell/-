import '../../../core/data/in_memory_collection.dart';
import '../domain/ledger_transaction.dart';
import 'transaction_repository.dart';

/// Temporary in-memory [TransactionRepository] (data is lost on restart).
class InMemoryTransactionRepository implements TransactionRepository {
  final _store = InMemoryCollection<LedgerTransaction>((t) => t.id);

  @override
  Stream<List<LedgerTransaction>> watchForCustomer(String customerId) =>
      _store.watch().map(
        (all) =>
            all.where((t) => t.customerId == customerId && !t.deleted).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  @override
  Future<List<LedgerTransaction>> listForCustomer(String customerId) async =>
      _store.snapshot.where((t) => t.customerId == customerId).toList();

  @override
  Future<LedgerTransaction?> getById(String id) async => _store.get(id);

  @override
  Future<void> add(LedgerTransaction tx) async => _store.put(tx);

  @override
  Future<void> markDeleted(String id, DateTime at) async {
    final tx = _store.get(id);
    if (tx == null) throw StateError('Transaction $id not found');
    if (!tx.deleted) _store.put(tx.markDeleted(at));
  }
}
