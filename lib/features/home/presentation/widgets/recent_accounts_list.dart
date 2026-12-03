import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/demo/demo_providers.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/account_tile.dart';

/// "آخر الحسابات" section header + list.
class RecentAccountsList extends ConsumerWidget {
  const RecentAccountsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(recentAccountsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'آخر الحسابات',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.customers),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.green,
                minimumSize: const Size(kMinTapSize, kMinTapSize),
              ),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final account in accounts) ...[
          AccountTile(account: account),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
