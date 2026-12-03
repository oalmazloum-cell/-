import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../customers/presentation/widgets/customer_tile.dart';
import '../../home/presentation/widgets/total_debts_card.dart';
import '../application/report_providers.dart';
import '../domain/report_period.dart';
import 'widgets/period_selector.dart';
import 'widgets/summary_tiles.dart';

/// Reports tab: total owed, the period's debts and payments, top debtors.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final period = ref.watch(reportPeriodProvider);
    final summary =
        ref.watch(periodSummaryProvider).value ?? PeriodSummary.empty;
    final debtors = ref.watch(topDebtorsProvider);
    final customerCount = ref.watch(customerCountProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
        children: [
          Center(child: Text('التقارير', style: textTheme.titleLarge)),
          const SizedBox(height: 16),
          const TotalDebtsCard(),
          const SizedBox(height: 14),
          Text('عدد الزبائن: $customerCount', style: textTheme.bodySmall),
          const SizedBox(height: 18),
          PeriodSelector(
            selected: period,
            onSelected: ref.read(reportPeriodProvider.notifier).select,
          ),
          const SizedBox(height: 12),
          SummaryTiles(summary: summary),
          const SizedBox(height: 24),
          Text('أكثر الزبائن ديناً', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          if (debtors.isEmpty)
            const EmptyState(
              icon: Icons.verified_outlined,
              title: 'لا توجد ديون',
            ),
          for (final c in debtors) ...[
            CustomerTile(
              customer: c,
              onTap: () =>
                  Navigator.of(context)
                      .pushNamed(AppRoutes.customerDetail, arguments: c.id),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
