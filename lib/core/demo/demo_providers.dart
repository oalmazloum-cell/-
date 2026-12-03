import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'demo_data.dart';

/// Recent accounts shown on the home screen (demo data for now).
final recentAccountsProvider = Provider<List<DemoAccount>>(
  (ref) => demoAccounts,
);

/// Sum of all outstanding balances.
final totalDebtsProvider = Provider<double>((ref) {
  final accounts = ref.watch(recentAccountsProvider);
  return accounts.fold(0, (sum, a) => sum + a.balance);
});
