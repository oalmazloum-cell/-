import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../customers/application/customer_providers.dart';
import '../data/in_memory_transaction_repository.dart';
import '../data/transaction_repository.dart';
import '../domain/ledger_transaction.dart';
import 'ledger_service.dart';

/// The active transaction repository (in-memory until phase 4).
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => InMemoryTransactionRepository(),
);

/// Records debts/payments and keeps customer totals in sync.
final ledgerServiceProvider = Provider<LedgerService>(
  (ref) => LedgerService(
    customers: ref.watch(customerRepositoryProvider),
    transactions: ref.watch(transactionRepositoryProvider),
  ),
);

/// A customer's non-deleted transactions, newest first.
final customerTransactionsProvider = StreamProvider.autoDispose
    .family<List<LedgerTransaction>, String>(
      (ref, customerId) =>
          ref.watch(transactionRepositoryProvider).watchForCustomer(customerId),
    );
