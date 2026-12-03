import '../../transactions/domain/account_totals.dart';
import '../domain/customer.dart';
import '../domain/customer_input.dart';

/// Storage-agnostic access to customers.
///
/// The in-memory implementation is temporary; Firestore replaces it in
/// phase 4 without changing any screen.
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

  /// Stores the totals recomputed from the customer's transactions.
  Future<Customer> setTotals(String id, AccountTotals totals);
}
