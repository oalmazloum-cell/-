import 'package:hisabi/features/customers/data/in_memory_customer_repository.dart';
import 'package:hisabi/features/customers/domain/customer_input.dart';
import 'package:hisabi/features/items/data/in_memory_item_repository.dart';
import 'package:hisabi/features/transactions/application/ledger_service.dart';
import 'package:hisabi/features/transactions/data/in_memory_transaction_repository.dart';

/// Repositories + ledger sharing the same in-memory storage.
class LedgerFixture {
  final customers = InMemoryCustomerRepository();
  final items = InMemoryItemRepository();
  late final transactions = InMemoryTransactionRepository(customers);
  late final ledger = LedgerService(
    customers: customers,
    transactions: transactions,
  );

  Future<String> addCustomer(String name, {String phone = ''}) async =>
      (await customers.add(CustomerInput(name: name, phone: phone))).id;

  Future<double> balanceOf(String id) async =>
      (await customers.getById(id))!.balance;
}
