import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../customers/application/customer_providers.dart';
import '../../../customers/presentation/customer_form_screen.dart';
import '../../../customers/presentation/widgets/customer_tile.dart';

/// "آخر الحسابات" section: the most recently updated customers.
class RecentAccountsList extends ConsumerWidget {
  const RecentAccountsList({super.key});

  static const _maxShown = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customersProvider).value ?? const [];
    final recent = customers.take(_maxShown);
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
        if (recent.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'لا يوجد حسابات بعد',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        for (final customer in recent) ...[
          CustomerTile(
            customer: customer,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CustomerFormScreen(customer: customer),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
