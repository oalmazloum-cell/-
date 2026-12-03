import '../../../core/data/clock.dart';
import '../../../core/data/in_memory_collection.dart';
import '../../../core/errors/validation_exception.dart';
import '../../../core/utils/token_generator.dart';
import '../../transactions/domain/account_totals.dart';
import '../../transactions/domain/ledger_transaction.dart';
import '../domain/customer.dart';
import '../domain/customer_input.dart';
import 'customer_repository.dart';

/// In-memory [CustomerRepository] used by tests.
class InMemoryCustomerRepository implements CustomerRepository {
  InMemoryCustomerRepository({this._clock = systemClock});

  final Clock _clock;
  final _store = InMemoryCollection<Customer>((c) => c.id);

  @override
  Stream<List<Customer>> watchAll() => _store.watch();

  @override
  Future<Customer?> getById(String id) async => _store.get(id);

  @override
  Future<Customer> add(CustomerInput input) async {
    final data = input.cleaned();
    _validate(data);
    final now = _clock();
    final customer = Customer(
      id: generateId(),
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
    _store.put(customer);
    return customer;
  }

  @override
  Future<Customer> update(String id, CustomerInput input) async {
    final existing = _store.get(id);
    if (existing == null) throw StateError('Customer $id not found');
    final data = input.cleaned();
    _validate(data);
    final updated = existing.copyWith(
      name: data.name,
      nickname: data.nickname,
      phone: data.phone,
      updatedAt: _clock(),
    );
    _store.put(updated);
    return updated;
  }

  @override
  Future<Customer> changePublicToken(
    String id, {
    required List<LedgerTransaction> recent,
  }) async {
    final existing = _store.get(id);
    if (existing == null) throw StateError('Customer $id not found');
    final updated = existing.copyWith(
      publicToken: generateToken(publicTokenLength),
      updatedAt: _clock(),
    );
    _store.put(updated);
    return updated;
  }

  /// Stores totals recomputed from the customer's transactions.
  Future<Customer> setTotals(String id, AccountTotals totals) async {
    final existing = _store.get(id);
    if (existing == null) throw StateError('Customer $id not found');
    final updated = existing.copyWith(
      balance: totals.balance,
      totalPurchases: totals.totalPurchases,
      totalPaid: totals.totalPaid,
      updatedAt: _clock(),
    );
    _store.put(updated);
    return updated;
  }

  void _validate(CustomerInput data) {
    if (data.name.isEmpty) {
      throw const ValidationException('اكتب اسم الزبون');
    }
  }
}
