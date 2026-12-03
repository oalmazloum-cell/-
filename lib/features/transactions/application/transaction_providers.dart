import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../customers/application/customer_providers.dart';
import '../data/firestore_transaction_repository.dart';
import '../data/transaction_repository.dart';
import '../domain/ledger_transaction.dart';
import 'ledger_service.dart';

/// Transactions stored in Firestore (works offline).
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => FirestoreTransactionRepository(ref.watch(firestorePathsProvider)),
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
