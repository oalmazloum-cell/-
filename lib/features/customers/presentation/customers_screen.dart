import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/demo/demo_providers.dart';
import '../../../core/widgets/account_tile.dart';

/// Customers list (demo data until phase 2).
class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(recentAccountsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('الزبائن')),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: accounts.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => AccountTile(account: accounts[i]),
      ),
    );
  }
}
