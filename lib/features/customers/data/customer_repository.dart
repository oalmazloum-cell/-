import '../../transactions/domain/ledger_transaction.dart';
import '../domain/customer.dart';
import '../domain/customer_input.dart';

/// Storage-agnostic access to customers.
abstract interface class CustomerRepository {
  /// All customers, emitted again on every change.
  Stream<List<Customer>> watchAll();

  Future<Customer?> getById(String id);

  /// Throws [ValidationException] if the name is empty.
  ///
  /// Creates a customer with a fresh public token and zero balances.
  Future<Customer> add(CustomerInput input);

  /// Updates the editable fields (name, nickname, phone).
  Future<Customer> update(String id, CustomerInput input);

  /// Gives the customer a new public token: the old link stops working and
  /// a fresh public ledger is built from [recent] (newest first).
  Future<Customer> changePublicToken(
    String id, {
    required List<LedgerTransaction> recent,
  });
}
