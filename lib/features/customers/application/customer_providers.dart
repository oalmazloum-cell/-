import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/customer_repository.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../data/firestore_customer_repository.dart';
import '../domain/customer.dart';
import 'customer_search.dart';

/// Customers stored in Firestore (works offline).
final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => FirestoreCustomerRepository(ref.watch(firestorePathsProvider)),
);

/// All customers, most recently updated first.
final customersProvider = StreamProvider<List<Customer>>(
  (ref) => ref.watch(customerRepositoryProvider).watchAll().map(sortByRecent),
);

/// One customer by id (null if not found), kept up to date.
final customerByIdProvider = Provider.autoDispose
    .family<AsyncValue<Customer?>, String>(
      (ref, id) => ref
          .watch(customersProvider)
          .whenData((list) => list.where((c) => c.id == id).firstOrNull),
    );

/// Current text in the customers search box.
class CustomerQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final customerQueryProvider =
    NotifierProvider.autoDispose<CustomerQueryNotifier, String>(
      CustomerQueryNotifier.new,
    );

/// Customers filtered by the search query.
final filteredCustomersProvider =
    Provider.autoDispose<AsyncValue<List<Customer>>>((ref) {
      final query = ref.watch(customerQueryProvider);
      return ref
          .watch(customersProvider)
          .whenData((list) => searchCustomers(list, query));
    });

/// Sum of all outstanding balances.
final totalDebtsProvider = Provider<double>((ref) {
  final list = ref.watch(customersProvider).value ?? const [];
  return list.fold(0, (sum, c) => sum + (c.balance > 0 ? c.balance : 0));
});

/// Number of customers who still owe money.
final indebtedCountProvider = Provider<int>((ref) {
  final list = ref.watch(customersProvider).value ?? const [];
  return list.where((c) => c.balance > 0).length;
});
