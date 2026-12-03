import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/customer.dart';

/// Remaining amount in large type, with purchases and paid totals.
class BalanceHeader extends StatelessWidget {
  const BalanceHeader({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final owes = customer.balance > 0;
    final color = owes ? AppColors.red : AppColors.green;
    final label = customer.balance < 0 ? 'رصيد للزبون' : 'المتبقي';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.18), blurRadius: 24),
        ],
      ),
      child: Column(
        children: [
          Text(label, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatMoney(customer.balance.abs()),
              style: textTheme.displayLarge?.copyWith(
                color: color,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'المشتريات',
                  value: customer.totalPurchases,
                  color: AppColors.red,
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.border),
              Expanded(
                child: _Stat(
                  label: 'المدفوع',
                  value: customer.totalPaid,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(
          formatMoney(value),
          style: textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
