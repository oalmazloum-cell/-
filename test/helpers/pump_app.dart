import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/app.dart';
import 'package:hisabi/features/customers/application/customer_providers.dart';
import 'package:hisabi/features/customers/data/customer_repository.dart';
import 'package:hisabi/features/customers/data/in_memory_customer_repository.dart';
import 'package:hisabi/features/items/application/item_providers.dart';
import 'package:hisabi/features/items/data/in_memory_item_repository.dart';
import 'package:hisabi/features/items/data/item_repository.dart';
import 'package:hisabi/features/transactions/application/transaction_providers.dart';
import 'package:hisabi/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:hisabi/features/transactions/data/transaction_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps the whole app on a phone-sized screen with empty repositories
/// (unless given).
Future<void> pumpApp(
  WidgetTester tester, {
  CustomerRepository? customers,
  ItemRepository? items,
  TransactionRepository? transactions,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        customerRepositoryProvider.overrideWith(
          (ref) => customers ?? InMemoryCustomerRepository(),
        ),
        itemRepositoryProvider.overrideWith(
          (ref) => items ?? InMemoryItemRepository(),
        ),
        transactionRepositoryProvider.overrideWith(
          (ref) => transactions ?? InMemoryTransactionRepository(),
        ),
      ],
      child: const HisabiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps [finder] after scrolling it into view.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
