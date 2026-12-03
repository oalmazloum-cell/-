import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/report_period.dart';

/// Debts, payments and the net change of a period.
class SummaryTiles extends StatelessWidget {
  const SummaryTiles({super.key, required this.summary});

  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final net = summary.net;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _Tile(
                label: 'ديون جديدة',
                value: formatMoney(summary.debts),
                caption: '${summary.debtCount} عملية',
                icon: Icons.shopping_cart_outlined,
                color: AppColors.red,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Tile(
                label: 'دفعات مقبوضة',
                value: formatMoney(summary.payments),
                caption: '${summary.paymentCount} عملية',
                icon: Icons.payments_outlined,
                color: AppColors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Tile(
          label: net > 0
              ? 'زادت الديون بمقدار'
              : net < 0
              ? 'نقصت الديون بمقدار'
              : 'لم تتغير الديون',
          value: formatMoney(net.abs()),
          icon: net > 0
              ? Icons.trending_up_rounded
              : Icons.trending_down_rounded,
          color: net > 0 ? AppColors.orange : AppColors.blue,
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.caption,
  });

  final String label;
  final String value;
  final String? caption;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (caption != null) Text(caption!, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
