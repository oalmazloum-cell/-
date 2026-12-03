import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../customers/application/customer_providers.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer.dart';
import '../../transactions/application/transaction_providers.dart';
import '../../transactions/data/transaction_repository.dart';

/// Opens a link outside the app (WhatsApp, browser). Returns false if no
/// app could open it.
typedef LinkLauncher = Future<bool> Function(Uri uri);

final linkLauncherProvider = Provider<LinkLauncher>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Changes a customer's public link.
class PublicLinkService {
  PublicLinkService({required this._customers, required this._transactions});

  final CustomerRepository _customers;
  final TransactionRepository _transactions;

  /// The old link stops working right away; the new page shows the same
  /// balance and history.
  Future<Customer> changeLink(String customerId) async {
    final recent = await _transactions.listForCustomer(customerId);
    return _customers.changePublicToken(customerId, recent: recent);
  }
}

final publicLinkServiceProvider = Provider<PublicLinkService>(
  (ref) => PublicLinkService(
    customers: ref.watch(customerRepositoryProvider),
    transactions: ref.watch(transactionRepositoryProvider),
  ),
);
