import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/data/demo_seed.dart';
import 'features/customers/application/customer_providers.dart';
import 'features/items/application/item_providers.dart';
import 'features/transactions/application/transaction_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();

  // Temporary demo data for the in-memory storage (removed in phase 4).
  await seedDemoData(
    customers: container.read(customerRepositoryProvider),
    items: container.read(itemRepositoryProvider),
    ledger: container.read(ledgerServiceProvider),
  );

  runApp(
    UncontrolledProviderScope(container: container, child: const HisabiApp()),
  );
}
