import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_helpers.dart';
import '../../../core/firebase/firestore_paths.dart';
import '../../public_ledger/data/public_ledger_fields.dart';
import '../domain/ledger_transaction.dart';
import 'transaction_mapper.dart';
import 'transaction_repository.dart';

/// Transactions in `shops/{shopId}/transactions`.
///
/// Each write is one atomic batch: the transaction, the customer's totals
/// (as increments, which merge correctly even when made offline) and the
/// customer's public ledger.
class FirestoreTransactionRepository implements TransactionRepository {
  FirestoreTransactionRepository(this._paths);

  final FirestorePaths _paths;

  Query<Map<String, dynamic>> _forCustomer(String customerId) =>
      _paths.transactions.where('customerId', isEqualTo: customerId);

  @override
  Stream<List<LedgerTransaction>> watchForCustomer(String customerId) =>
      _forCustomer(customerId)
          .snapshots()
          .map((s) => _visibleNewestFirst(s.docs.map(transactionFromDoc)));

  @override
  Stream<List<LedgerTransaction>> watchSince(DateTime from) => _paths
      .transactions
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
      .snapshots()
      .map((s) => _visibleNewestFirst(s.docs.map(transactionFromDoc)));

  @override
  Future<List<LedgerTransaction>> listForCustomer(String customerId) async {
    final snap = await queryCacheFirst(_forCustomer(customerId));
    return [for (final d in snap.docs) transactionFromDoc(d)];
  }

  @override
  Future<LedgerTransaction?> getById(String id) async {
    final snap = await getCacheFirst(_paths.transactions.doc(id));
    return snap.exists ? transactionFromDoc(snap) : null;
  }

  @override
  Future<void> record(LedgerTransaction tx) async {
    final token = await _publicTokenOf(tx.customerId);
    final now = Timestamp.fromDate(tx.createdAt);

    // Keep only the newest entries on the public page.
    final visible = _visibleNewestFirst([
      ...await listForCustomer(tx.customerId),
      tx,
    ]);
    final pruned = {
      for (final old in visible.skip(publicLedgerMaxTransactions))
        old.id: FieldValue.delete(),
    };

    final batch = _paths.db.batch()
      ..set(_paths.transactions.doc(tx.id), transactionToMap(tx))
      ..update(_paths.customers.doc(tx.customerId), {
        ...totalsDelta(tx),
        'updatedAt': now,
      })
      ..set(_paths.publicLedger(token), {
        ...totalsDelta(tx),
        'updatedAt': now,
        'transactions': {...pruned, tx.id: publicEntry(tx)},
      }, SetOptions(merge: true));
    commitInBackground(batch);
  }

  @override
  Future<void> markDeleted(String id, DateTime at) async {
    final tx = await getById(id);
    if (tx == null) throw StateError('Transaction $id not found');
    if (tx.deleted) return;
    final token = await _publicTokenOf(tx.customerId);
    final when = Timestamp.fromDate(at);
    final batch = _paths.db.batch()
      ..update(_paths.transactions.doc(id), {
        'deleted': true,
        'deletedAt': when,
      })
      ..update(_paths.customers.doc(tx.customerId), {
        ...totalsDelta(tx, sign: -1),
        'updatedAt': when,
      })
      ..set(_paths.publicLedger(token), {
        ...totalsDelta(tx, sign: -1),
        'updatedAt': when,
        'transactions': {id: FieldValue.delete()},
      }, SetOptions(merge: true));
    commitInBackground(batch);
  }

  Future<String> _publicTokenOf(String customerId) async {
    final snap = await getCacheFirst(_paths.customers.doc(customerId));
    final token = snap.data()?['publicToken'] as String?;
    if (token == null || token.isEmpty) {
      throw StateError('Customer $customerId has no public token');
    }
    return token;
  }

  static List<LedgerTransaction> _visibleNewestFirst(
    Iterable<LedgerTransaction> all,
  ) =>
      all.where((t) => !t.deleted).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
