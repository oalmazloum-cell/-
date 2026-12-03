import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/clock.dart';
import '../../../core/errors/validation_exception.dart';
import '../../../core/firebase/firestore_helpers.dart';
import '../../../core/firebase/firestore_paths.dart';
import '../../../core/utils/token_generator.dart';
import '../../public_ledger/data/public_ledger_fields.dart';
import '../../transactions/domain/ledger_transaction.dart';
import '../domain/customer.dart';
import '../domain/customer_input.dart';
import 'customer_mapper.dart';
import 'customer_repository.dart';

/// Customers in `shops/{shopId}/customers`, with offline persistence.
class FirestoreCustomerRepository implements CustomerRepository {
  FirestoreCustomerRepository(this._paths, {this._clock = systemClock});

  final FirestorePaths _paths;
  final Clock _clock;

  @override
  Stream<List<Customer>> watchAll() => _paths.customers.snapshots().map(
    (s) => [for (final d in s.docs) customerFromDoc(d)],
  );

  @override
  Future<Customer?> getById(String id) async {
    final snap = await getCacheFirst(_paths.customers.doc(id));
    return snap.exists ? customerFromDoc(snap) : null;
  }

  @override
  Future<Customer> add(CustomerInput input) async {
    final data = _validated(input);
    final now = _clock();
    final customer = Customer(
      id: _paths.customers.doc().id,
      name: data.name,
      nickname: data.nickname,
      phone: data.phone,
      publicToken: generateToken(publicTokenLength),
      balance: 0,
      totalPurchases: 0,
      totalPaid: 0,
      createdAt: now,
      updatedAt: now,
    );
    final batch = _paths.db.batch()
      ..set(_paths.customers.doc(customer.id), customerToMap(customer))
      ..set(
        _paths.publicLedger(customer.publicToken),
        newPublicLedger(
          ownerUid: _paths.shopId,
          customerName: customer.name,
          now: now,
        ),
      );
    commitInBackground(batch);
    return customer;
  }

  @override
  Future<Customer> update(String id, CustomerInput input) async {
    final existing = await getById(id);
    if (existing == null) throw StateError('Customer $id not found');
    final data = _validated(input);
    final now = _clock();
    final updated = existing.copyWith(
      name: data.name,
      nickname: data.nickname,
      phone: data.phone,
      updatedAt: now,
    );
    final batch = _paths.db.batch()
      ..update(_paths.customers.doc(id), {
        'name': updated.name,
        'nickname': updated.nickname,
        'phone': updated.phone,
        'updatedAt': Timestamp.fromDate(now),
      })
      ..set(_paths.publicLedger(existing.publicToken), {
        'customerName': updated.name,
        'updatedAt': Timestamp.fromDate(now),
      }, SetOptions(merge: true));
    commitInBackground(batch);
    return updated;
  }

  @override
  Future<Customer> changePublicToken(
    String id, {
    required List<LedgerTransaction> recent,
  }) async {
    final existing = await getById(id);
    if (existing == null) throw StateError('Customer $id not found');
    final now = _clock();
    final updated = existing.copyWith(
      publicToken: generateToken(publicTokenLength),
      updatedAt: now,
    );
    final visible = recent
        .where((t) => !t.deleted)
        .take(publicLedgerMaxTransactions);
    final ledger =
        newPublicLedger(
          ownerUid: _paths.shopId,
          customerName: existing.name,
          now: now,
        )..addAll({
          'balance': existing.balance,
          'totalPurchases': existing.totalPurchases,
          'totalPaid': existing.totalPaid,
          'transactions': {for (final t in visible) t.id: publicEntry(t)},
        });
    final batch = _paths.db.batch()
      ..set(_paths.publicLedger(updated.publicToken), ledger)
      ..delete(_paths.publicLedger(existing.publicToken))
      ..update(_paths.customers.doc(id), {
        'publicToken': updated.publicToken,
        'updatedAt': Timestamp.fromDate(now),
      });
    commitInBackground(batch);
    return updated;
  }

  CustomerInput _validated(CustomerInput input) {
    final data = input.cleaned();
    if (data.name.isEmpty) {
      throw const ValidationException('اكتب اسم الزبون');
    }
    return data;
  }
}
